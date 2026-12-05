import 'dart:convert';
import 'dart:io';

import 'package:feature_canvas/feature_canvas.dart' show A2uiGate;
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:genesis_canvas/app/scenario/a2ui_wire_policy_of.dart';
import 'package:genesis_canvas/app/scenario/scenario_player.dart';
import 'package:shared_core/shared_core.dart';

/// Faux paquet d'assets : frontière plateforme, contenu par chemin.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.assets);

  final Map<String, String> assets;
  final List<String> requested = <String>[];

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    final text = assets[key];
    if (text == null) throw FlutterError('asset absent : $key');
    return ByteData.sublistView(Uint8List.fromList(text.codeUnits));
  }
}

/// Paquet d'assets en octets (l'asset contient de l'UTF-8).
class _Utf8Bundle extends CachingAssetBundle {
  _Utf8Bundle(this.assets);

  final Map<String, List<int>> assets;

  @override
  Future<ByteData> load(String key) async {
    final bytes = assets[key];
    if (bytes == null) throw FlutterError('asset absent : $key');
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

const _jsonl = '''
{"t_ms": 0, "message": {"version":"v0.9","createSurface":{"surfaceId":"s1","catalogId":"c"}}}
{"t_ms": 200, "message": {"version":"v0.9","updateComponents":{"surfaceId":"s1","components":[{"id":"root","component":"KeyIndicator"}]}}}

{"t_ms": 500, "message": {"version":"v0.9","updateDataModel":{"surfaceId":"s1"}}}
''';

/// Versions admises par l'app pour un scénario embarqué : le fil 1.0 et les
/// journaux v0.9 (spec 024, C3).
const Set<String> _admitted = <String>{'1.0', 'v0.9'};

void main() {
  group('ScenarioPlayer', () {
    test('refuse un scénario dont la version n\'est pas admise', () async {
      final player = ScenarioPlayer(
        bundle: _FakeBundle(<String, String>{
          'assets/replays/demo.jsonl': _jsonl,
        }),
        admittedVersions: const <String>{'1.0'},
        delay: (_) async {},
      );

      expect(
        player.entries('demo').toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.lineNumber,
            'lineNumber',
            1,
          ),
        ),
      );
    });

    test('refuse un scénario mixte (v0.9 puis 1.0)', () async {
      const String mixed =
          '$_jsonl'
          '{"t_ms": 600, "message": {"version":"1.0","deleteSurface":{"surfaceId":"s1"}}}\n';
      final player = ScenarioPlayer(
        bundle: _FakeBundle(<String, String>{
          'assets/replays/demo.jsonl': mixed,
        }),
        admittedVersions: _admitted,
        delay: (_) async {},
      );

      expect(
        player.entries('demo').toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.lineNumber,
            'lineNumber',
            5,
          ),
        ),
      );
    });

    test(
      'envoie les messages dans l\'ordre depuis replays/<scénario>.jsonl',
      () async {
        final bundle = _FakeBundle(<String, String>{
          'assets/replays/demo.jsonl': _jsonl,
        });
        final delays = <Duration>[];
        final player = ScenarioPlayer(
          bundle: bundle,
          admittedVersions: _admitted,
          delay: (d) async => delays.add(d),
        );

        final received = await player.entries('demo').toList();

        expect(bundle.requested, <String>['assets/replays/demo.jsonl']);
        expect(
          received.map(
            (m) => m.raw.keys.toSet().difference({'version'}).single,
          ),
          <String>['createSurface', 'updateComponents', 'updateDataModel'],
        );
        expect(delays, const <Duration>[
          Duration(milliseconds: 200),
          Duration(milliseconds: 300),
        ]);
      },
    );

    test('lit l\'asset act1-replay versionné : douze messages que le gate '
        'valide tous (toJson = ligne brute)', () async {
      final file = File('assets/replays/act1-replay.jsonl');
      final bundle = _Utf8Bundle(<String, List<int>>{
        'assets/replays/act1-replay.jsonl': file.readAsBytesSync(),
      });
      final raws = const LineSplitter()
          .convert(utf8.decode(file.readAsBytesSync()))
          .map((l) => (jsonDecode(l) as Map<String, Object?>)['message'])
          .toList();

      final messages = await ScenarioPlayer(
        bundle: bundle,
        admittedVersions: _admitted,
        delay: (_) async {},
      ).entries('act1-replay').toList();

      expect(messages, hasLength(12));
      // La ligne brute est transmise telle quelle, pour la validation.
      expect(messages.map((m) => m.raw), raws);
    });

    for (final (name, count, detail) in const [
      ('act1-replay', 12, 'douze messages : l\'acte 1 en A2UI 1.0'),
      (
        'act1-replay-v09',
        12,
        'douze messages : l\'acte 1 enregistré en A2UI v0.9 (spec 024, C4)',
      ),
      (
        'act2-replay',
        19,
        'dix-neuf messages : acte 1, quatre updateDataModel, puis la '
            'création de la Barre d\'actions',
      ),
      (
        'act3-replay',
        20,
        'vingt messages : l\'acte 2 puis le résultat du clic sur « Bloquer la '
            'release »',
      ),
      (
        'crashlist-replay',
        15,
        'quinze messages : l\'acte 1 puis la création de la liste des crashs',
      ),
    ]) {
      test(
        'lit l\'asset $name versionné : $detail, que le gate accepte tous',
        () async {
          final file = File('assets/replays/$name.jsonl');
          final bundle = _Utf8Bundle(<String, List<int>>{
            'assets/replays/$name.jsonl': file.readAsBytesSync(),
          });
          final messages = await ScenarioPlayer(
            bundle: bundle,
            admittedVersions: _admitted,
            delay: (_) async {},
          ).entries(name).toList();
          expect(messages, hasLength(count));

          final rejected = <String>[];
          // Politique de l'app pour un scénario embarqué (spec 024, C3).
          final gate = A2uiGate(
            policy: a2uiWirePolicyOf(const GenesisConfig(), recorded: true),
            onRejected: rejected.add,
          );
          addTearDown(gate.dispose);
          final accepted = gate.accepted.toList();
          gate.attach(A2uiGate.replayEvents(Stream.fromIterable(messages)));

          expect(await accepted, hasLength(count));
          expect(rejected, isEmpty);
        },
      );
    }

    test('scénario inconnu : l\'erreur remonte', () async {
      final player = ScenarioPlayer(
        bundle: _FakeBundle(<String, String>{}),
        admittedVersions: _admitted,
      );

      expect(player.entries('absent').toList(), throwsA(isA<FlutterError>()));
    });

    test('ligne invalide : A2uiReplayFormatException', () async {
      final player = ScenarioPlayer(
        bundle: _FakeBundle(<String, String>{
          'assets/replays/mauvais.jsonl': 'pas du json',
        }),
        admittedVersions: _admitted,
      );

      expect(
        player.entries('mauvais').toList(),
        throwsA(isA<A2uiReplayFormatException>()),
      );
    });
  });
}
