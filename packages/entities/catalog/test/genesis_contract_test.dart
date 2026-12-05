import 'dart:convert';
import 'dart:io';

import 'package:entity_catalog/entity_catalog.dart';
import 'package:test/test.dart';

/// Remonte jusqu'à la racine du dépôt (celle qui porte `contracts/`) et lit
/// `contracts/a2ui/genesis/<contract>/catalog.json`.
Map<String, dynamic> _catalogJson([String contract = 'v2']) {
  final relative = 'contracts/a2ui/genesis/$contract/catalog.json';
  var dir = Directory.current.absolute;
  while (!File('${dir.path}/$relative').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('contracts/ introuvable');
    dir = parent;
  }
  final source = File('${dir.path}/$relative').readAsStringSync();
  return jsonDecode(source) as Map<String, dynamic>;
}

/// Clés distinctes de `binding.data` sur toutes les définitions du catalogue.
Set<String> _bindingKeys(Map<String, dynamic> catalog) => <String>{
  for (final Object? d
      in (catalog['definitions'] as Map<String, dynamic>).values)
    ...(((d as Map<String, dynamic>)['binding'] as Map<String, dynamic>)['data']
            as Map<String, dynamic>)
        .keys,
};

void main() {
  final catalog = _catalogJson();

  test('les 6 composants validés (dans l ordre) et les 6 du catalogue suivent catalog.json', () {
    expect(GenesisContract.components, catalog['components']);
    expect(GenesisContract.components, hasLength(6));
    expect(GenesisContract.components.last, 'CrashList');
    expect(GenesisContract.catalogComponents, catalog['catalogComponents']);
  });

  test('chaque composant a la surface et le chemin lié du contrat', () {
    final definitions = catalog['definitions'] as Map<String, dynamic>;
    for (final name in GenesisContract.components) {
      final definition = definitions[name] as Map<String, dynamic>;
      expect(
        GenesisContract.surfaceOf(name),
        definition['surface'],
        reason: name,
      );
      expect(
        GenesisContract.boundPathOf(name),
        (((definition['binding'] as Map<String, dynamic>)['data']
            as Map<String, dynamic>)['@path']),
        reason: name,
      );
      expect(
        GenesisContract.allowedProperties,
        definition['properties'],
        reason: name,
      );
    }
  });

  test('les champs requis (racine et imbriqués) suivent catalog.json', () {
    final definitions = catalog['definitions'] as Map<String, dynamic>;
    List<String> requiredOf(Map<String, dynamic> fields) => <String>[
      for (final e in fields.entries)
        if ((e.value as Map<String, dynamic>)['required'] == true) e.key,
    ];
    for (final name in GenesisContract.components) {
      final fields =
          ((definitions[name] as Map<String, dynamic>)['dataModel']
                  as Map<String, dynamic>)['fields']
              as Map<String, dynamic>;
      expect(
        GenesisContract.requiredFields[name],
        requiredOf(fields),
        reason: name,
      );
      final nested = <String, List<String>>{};
      for (final e in fields.entries) {
        final spec = e.value as Map<String, dynamic>;
        final sub = spec['fields'] ?? spec['items'];
        if (sub is Map<String, dynamic>) {
          nested[e.key] = requiredOf(sub);
        }
      }
      expect(
        GenesisContract.requiredNestedFields[name] ?? <String, List<String>>{},
        nested,
        reason: name,
      );
    }
  });

  test('un composant inconnu n a ni surface ni chemin lié', () {
    expect(GenesisContract.surfaceOf('Text'), isNull);
    expect(GenesisContract.boundPathOf('Text'), isNull);
  });

  test('CrashList : surface crashes, chemin /crashes, 5 champs par ligne', () {
    final definition =
        (catalog['definitions'] as Map<String, dynamic>)['CrashList']
            as Map<String, dynamic>;
    final fields =
        (definition['dataModel'] as Map<String, dynamic>)['fields']
            as Map<String, dynamic>;
    expect(GenesisContract.surfaceOf('CrashList'), 'crashes');
    expect(GenesisContract.boundPathOf('CrashList'), '/crashes');
    expect(fields.keys, <String>['title', 'items']);
    expect(
      ((fields['items'] as Map<String, dynamic>)['items']
              as Map<String, dynamic>)
          .keys,
      <String>['rank', 'label', 'platform', 'volume', 'sessions'],
    );
  });

  test('ActionBar : surface actions, chemin /actions, enums fermés', () {
    final definition =
        (catalog['definitions'] as Map<String, dynamic>)['ActionBar']
            as Map<String, dynamic>;
    final items =
        ((((definition['dataModel'] as Map<String, dynamic>)['fields']
                    as Map<String, dynamic>)['actions'])
                as Map<String, dynamic>)['items']
            as Map<String, dynamic>;
    List<Object?> enumOf(String field) =>
        (items[field] as Map<String, dynamic>)['enum'] as List<Object?>;
    expect(GenesisContract.surfaceOf('ActionBar'), 'actions');
    expect(GenesisContract.boundPathOf('ActionBar'), '/actions');
    expect(GenesisContract.actionIds, enumOf('id'));
    expect(GenesisContract.actionIds, <String>[
      'block_release',
      'validate_release',
    ]);
    expect(GenesisContract.actionTones, enumOf('tone'));
    expect(GenesisContract.actionTones, <String>['neutral', 'danger']);
  });

  test(
    'sous-chemins inscriptibles = ceux de catalog.json (chemin -> type)',
    () {
      final declared = <String, String>{};
      for (final Object? d
          in (catalog['definitions'] as Map<String, dynamic>).values) {
        final dataModel =
            (d as Map<String, dynamic>)['dataModel'] as Map<String, dynamic>?;
        final sub = dataModel?['writableSubPaths'] as Map<String, dynamic>?;
        sub?.forEach((k, v) => declared[k] = v as String);
      }
      expect(GenesisContract.writableSubPaths, declared);
      expect(GenesisContract.writableSubPaths, <String, String>{
        '/checklist/decisionStatus': 'string',
      });
    },
  );

  test(
    'l identifiant de catalogue par défaut est le v2 de pdr-0055 (A2UI 1.0)',
    () {
      expect(
        GenesisContract.defaultCatalogId,
        'https://genesis-canvas.example/a2ui/catalogs/genesis/v2',
      );
      expect(
        GenesisContract.defaultCatalogId,
        endsWith('/${catalog['version']}'),
      );
      expect(catalog['protocolVersion'], '1.0');
    },
  );

  test('l identifiant hérité (journaux v0.9) est le v1 de pdr-0055', () {
    expect(
      GenesisContract.legacyCatalogId,
      'https://genesis-canvas.example/a2ui/catalogs/genesis/v1',
    );
  });

  test('GenesisWire.v10 suit le contrat v2 (version, clé de liaison)', () {
    expect(GenesisWire.v10.version, catalog['protocolVersion']);
    expect(_bindingKeys(catalog), <String>{GenesisWire.v10.bindingKey});
  });

  test(
    'GenesisWire.legacyV09 suit le contrat v1 (version, clé de liaison)',
    () {
      final legacy = _catalogJson('v1');
      // Le contrat v1 est antérieur à `protocolVersion` : il ne le déclare pas.
      // Par convention, un catalogue sans `protocolVersion` relève de A2UI v0.9
      // (le moteur le traite de même), d'où la version `v0.9` attendue.
      expect(legacy.containsKey('protocolVersion'), isFalse);
      expect(GenesisWire.legacyV09.version, 'v0.9');
      expect(_bindingKeys(legacy), <String>{GenesisWire.legacyV09.bindingKey});
    },
  );
}
