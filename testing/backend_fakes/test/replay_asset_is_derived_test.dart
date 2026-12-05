import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:testing_backend_fakes/testing_backend_fakes.dart';

// Les assets de rejeu sont des artefacts dérivés du contrat (A5d) : le
// script les produit et les fichiers versionnés lui sont identiques. Après un
// changement du contrat : `dart run tool/gen_replay.dart --scenario SCÉNARIO
// [--contract v1] --out ../../apps/genesis_canvas/assets/replays/ASSET`.
// Les quatre scénarios sont en A2UI 1.0 (contrat `genesis` v2) ;
// `act1-replay-v09.jsonl` est l'acte 1 du contrat v1, journal A2UI v0.9
// (spec 024, C4).

/// Racine du dépôt : `contracts/a2ui/genesis/<v>` est 4 niveaux au-dessous.
Future<Directory> _root() async =>
    (await ContractFixtures.genesisDirectory()).parent.parent.parent.parent;

/// Sortie standard de `tool/gen_replay.dart` avec [args].
Future<String> _script(List<String> args) async {
  final result = await Process.run('dart', <String>[
    'run',
    'tool/gen_replay.dart',
    ...args,
  ], workingDirectory: Directory.current.path);
  expect(result.exitCode, 0, reason: '${result.stderr}');
  return result.stdout as String;
}

void main() {
  group('chaque asset versionné est identique à la sortie du script', () {
    for (final (asset, args) in <(String, List<String>)>[
      ('act1-replay.jsonl', <String>[]),
      ('act2-replay.jsonl', <String>['--scenario', 'act2']),
      ('act3-replay.jsonl', <String>['--scenario', 'act3']),
      ('crashlist-replay.jsonl', <String>['--scenario', 'crashlist']),
      ('act1-replay-v09.jsonl', <String>['--contract', 'v1']),
    ]) {
      test(asset, () async {
        final file = File.fromUri(
          (await _root()).uri.resolve(
            'apps/genesis_canvas/assets/replays/$asset',
          ),
        );
        expect(file.existsSync(), isTrue, reason: 'asset de rejeu introuvable');
        expect(
          file.readAsStringSync(),
          await _script(args),
          reason: 'asset périmé : régénérer avec tool/gen_replay.dart',
        );
      });
    }
  });

  test('les scénarios embarqués sont en A2UI 1.0, liaison @path, catalogue '
      'genesis v2', () async {
    for (final text in <String>[
      await ContractFixtures.act1ReplayJsonl(),
      await ContractFixtures.act2ReplayJsonl(),
      await ContractFixtures.act3ReplayJsonl(),
      await ContractFixtures.crashlistReplayJsonl(),
    ]) {
      for (final line in const LineSplitter().convert(text)) {
        final message =
            (jsonDecode(line) as Map<String, Object?>)['message']! as Map;
        expect(message['version'], '1.0');
      }
      expect(text, contains('"@path":'));
      expect(text, isNot(contains('"data":{"path"')));
      expect(text, contains(ContractFixtures.defaultCatalogId));
      expect(text, isNot(contains(ContractFixtures.legacyCatalogId)));
    }
  });

  test('act1-replay-v09 : même acte 1 en A2UI v0.9 sur le catalogue genesis '
      'v1, mêmes horodatages et mêmes surfaces', () async {
    final v10 = const LineSplitter()
        .convert(await ContractFixtures.act1ReplayJsonl())
        .map((l) => jsonDecode(l) as Map<String, Object?>)
        .toList();
    final v09 = const LineSplitter()
        .convert(
          await ContractFixtures.act1ReplayJsonl(
            contract: GenesisContractDir.v1,
          ),
        )
        .map((l) => jsonDecode(l) as Map<String, Object?>)
        .toList();
    expect(v09, hasLength(v10.length));
    for (var i = 0; i < v09.length; i++) {
      expect(v09[i]['t_ms'], v10[i]['t_ms']);
      final old = v09[i]['message']! as Map<String, Object?>;
      final current = v10[i]['message']! as Map<String, Object?>;
      expect(old['version'], 'v0.9');
      expect(
        old.keys.where((k) => k != 'version'),
        current.keys.where((k) => k != 'version'),
      );
    }
    final text = await ContractFixtures.act1ReplayJsonl(
      contract: GenesisContractDir.v1,
    );
    expect(text, contains(ContractFixtures.legacyCatalogId));
    expect(text, contains('"data":{"path":'));
    expect(text, isNot(contains('"@path"')));
  });

  test('une option de contrat inconnue est refusée', () async {
    final result = await Process.run('dart', <String>[
      'run',
      'tool/gen_replay.dart',
      '--contract',
      'v9',
    ], workingDirectory: Directory.current.path);
    expect(result.exitCode, 64);
  });

  test('le script produit exactement le rejeu dérivé du contrat', () async {
    final dir = await Directory.systemTemp.createTemp('gen_replay_');
    addTearDown(() => dir.delete(recursive: true));
    final out = File('${dir.path}/act1-replay.jsonl');

    final result = await Process.run('dart', <String>[
      'run',
      'tool/gen_replay.dart',
      '--out',
      out.path,
    ], workingDirectory: Directory.current.path);
    expect(result.exitCode, 0, reason: '${result.stderr}');

    final expected = await ContractFixtures.act1ReplayJsonl();
    expect(out.readAsStringSync(), expected);
  });

  test('le rejeu contient les douze messages, catalogId substitué', () async {
    final text = await ContractFixtures.act1ReplayJsonl(
      catalogId: 'https://exemple.test/c/v1',
    );
    final lines = const LineSplitter().convert(text);
    expect(lines, hasLength(12));
    expect(text, isNot(contains(r'${CATALOG_ID}')));
    expect(RegExp('https://exemple.test/c/v1').allMatches(text), hasLength(4));
    var previous = -1;
    for (final line in lines) {
      final entry = jsonDecode(line) as Map<String, Object?>;
      expect(entry.keys, <String>['t_ms', 'message']);
      final t = entry['t_ms']! as int;
      expect(t, greaterThan(previous));
      previous = t;
      expect((entry['message']! as Map)['version'], '1.0');
    }
  });

  test('sans catalogId, le défaut est celui de la configuration', () async {
    final text = await ContractFixtures.act1ReplayJsonl();
    expect(text, contains(ContractFixtures.defaultCatalogId));
  });

  group('rejeu de l\'acte 2', () {
    test('acte 1 (douze messages), quatre updateDataModel, puis la création de '
        'la Barre d\'actions : dix-neuf lignes, horodatage strictement '
        'croissant', () async {
      final act1 = const LineSplitter().convert(
        await ContractFixtures.act1ReplayJsonl(),
      );
      final lines = const LineSplitter().convert(
        await ContractFixtures.act2ReplayJsonl(),
      );
      expect(lines, hasLength(19));
      // Les douze premières lignes sont celles de l'acte 1, à l'identique.
      expect(lines.take(12).toList(), act1);

      final entries = lines
          .map((l) => jsonDecode(l) as Map<String, Object?>)
          .toList();
      final times = entries.map((e) => e['t_ms']! as int).toList();
      for (var i = 1; i < times.length; i++) {
        expect(times[i], greaterThan(times[i - 1]));
      }
      for (final entry in entries.skip(12).take(4)) {
        final message = entry['message']! as Map<String, Object?>;
        expect(message.keys.toSet(), <String>{'version', 'updateDataModel'});
      }
      // Les mutations visent les surfaces de l'acte 1.
      final act1Surfaces = (await ContractFixtures.act1Surfaces())
          .map((s) => s.surfaceId)
          .toList();
      final mutated = entries
          .skip(12)
          .take(4)
          .map(
            (e) =>
                ((e['message']! as Map)['updateDataModel']! as Map)['surfaceId']
                    as String,
          )
          .toList();
      expect(mutated, act1Surfaces);

      // La Barre d'actions arrive après la mutation de la checklist (A2).
      final actions = (await ContractFixtures.actionsMessages());
      expect(entries.skip(16).map((e) => e['message']).toList(), actions);
    });

    test('catalogId substitué dans tout le rejeu', () async {
      final text = await ContractFixtures.act2ReplayJsonl(
        catalogId: 'https://exemple.test/c/v1',
      );
      expect(text, isNot(contains(r'${CATALOG_ID}')));
    });
  });

  group('rejeu de l\'acte 3', () {
    test('actes 1 et 2 à l\'identique, puis le résultat du clic sur '
        '« Bloquer la release » : vingt lignes', () async {
      final act2 = const LineSplitter().convert(
        await ContractFixtures.act2ReplayJsonl(),
      );
      final lines = const LineSplitter().convert(
        await ContractFixtures.act3ReplayJsonl(),
      );
      expect(lines, hasLength(20));
      expect(lines.take(19).toList(), act2);

      final entries = lines
          .map((l) => jsonDecode(l) as Map<String, Object?>)
          .toList();
      final times = entries.map((e) => e['t_ms']! as int).toList();
      for (var i = 1; i < times.length; i++) {
        expect(times[i], greaterThan(times[i - 1]));
      }
      expect(
        entries.last['message'],
        (await ContractFixtures.actionResultMessages('block_release')).single,
      );
      final update =
          (entries.last['message']! as Map)['updateDataModel']! as Map;
      expect(update['path'], '/checklist/decisionStatus');
      expect(update['value'], 'Bloquée');
    });

    test('catalogId substitué dans tout le rejeu', () async {
      final text = await ContractFixtures.act3ReplayJsonl(
        catalogId: 'https://exemple.test/c/v1',
      );
      expect(text, isNot(contains(r'${CATALOG_ID}')));
    });
  });

  group('rejeu de la liste des crashs (012)', () {
    test('acte 1 à l\'identique, puis les trois messages de '
        '`crashlist-global.jsonl` : quinze lignes, horodatage strictement '
        'croissant', () async {
      final act1 = const LineSplitter().convert(
        await ContractFixtures.act1ReplayJsonl(),
      );
      final lines = const LineSplitter().convert(
        await ContractFixtures.crashlistReplayJsonl(),
      );
      expect(lines, hasLength(15));
      expect(lines.take(12).toList(), act1);

      final entries = lines
          .map((l) => jsonDecode(l) as Map<String, Object?>)
          .toList();
      final times = entries.map((e) => e['t_ms']! as int).toList();
      for (var i = 1; i < times.length; i++) {
        expect(times[i], greaterThan(times[i - 1]));
      }
      // La liste arrive 500 ms après la dernière surface de l'acte 1, les
      // messages espacés de 50 ms.
      expect(times.skip(12).toList(), <int>[2000, 2050, 2100]);

      final genesis = await ContractFixtures.genesisDirectory();
      final fixture = File.fromUri(
        genesis.uri.resolve('examples/crashlist-global.jsonl'),
      ).readAsLinesSync().where((l) => l.trim().isNotEmpty).toList();
      final expected = fixture
          .map(
            (l) => jsonDecode(
              l.replaceAll(
                ContractFixtures.catalogPlaceholder,
                ContractFixtures.defaultCatalogId,
              ),
            ),
          )
          .toList();
      expect(entries.skip(12).map((e) => e['message']).toList(), expected);
    });

    test('catalogId substitué dans tout le rejeu', () async {
      final text = await ContractFixtures.crashlistReplayJsonl(
        catalogId: 'https://exemple.test/c/v1',
      );
      expect(text, isNot(contains(r'${CATALOG_ID}')));
    });
  });
}
