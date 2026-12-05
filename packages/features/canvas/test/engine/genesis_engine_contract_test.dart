import 'dart:convert';
import 'dart:io';

import 'package:a2ui_core/a2ui_core.dart'
    show A2uiRendererError, AgentToRendererMessage, ErrorMessage;
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart' show A2uiDecoder;

/// Racine du dépôt (celle qui contient `contracts/`).
Directory _repoRoot() {
  var dir = Directory.current.absolute;
  while (!Directory('${dir.path}/contracts/a2ui/genesis/v1').existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('contracts/ introuvable');
    dir = parent;
  }
  return dir;
}

final Directory _root = _repoRoot();

/// Messages d'un exemple du contrat, `${CATALOG_ID}` remplacé (README du
/// contrat).
List<Map<String, Object?>> _example(String name) =>
    File('${_root.path}/contracts/a2ui/genesis/v1/examples/$name.jsonl')
        .readAsLinesSync()
        .where((String l) => l.trim().isNotEmpty)
        .map(
          (String l) => jsonDecode(
            l.replaceAll(r'${CATALOG_ID}', GenesisContract.legacyCatalogId),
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

/// Passe [messages] dans l'ordre par un moteur neuf (configuration de l'app,
/// `ValidationConfig.strict`) ; rend toutes les erreurs vues, par `apply`
/// et par `onError`.
Future<List<String>> _run(List<Map<String, Object?>> messages) async {
  final GenesisEngine engine = GenesisEngine(
    catalog: genesisCatalog(catalogId: GenesisContract.legacyCatalogId),
  );
  final List<String> errors = <String>[];
  engine.onError(
    (A2uiRendererError e) => errors.add('onError ${jsonEncode(e.toJson())}'),
  );
  for (final Map<String, Object?> raw in messages) {
    final AgentToRendererMessage message = A2uiDecoder.decode(raw);
    for (final ErrorMessage e in engine.apply(message)) {
      errors.add('apply ${jsonEncode(e.toJson())}');
    }
  }
  // Les erreurs d'une surface partent en microtâche.
  await Future<void>.delayed(Duration.zero);
  final List<String> created = engine.surfaceIds;
  engine.dispose();
  if (created.isEmpty) errors.add('aucune surface créée');
  return errors;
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

  test('les séquences couvrent tous les exemples du contrat', () {
    final Set<String> files = Directory(
      '${_root.path}/contracts/a2ui/genesis/v1/examples',
    ).listSync().map((e) => e.uri.pathSegments.last.split('.').first).toSet();
    expect(sequences.values.expand((s) => s).toSet(), files);
  });

  for (final MapEntry<String, List<String>> sequence in sequences.entries) {
    test(
      'exemples du contrat en strict, sans erreur : ${sequence.key}',
      () async {
        final List<Map<String, Object?>> messages = <Map<String, Object?>>[
          for (final String name in sequence.value) ..._example(name),
        ];
        expect(await _run(messages), isEmpty);
      },
    );
  }

  for (final String name in <String>[
    'act1-replay',
    'act2-replay',
    'act3-replay',
    'crashlist-replay',
  ]) {
    test('journal $name en strict, sans erreur', () async {
      expect(await _run(_journal(name)), isEmpty);
    });
  }
}
