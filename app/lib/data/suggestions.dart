import 'dart:convert';

import '../domain/renewal.dart';

/// One strength of a drug, with its form and box sizes (units per box).
class DrugVariant {
  const DrugVariant(
    this.strength,
    this.form, [
    this.boxSizes = const [],
    this.scored,
  ]);
  final String strength;
  final String form;
  final List<int> boxSizes;

  /// Tablets scored (« sécable ») according to the BDPM; null when unknown.
  final bool? scored;
}

/// Drug names, strengths and box sizes: a typing aid only, never advice.
class DrugSuggestion {
  const DrugSuggestion(this.name, this.inn, this.variants);
  final String name;
  final String inn;
  final List<DrugVariant> variants;

  String get label =>
      _normalize(name).contains(_normalize(inn)) ? name : '$name ($inn)';

  List<String> get strengths => [
    ...{
      for (final v in variants)
        if (v.strength.isNotEmpty) v.strength,
    },
  ];

  /// The form when all variants share it, else null (Doliprane: tablet, capsule or syrup).
  String? get form => _single(variants);

  /// The form of [strength] when its variants share it, else null.
  String? formFor(String strength) =>
      _single(variants.where((v) => v.strength == strength));

  static String? _single(Iterable<DrugVariant> vs) {
    final forms = {for (final v in vs) v.form};
    return forms.length == 1 ? forms.single : null;
  }

  DrugVariant? variant(String strength) =>
      variants.where((v) => v.strength == strength).firstOrNull;
}

/// A box found by its code: the drug, the strength and the units per box.
class ScannedBox {
  const ScannedBox(this.drug, this.variant, this.units);
  final DrugSuggestion drug;
  final DrugVariant variant;
  final int? units;
}

/// Searchable drug list, from the BDPM asset (`scripts/bdpm_extract.py`).
class DrugCatalog {
  DrugCatalog(
    this.drugs, {
    this.source,
    this.updated,
    List<dynamic> cips = const [],
  }) : _cipRows = cips;

  factory DrugCatalog.fromJson(String json) {
    final data = jsonDecode(json) as Map<String, dynamic>;
    return DrugCatalog(
      [
        for (final d in data['drugs'] as List)
          DrugSuggestion(d[0] as String, d[1] as String, [
            for (final v in d[2] as List)
              DrugVariant(
                v[0] as String,
                v[1] as String,
                [for (final b in v[2] as List) b as int],
                switch ((v as List).length > 3 ? v[3] : null) {
                  1 => true,
                  0 => false,
                  _ => null,
                },
              ),
          ]),
      ],
      source: data['source'] as String?,
      updated: data['updated'] as String?,
      cips: data['cips'] as List? ?? const [],
    );
  }

  static final empty = DrugCatalog(const []);

  /// Box codes as in the asset: [CIP13 delta, drug index, strength index, units].
  final List<dynamic> _cipRows;

  late final Map<int, (int, int, int?)> _cips = () {
    final map = <int, (int, int, int?)>{};
    var cip = 0;
    for (final r in _cipRows) {
      final row = r as List;
      cip += row[0] as int;
      map[cip] = (row[1] as int, row[2] as int, row[3] as int?);
    }
    return map;
  }();

  /// The box with this CIP13, exact match only: an unknown code finds nothing.
  ScannedBox? byCip(String cip13) {
    final entry = _cips[int.tryParse(cip13) ?? -1];
    if (entry == null) return null;
    final (d, v, units) = entry;
    if (d >= drugs.length || v >= drugs[d].variants.length) return null;
    return ScannedBox(drugs[d], drugs[d].variants[v], units);
  }

  final List<DrugSuggestion> drugs;
  final String? source;
  final String? updated;

  static const maxResults = 30;

  /// One entry per single-substance molecule ("Prednisone"), merging every brand:
  /// prescriptions name the molecule, not the brand.
  late final Map<String, DrugSuggestion> _molecules = _buildMolecules();

  Map<String, DrugSuggestion> _buildMolecules() {
    final variants = <String, Map<(String, String), Set<int>>>{};
    final scored = <(String, String, String), Set<bool?>>{};
    final names = <String, String>{};
    for (final d in drugs) {
      if (d.inn.isEmpty || d.inn.contains(' + ')) continue;
      final key = _normalize(d.inn);
      names.putIfAbsent(key, () => d.inn);
      final merged = variants.putIfAbsent(key, () => {});
      for (final v in d.variants) {
        merged.putIfAbsent((v.strength, v.form), () => {}).addAll(v.boxSizes);
        scored.putIfAbsent((key, v.strength, v.form), () => {}).add(v.scored);
      }
    }
    double order(String strength) => massInMg(strength) ?? double.infinity;
    return {
      for (final MapEntry(:key, :value) in variants.entries)
        key: DrugSuggestion(
          names[key]![0].toUpperCase() + names[key]!.substring(1),
          names[key]!,
          [
            for (final MapEntry(key: (strength, form), value: boxes)
                in value.entries.toList()
                  ..sort((a, b) => order(a.key.$1).compareTo(order(b.key.$1))))
              DrugVariant(
                strength,
                form,
                boxes.toList()..sort(),
                switch (scored[(key, strength, form)]) {
                  final s? when s.length == 1 => s.single,
                  _ => null,
                },
              ),
          ],
        ),
    };
  }

  /// Molecule entries first when the query starts a molecule name, then name prefix,
  /// then name, then substance matches.
  List<DrugSuggestion> search(String input) {
    final q = _normalize(input.trim());
    if (q.isEmpty) return const [];
    final molecules = [
      for (final MapEntry(:key, :value) in _molecules.entries)
        if (key.startsWith(q)) value,
    ]..sort((a, b) => a.name.length.compareTo(b.name.length));
    final prefix = <DrugSuggestion>[];
    final name = <DrugSuggestion>[];
    final inn = <DrugSuggestion>[];
    for (final s in drugs) {
      final n = _normalize(s.name);
      if (n.startsWith(q)) {
        prefix.add(s);
      } else if (n.contains(q)) {
        name.add(s);
      } else if (_normalize(s.inn).contains(q)) {
        inn.add(s);
      }
    }
    return [
      ...molecules.take(3),
      ...prefix,
      ...name,
      ...inn,
    ].take(maxResults).toList();
  }

  static bool _sameBrand(String name, String brand) =>
      name == brand || name.startsWith('$brand ') || name.startsWith('$brand(');

  /// The entry whose brand starts [drugName] ("Prograf (tacrolimus)" → Prograf),
  /// else the molecule it names ("Prednisone" → every prednisone brand).
  DrugSuggestion? find(String drugName) {
    final name = _normalize(drugName.trim());
    DrugSuggestion? best;
    for (final s in drugs) {
      final brand = _normalize(s.name);
      if (_sameBrand(name, brand) &&
          (best == null || brand.length > best.name.length)) {
        best = s;
      }
    }
    return best ?? _molecules[name.split(' (').first.trim()];
  }

  late final Map<String, DrugSuggestion> _brands = {
    for (final d in drugs) _normalize(d.name): d,
  };

  /// The drug whose brand is exactly [text] ("Prograf", "Valaciclovir Arrow").
  DrugSuggestion? brandNamed(String text) => _brands[_normalize(text.trim())];

  /// The single-substance molecule named exactly [text] ("tacrolimus").
  DrugSuggestion? moleculeNamed(String text) =>
      _molecules[_normalize(text.trim())];

  /// Usual strengths in mg of the drugs matching [drugName] by brand or substance.
  List<double> usualStrengthsMg(String drugName) {
    final name = _normalize(drugName);
    final words = name.split(RegExp(r'[^a-z0-9]+')).toSet();
    final result = <double>{};
    for (final s in drugs) {
      final brand = _normalize(s.name);
      final substance = _normalize(s.inn);
      final byBrand = _sameBrand(name, brand);
      final bySubstance = !substance.contains('+') && words.contains(substance);
      if (!byBrand && !bySubstance) continue;
      for (final v in s.variants) {
        if (massInMg(v.strength) case final mg?) result.add(mg);
      }
    }
    return result.toList();
  }
}

const drugForms = [
  'comprimé',
  'gélule',
  'capsule',
  'solution buvable',
  'sachet',
  'injection',
  'autre',
];

String _normalize(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[éèêë]'), 'e')
    .replaceAll(RegExp('[àâä]'), 'a')
    .replaceAll(RegExp('[îï]'), 'i')
    .replaceAll(RegExp('[ôö]'), 'o')
    .replaceAll(RegExp('[ùûü]'), 'u')
    .replaceAll('ç', 'c');
