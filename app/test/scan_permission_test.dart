import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:neovie/l10n/app_localizations.dart';
import 'package:neovie/ui/box_scan_screen.dart';

/// A phone whose camera permission is pending, then refused.
class _RefusedCamera extends MobileScannerPlatform {
  var starts = 0;
  var allowed = false;
  late final Completer<void> answer;

  @override
  Stream<BarcodeCapture?> get barcodesStream => const Stream.empty();
  @override
  Stream<TorchState> get torchStateStream => const Stream.empty();
  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();
  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    starts++;
    await answer.future;
    if (allowed) {
      return const MobileScannerViewAttributes(
        cameraDirection: CameraFacing.back,
        currentTorchMode: TorchState.off,
        size: Size(640, 480),
      );
    }
    throw const MobileScannerException(
      errorCode: MobileScannerErrorCode.permissionDenied,
    );
  }

  @override
  Widget buildCameraView() => const SizedBox();
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// A camera that serves one controller at a time, as the Android plugin does.
class _SingleCamera extends _RefusedCamera {
  final images = <bool>[];
  var refusals = 0;
  var _held = false;

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    if (_held) {
      refusals++;
      throw const MobileScannerException(
        errorCode: MobileScannerErrorCode.controllerAlreadyInitialized,
      );
    }
    _held = true;
    images.add(startOptions.invertImage);
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.off,
      size: Size(640, 480),
    );
  }

  @override
  Future<void> stop() async => _held = false;
  @override
  Future<void> dispose() => stop();
}

void main() {
  late _RefusedCamera camera;

  // Created inside the test: a completer of setUp ignores the fake clock.
  void installCamera() {
    MobileScannerController.resetPlatformSessionOwner();
    MobileScannerPlatform.instance = camera = _RefusedCamera()
      ..answer = Completer<void>();
  }

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BoxScanScreen(),
        ),
      ),
    );
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('camera permission: asked once, again on « Réessayer »', (
    tester,
  ) async {
    installCamera();
    await launch(tester);
    await wait(tester, 8);
    final pending = camera.starts;
    camera.answer.complete();
    await wait(tester, scanGiveUpSeconds + 5);
    final refused = camera.starts;
    final advice = find.byKey(const ValueKey('scan-gaveUp')).evaluate().length;
    final message = find.textContaining('pas accès').evaluate().length;
    await tester.tap(find.byType(OutlinedButton));
    await wait(tester, 8);
    final retried = camera.starts;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    expect(pending, 1);
    expect(refused, 1);
    expect(advice, 0);
    expect(message, 1);
    expect(retried, 2);
  });

  testWidgets('camera permission: asked again back from the settings only', (
    tester,
  ) async {
    installCamera();
    camera.answer.complete();
    await launch(tester);
    await wait(tester, scanGiveUpSeconds + 5);
    void go(List<AppLifecycleState> states) =>
        states.forEach(tester.binding.handleAppLifecycleStateChanged);

    go([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await wait(tester, 2);
    final afterDialog = camera.starts;
    camera.allowed = true;
    go([
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();
    final afterSettings = camera.starts;
    final advice = find.byKey(const ValueKey('scan-gaveUp'));
    await wait(tester, 2);
    final early = advice.evaluate().length;
    await wait(tester, scanGiveUpSeconds);
    final later = advice.evaluate().length;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    expect(afterDialog, 1);
    expect(afterSettings, 2);
    expect(early, 0);
    expect(later, 1);
  });

  testWidgets('nothing read: the camera restarts inverted, then back', (
    tester,
  ) async {
    MobileScannerController.resetPlatformSessionOwner();
    final single = _SingleCamera();
    MobileScannerPlatform.instance = single;
    await launch(tester);
    await wait(tester, scanInvertSeconds * 3 + 1);
    final error = find.textContaining('pas pu s’ouvrir').evaluate().length;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    expect(single.refusals, 0);
    expect(single.images, [false, true, false, true]);
    expect(error, 0);
    expect(single._held, isFalse);
  });
}
