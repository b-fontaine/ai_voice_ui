import 'dart:convert';
import 'dart:io';

import 'package:a2ui_core/a2ui_core.dart'
    show A2uiRendererError, AgentToRendererMessage, ErrorMessage;
import 'package:a2ui_flutter/a2ui_flutter.dart' show CatalogImplementation;
import 'package:entity_catalog/entity_catalog.dart'
    show GenesisContract, GenesisWire;
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart' show A2uiDecoder;

/// Racine du dépôt (celle qui contient `contracts/`).
Directory _repoRoot() {
  var dir = Directory.current.absolute;
  while (!Directory('${dir.path}/contracts/a2ui/genesis/v2').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('contracts/ introuvable');
    dir = parent;
  }
  return dir;
}

final Directory _root = _repoRoot();

/// Contrat `genesis` d'une forme du fil : `v2` (A2UI 1.0) ou `v1` (v0.9).
typedef _Contract = ({String dir, GenesisWire wire});

const _Contract _v2 = (dir: 'v2', wire: GenesisWire.v10);
const _Contract _v1 = (dir: 'v1', wire: GenesisWire.legacyV09);

/// Versions lues par le moteur à deux catalogues (spec 024, P4).
final Set<String> _bothVersions = <String>{
  GenesisWire.v10.version,
  GenesisWire.legacyV09.version,
};

/// Messages d'un exemple du contrat, `${CATALOG_ID}` remplacé par
/// l'identifiant du catalogue de ce contrat (README du contrat).
List<Map<String, Object?>> _example(_Contract contract, String name) =>
    File('${_root.path}/contracts/a2ui/genesis/${contract.dir}/examples/$name.jsonl')
        .readAsLinesSync()
        .where((String l) => l.trim().isNotEmpty)
        .map(
          (String l) => jsonDecode(
            l.replaceAll(r'${CATALOG_ID}', contract.wire.catalogId),
          ) as Map<String, Object?>,
        )
        .toList();

/// Messages d'un journal de rejeu de l'app (`{"t_ms", "message"}` par ligne).
List<Map<String, Object?>> _journal(String name) =>
    File('${_root.path}/apps/genesis_canvas/assets/replays/$name.jsonl')
        .readAsLinesSync()
        .where((String l) => l.trim().isNotEmpty)
        .map(
          (String l) =>
              (jsonDecode(l) as Map<String, Object?>)['message']!
                  as Map<String, Object?>,
        )
        .toList();

/// Moteur neuf sur [catalogs] (`ValidationConfig.strict`), qui collecte
/// toutes les erreurs vues, par `apply` et par `onError`.
final class _Run {
  _Run(List<CatalogImplementation> catalogs)
    : engine = GenesisEngine(catalogs: catalogs) {
    engine.onError(
      (A2uiRendererError e) => errors.add('onError ${jsonEncode(e.toJson())}'),
    );
    addTearDown(engine.dispose);
  }

  final GenesisEngine engine;
  final List<String> errors = <String>[];

  /// Décode (versions [admitted]) puis applique [messages] dans l'ordre ;
  /// attend les erreurs qu'une surface signale en microtâche.
  Future<void> apply(
    List<Map<String, Object?>> messages, {
    Set<String> admitted = const <String>{A2uiDecoder.version},
  }) async {
    for (final Map<String, Object?> raw in messages) {
      final AgentToRendererMessage message = A2uiDecoder.decode(
        raw,
        admitted: admitted,
      );
      for (final ErrorMessage e in engine.apply(message)) {
        errors.add('apply ${jsonEncode(e.toJson())}');
      }
    }
    await Future<void>.delayed(Duration.zero);
  }
}

/// Erreurs vues en passant [messages] dans un moteur neuf sur [catalogs] ;
/// « aucune surface créée » compte comme une erreur.
Future<List<String>> _run(
  List<CatalogImplementation> catalogs,
  List<Map<String, Object?>> messages, {
  Set<String> admitted = const <String>{A2uiDecoder.version},
}) async {
  final _Run run = _Run(catalogs);
  await run.apply(messages, admitted: admitted);
  if (run.engine.surfaceIds.isEmpty) run.errors.add('aucune surface créée');
  return run.errors;
}

void main() {
  // Séquences du README du contrat : l'acte 1 crée les surfaces, les
  // fixtures suivantes les réutilisent ; la liste des crashs part d'un
  // validateur neuf.
  final Map<String, List<String>> sequences = <String, List<String>>{
    'acte 1, acte 2, correction iOS, Barre d\'actions, décisions': <String>[
      'act1-kpi',
      'act1-trend',
      'act1-reviews',
      'act1-checklist',
      'act2-kpi',
      'act2-trend',
      'act2-reviews',
      'act2-checklist',
      'act2-actions',
      'correction-ios-kpi',
      'correction-ios-trend',
      'correction-ios-reviews',
      'correction-ios-checklist',
      'act3-block',
      'act3-validate',
    ],
    'liste des crashs (3.4)': <String>['crashlist-global'],
    'liste des crashs (Android)': <String>['crashlist-android'],
  };

  for (final _Contract contract in <_Contract>[_v2, _v1]) {
    test('les séquences couvrent tous les exemples du contrat '
        '${contract.dir}', () {
      final Set<String> files = Directory(
        '${_root.path}/contracts/a2ui/genesis/${contract.dir}/examples',
      ).listSync().map((e) => e.uri.pathSegments.last.split('.').first).toSet();
      expect(sequences.values.expand((s) => s).toSet(), files);
    });
  }

  test('le décodeur lit la version du fil de GenesisWire.v10', () {
    expect(A2uiDecoder.version, GenesisWire.v10.version);
  });

  group('contrat v2 (A2UI 1.0) par genesisCatalog()', () {
    test('le catalogue cible A2UI 1.0, sur l\'identifiant v2', () {
      final CatalogImplementation catalog = genesisCatalog();
      expect(catalog.id, GenesisContract.defaultCatalogId);
      expect(catalog.protocolVersion?.jsonValue, A2uiDecoder.version);
    });

    for (final MapEntry<String, List<String>> sequence in sequences.entries) {
      test('exemples en strict, sans erreur : ${sequence.key}', () async {
        expect(
          await _run(
            <CatalogImplementation>[genesisCatalog()],
            <Map<String, Object?>>[
              for (final String name in sequence.value) ..._example(_v2, name),
            ],
          ),
          isEmpty,
        );
      });
    }
  });

  group('contrat v1 (A2UI v0.9) par genesisCatalogV09()', () {
    test('le catalogue est antérieur à 1.0, sur l\'identifiant v1', () {
      final CatalogImplementation catalog = genesisCatalogV09();
      expect(catalog.id, GenesisContract.legacyCatalogId);
      expect(catalog.protocolVersion, isNull);
    });

    for (final MapEntry<String, List<String>> sequence in sequences.entries) {
      test('exemples en strict, sans erreur : ${sequence.key}', () async {
        expect(
          await _run(
            <CatalogImplementation>[genesisCatalogV09()],
            <Map<String, Object?>>[
              for (final String name in sequence.value) ..._example(_v1, name),
            ],
            admitted: <String>{GenesisWire.legacyV09.version},
          ),
          isEmpty,
        );
      });
    }
  });

  group('moteur à deux catalogues (configuration de l\'app)', () {
    List<CatalogImplementation> both() => <CatalogImplementation>[
      genesisCatalog(),
      genesisCatalogV09(),
    ];

    test('rend une surface 1.0 et une surface v0.9 côte à côte', () async {
      final _Run run = _Run(both());

      await run.apply(_example(_v2, 'act1-kpi'));
      await run.apply(
        _example(_v1, 'crashlist-global'),
        admitted: <String>{GenesisWire.legacyV09.version},
      );

      expect(run.errors, isEmpty);
      expect(run.engine.surfaceIds, <String>['kpi', 'crashes']);
      expect(run.engine.surfaceOf('kpi')!.protocolVersion, '1.0');
      expect(run.engine.surfaceOf('crashes')!.protocolVersion, 'v0.9');
      expect(run.engine.read('kpi', '/kpi'), isNotNull);
      expect(run.engine.read('crashes', '/crashes'), isNotNull);
    });

    test('clear() supprime des surfaces v0.9, sans erreur', () async {
      final _Run run = _Run(both());
      await run.apply(
        <Map<String, Object?>>[
          ..._example(_v1, 'act1-kpi'),
          ..._example(_v1, 'act1-trend'),
        ],
        admitted: <String>{GenesisWire.legacyV09.version},
      );
      expect(run.engine.surfaceIds, <String>['kpi', 'trend']);

      run.engine.clear();
      await Future<void>.delayed(Duration.zero);

      expect(run.engine.surfaceIds, isEmpty);
      expect(run.errors, isEmpty);
    });

    for (final String name in <String>[
      'act1-replay',
      'act2-replay',
      'act3-replay',
      'crashlist-replay',
    ]) {
      test('journal $name en strict, sans erreur', () async {
        expect(
          await _run(both(), _journal(name), admitted: _bothVersions),
          isEmpty,
        );
      });
    }
  });
}
