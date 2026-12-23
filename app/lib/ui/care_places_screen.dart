import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/database.dart';
import '../data/providers.dart';
import '../domain/care_places.dart';
import '../l10n/app_localizations.dart';
import 'add_button.dart';
import 'screen_title.dart';

/// Opens the phone's maps app on [query]; nothing leaves the app before.
Future<void> openDirections(BuildContext context, String query) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).directionsFailed;
  final q = Uri.encodeComponent(query);
  var ok = await launchUrl(
    Uri.parse('geo:0,0?q=$q'),
    mode: LaunchMode.externalApplication,
  ).catchError((_) => false);
  if (!ok) {
    ok = await launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$q'),
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
  }
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(failed)));
}

/// « Itinéraire » for a place typed in an appointment: its saved address,
/// else the name itself.
class DirectionsButton extends ConsumerWidget {
  const DirectionsButton({super.key, required this.placeName});
  final String placeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(carePlacesProvider).value ?? const [];
    final query = placeNamed(places, placeName)?.query ?? placeName.trim();
    return IconButton(
      key: const Key('directions'),
      tooltip: AppLocalizations.of(context).directions,
      visualDensity: VisualDensity.compact,
      icon: const Icon(Symbols.directions_rounded, size: 20),
      onPressed: () => openDirections(context, query),
    );
  }
}

/// Saved places as chips under the appointment place field.
class PlaceChips extends ConsumerWidget {
  const PlaceChips({super.key, required this.selected, required this.onPick});
  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(carePlacesProvider).value ?? const [];
    if (places.isEmpty) return const SizedBox.shrink();
    final current = placeNamed(places, selected);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final p in places)
            ChoiceChip(
              key: ValueKey('placeChip${p.id}'),
              avatar: const Icon(Symbols.location_on_rounded, size: 18),
              label: Text(p.name),
              selected: current?.id == p.id,
              showCheckmark: false,
              onSelected: (_) => onPick(p.name),
            ),
        ],
      ),
    );
  }
}

/// « Mes lieux de soins »: add, rename, give an address, delete.
class CarePlacesScreen extends ConsumerWidget {
  const CarePlacesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final places = ref.watch(carePlacesProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.carePlaces)),
      floatingActionButton: AddButton(
        key: const Key('addCarePlace'),
        label: l10n.addCarePlace,
        onPressed: () => editCarePlace(context, ref, null),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
        children: [
          if (places.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(l10n.carePlacesEmpty),
            ),
          for (final p in places)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: theme.colorScheme.surfaceContainerHigh,
              child: ListTile(
                key: ValueKey('carePlace${p.id}'),
                leading: const Icon(Symbols.location_on_rounded),
                title: Text(
                  p.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: p.address.isEmpty ? null : Text(p.address),
                trailing: IconButton.filledTonal(
                  tooltip: l10n.directions,
                  icon: const Icon(Symbols.directions_rounded),
                  onPressed: () => openDirections(context, p.query),
                ),
                onTap: () => editCarePlace(context, ref, p),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dialog to add ([place] null) or edit a care place.
Future<void> editCarePlace(
  BuildContext context,
  WidgetRef ref,
  CarePlace? place,
) async {
  final l10n = AppLocalizations.of(context);
  final db = ref.read(databaseProvider);
  final name = TextEditingController(text: place?.name);
  final address = TextEditingController(text: place?.address);
  final action = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.editCarePlace),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('carePlaceName'),
            controller: name,
            autofocus: place == null,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.carePlaceName),
          ),
          TextField(
            key: const Key('carePlaceAddress'),
            controller: address,
            maxLines: 2,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.carePlaceAddress,
              helperText: l10n.carePlaceAddressHint,
              helperMaxLines: 3,
            ),
          ),
        ],
      ),
      actions: [
        if (place != null)
          TextButton(
            onPressed: () => Navigator.pop(context, 'delete'),
            child: Text(l10n.delete),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, 'save'),
          child: Text(l10n.save),
        ),
      ],
    ),
  );
  final n = name.text.trim();
  final a = address.text.trim();
  name.dispose();
  address.dispose();
  if (action == 'delete' && place != null) {
    await db.deleteCarePlace(place.id);
  } else if (action == 'save' && n.isNotEmpty) {
    await db.saveCarePlace(CarePlace(id: place?.id ?? 0, name: n, address: a));
  }
}
