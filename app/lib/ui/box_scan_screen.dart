import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../data/suggestions.dart';
import '../domain/gs1.dart';
import '../l10n/app_localizations.dart';
import 'drug_entry_screen.dart';
import 'format.dart';
import 'screen_title.dart';
import 'whole_word_text.dart';

/// A box read by the camera and found in the drug database.
typedef BoxScan = ({BoxCode code, ScannedBox box});

/// A code outside the drug database that the user linked to one of their
/// products.
typedef LinkedCode = ({String code, int drugId, int? boxId});

/// A code outside the drug database, not linked: « Saisir à la main » after
/// it. The new-drug entry links it to the product typed.
typedef UnknownCode = ({String unknownCode});

/// The camera part: a [BoxScan], a [LinkedCode], or null. Tests replace it
/// (no camera).
final boxCameraProvider = Provider<Future<Object?> Function(BuildContext)>(
  (ref) =>
      (context) => Navigator.of(
        context,
      ).push<Object>(MaterialPageRoute(builder: (_) => const BoxScanScreen())),
);

/// Seconds without a readable code before offering the manual entry.
const scanGiveUpSeconds = 15;

/// Seconds of analysis before switching between normal and inverted images:
/// white-on-black codes are only read on inverted images.
const scanInvertSeconds = 3;

/// Longest code that can be linked to a product (scanned_codes.code).
const _maxLinkedCode = 64;

/// The code to link to a product for [raw], or null when it cannot be one: an
/// empty code, or a long QR code (web address, contact card…).
String? linkableCode(String raw) {
  final key = parseBoxCode(raw)?.cip13 ?? raw.trim();
  return key.isEmpty || key.length > _maxLinkedCode ? null : key;
}

MobileScannerController _scannerController({
  required bool inverted,
  bool torch = false,
}) => MobileScannerController(
  torchEnabled: torch,
  formats: const [
    BarcodeFormat.dataMatrix,
    BarcodeFormat.qrCode,
    // Linear CIP13 / EAN-13 codes: no expiry nor batch in them.
    BarcodeFormat.ean13,
    BarcodeFormat.code128,
  ],
  detectionSpeed: DetectionSpeed.noDuplicates,
  invertImage: inverted,
);

/// Opens the camera on a drug box DataMatrix and
/// returns the box once the user confirmed it; null to type it by hand. Nothing
/// is saved from the camera, no picture is kept.
Future<BoxScan?> scanBox(BuildContext context, WidgetRef ref) async {
  final scan = await scanAnyBox(context, ref);
  return scan is BoxScan ? scan : null;
}

/// [scanBox], or the [LinkedCode] of a product outside the drug database.
Future<Object?> scanAnyBox(BuildContext context, WidgetRef ref) async {
  final scan = await ref.read(boxCameraProvider)(context);
  if (scan == null || !context.mounted) return null;
  if (scan is BoxScan) return await confirmBox(context, scan) ? scan : null;
  return scan;
}

/// « Boîte reconnue » with name, strength, form and size: never a silent fill.
Future<bool> confirmBox(BuildContext context, BoxScan scan) async {
  final l10n = AppLocalizations.of(context);
  final (:code, :box) = scan;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('boxConfirm'),
      title: Text(l10n.scanFoundTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WholeWordText(
              [
                box.drug.name,
                nbspUnits(box.variant.strength),
              ].where((s) => s.isNotEmpty).join(' '),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(
              [
                box.variant.form,
                if (box.units != null) l10n.boxOf(box.units!),
              ].join(' · '),
            ),
            if (code.expiry case final e?) ...[
              const SizedBox(height: 8),
              Text(l10n.scanExpiry(fullDate(e))),
            ],
            const SizedBox(height: 12),
            Text(l10n.scanCheck),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.scanTypeInstead),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.scanUse),
        ),
      ],
    ),
  );
  return ok == true;
}

class BoxScanScreen extends ConsumerStatefulWidget {
  const BoxScanScreen({super.key});

  @override
  ConsumerState<BoxScanScreen> createState() => _BoxScanScreenState();
}

enum _ScanState { scanning, unknown, gaveUp }

class _BoxScanScreenState extends ConsumerState<BoxScanScreen>
    with WidgetsBindingObserver {
  var _inverted = false;
  var _inBackground = false;
  var _left = false;
  var _renewing = false;
  var _controller = _scannerController(inverted: false);
  var _state = _ScanState.scanning;
  Timer? _giveUp;
  Timer? _invert;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    _invert = Timer.periodic(
      const Duration(seconds: scanInvertSeconds),
      (_) => _switchImage(),
    );
  }

  /// MobileScanner leaves the lifecycle of a controller it did not create to
  /// the screen: the camera is released in the background, taken back on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _left = true;
    if (state == AppLifecycleState.resumed) {
      // Back from the Android settings, not from the permission dialog.
      if (_left && _denied(_controller.value)) _retry();
      _left = false;
    }
    if (!_controller.value.hasCameraPermission) return;
    switch (state) {
      case AppLifecycleState.inactive:
        _inBackground = true;
        unawaited(_controller.stop());
      case AppLifecycleState.resumed:
        _inBackground = false;
        if (!_controller.value.isStarting) unawaited(_controller.start());
      case _:
    }
  }

  /// Nothing read yet: the next frames are analysed the other way round.
  void _switchImage() {
    if (!mounted || _done || _inBackground || _state != _ScanState.scanning) {
      return;
    }
    // A new controller would ask for the camera permission again.
    final camera = _controller.value;
    if (camera.isStarting || _denied(camera)) return;
    unawaited(_renewController());
  }

  bool _denied(MobileScannerState camera) =>
      camera.error?.errorCode == MobileScannerErrorCode.permissionDenied;

  Future<void> _renewController() async {
    if (_renewing) return;
    _renewing = true;
    final old = _controller;
    final torch = old.value.torchState == TorchState.on;
    // The plugin refuses to start a camera another controller still holds.
    try {
      await old.stop();
    } finally {
      _renewing = false;
    }
    if (!mounted || _done || _inBackground) return;
    setState(() {
      _inverted = !_inverted;
      _controller = _scannerController(inverted: _inverted, torch: torch);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _startTimer() {
    _giveUp?.cancel();
    _giveUp = Timer(const Duration(seconds: scanGiveUpSeconds), () {
      if (!mounted || _state != _ScanState.scanning) return;
      // The time to read a code starts once the camera is allowed.
      final camera = _controller.value;
      if (camera.isStarting || _denied(camera)) return _startTimer();
      setState(() => _state = _ScanState.gaveUp);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _giveUp?.cancel();
    _invert?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Last code read outside the drug database.
  String? _unknownCode;

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final code = parseBoxCode(raw);
      final box = code == null
          ? null
          : ref.read(drugCatalogProvider).byCip(code.cip13);
      if (code != null && box != null) {
        _done = true;
        unawaited(HapticFeedback.mediumImpact());
        Navigator.of(context).pop<BoxScan>((code: code, box: box));
        return;
      }
      // Not a known box: a code the user linked before, else say it.
      final key = linkableCode(raw);
      if (key == null) continue;
      final link = await ref.read(databaseProvider).codeLink(key);
      if (!mounted || _done) return;
      if (link != null) {
        _done = true;
        unawaited(HapticFeedback.mediumImpact());
        Navigator.of(
          context,
        ).pop<LinkedCode>((code: key, drugId: link.drugId, boxId: link.boxId));
        return;
      }
      setState(() {
        _state = _ScanState.unknown;
        _unknownCode = key;
      });
    }
  }

  Future<void> _link(String code) async {
    final linked = await linkCodeToProduct(context, ref, code);
    if (linked == null || !mounted) return;
    _done = true;
    Navigator.of(context).pop<LinkedCode>(linked);
  }

  void _retry() {
    if (_denied(_controller.value)) unawaited(_renewController());
    setState(() => _state = _ScanState.scanning);
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: ScreenTitle(l10n.scanTitle),
        actions: [
          IconButton(
            tooltip: l10n.scanTorch,
            icon: const Icon(Symbols.flashlight_on_rounded),
            onPressed: _controller.toggleTorch,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  key: ValueKey(_inverted),
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => _CameraError(error),
                ),
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 260,
                      height: 200,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 4),
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (context, camera, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_denied(camera)) ...[
                    Text(
                      switch (_state) {
                        _ScanState.scanning => l10n.scanHint,
                        _ScanState.unknown => l10n.scanUnknown,
                        _ScanState.gaveUp => l10n.scanGaveUp,
                      },
                      key: ValueKey('scan-${_state.name}'),
                      style: theme.textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_state == _ScanState.unknown && _unknownCode != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FilledButton.tonalIcon(
                        key: const Key('linkCode'),
                        icon: const Icon(Symbols.link_rounded),
                        label: Text(l10n.linkCodeAction),
                        onPressed: () => _link(_unknownCode!),
                      ),
                    ),
                  if (_state != _ScanState.scanning || _denied(camera))
                    OutlinedButton(
                      onPressed: _retry,
                      child: Text(l10n.scanRetry),
                    ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => Navigator.of(context).pop<Object>(
                      _state == _ScanState.unknown && _unknownCode != null
                          ? (unknownCode: _unknownCode!)
                          : null,
                    ),
                    child: Text(l10n.scanTypeInstead),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError(this.error);
  final MobileScannerException error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            error.errorCode == MobileScannerErrorCode.permissionDenied
                ? l10n.scanNoCamera
                : l10n.scanCameraError,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// « Associez-le à un produit de votre liste »: one of the user's products
/// (and its format), or a new product typed by hand. The link stays on the
/// phone; no search on the internet.
Future<LinkedCode?> linkCodeToProduct(
  BuildContext context,
  WidgetRef ref,
  String code,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  while (context.mounted) {
    final drugs = await ref.read(drugsProvider.future);
    final boxes = await ref.read(boxesProvider.future);
    if (!context.mounted) return null;
    final picked = await showDialog<Object>(
      context: context,
      builder: (context) => SimpleDialog(
        key: const Key('linkCodePicker'),
        title: Text(l10n.linkCodeTitle),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(l10n.linkCodeDetail(code)),
          ),
          for (final d in drugs)
            for (final b in [
              ...boxes.where((b) => b.drugId == d.id),
              if (!boxes.any((b) => b.drugId == d.id)) null,
            ])
              SimpleDialogOption(
                key: ValueKey('linkTo${d.id}-${b?.id}'),
                onPressed: () => Navigator.pop(context, (d.id, b?.id)),
                child: SizedBox(
                  width: double.maxFinite,
                  child: WholeWordText(
                    [
                      d.name,
                      if (b?.strength case final s? when s.isNotEmpty)
                        nbspUnits(s),
                    ].join(' '),
                  ),
                ),
              ),
          SimpleDialogOption(
            key: const Key('linkToNew'),
            onPressed: () => Navigator.pop(context, 'new'),
            child: Text(
              l10n.linkCodeNewProduct,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return null;
    if (picked case (final int drugId, final int? boxId)) {
      await db.linkCode(
        code,
        drugId: drugId,
        boxId: boxId,
        now: ref.read(clockProvider)(),
      );
      return (code: code, drugId: drugId, boxId: boxId);
    }
    // A new product typed by hand, then picked in the list.
    await openDrugEntry(context);
  }
  return null;
}
