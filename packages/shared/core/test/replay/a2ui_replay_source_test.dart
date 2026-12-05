import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart';

const _createSurface =
    '{"t_ms": 0, "message": {"version":"1.0","createSurface":{"surfaceId":"s1","catalogId":"c"}}}';
const _updateComponents =
    '{"t_ms": 300, "message": {"version":"1.0","updateComponents":{"surfaceId":"s1","components":[{"id":"root","component":"KeyIndicator"}]}}}';
const _updateDataModel =
    '{"t_ms": 1000, "message": {"version":"1.0","updateDataModel":{"surfaceId":"s1","path":"/a","value":1}}}';

/// Ligne v0.9 (journal enregistré avant la spec 024).
String _legacyLine(int tMs) =>
    '{"t_ms": $tMs, "message": {"version":"v0.9","deleteSurface":{"surfaceId":"s1"}}}';

void main() {
  group('A2uiReplaySource', () {
    late List<Duration> delays;

    A2uiReplaySource build(List<String> lines, {Set<String>? admitted}) {
      delays = [];
      return admitted == null
          ? A2uiReplaySource(
              lines: Stream.fromIterable(lines),
              delay: (d) async => delays.add(d),
            )
          : A2uiReplaySource(
              lines: Stream.fromIterable(lines),
              delay: (d) async => delays.add(d),
              admittedVersions: admitted,
            );
    }

    test('émet les trois messages dans l\'ordre', () async {
      final source = build([
        _createSurface,
        _updateComponents,
        _updateDataModel,
      ]);

      final entries = await source.entries().toList();

      expect(entries.map((e) => e.raw.keys.toSet().difference({'version'})), [
        {'createSurface'},
        {'updateComponents'},
        {'updateDataModel'},
      ]);
      expect(entries.every((e) => e.raw['version'] == '1.0'), isTrue);
    });

    test('entries() fournit la ligne brute, non normalisée', () async {
      final source = build([_createSurface, _updateComponents]);

      final entries = await source.entries().toList();

      expect(entries.map((e) => e.raw), [
        {
          'version': '1.0',
          'createSurface': {'surfaceId': 's1', 'catalogId': 'c'},
        },
        {
          'version': '1.0',
          'updateComponents': {
            'surfaceId': 's1',
            'components': <Object?>[
              {'id': 'root', 'component': 'KeyIndicator'},
            ],
          },
        },
      ]);
      // Le décodeur normaliserait (il ajoute `sendDataModel`) : la ligne
      // brute, elle, reste celle de la source.
      expect(
        (entries.first.raw['createSurface']! as Map<String, Object?>)
            .containsKey('sendDataModel'),
        isFalse,
      );
    });

    test('attend l\'écart relatif entre deux t_ms', () async {
      final source = build([
        _createSurface,
        _updateComponents,
        _updateDataModel,
      ]);

      await source.entries().toList();

      expect(delays, [
        const Duration(milliseconds: 300),
        const Duration(milliseconds: 700),
      ]);
    });

    test('ignore les lignes vides', () async {
      final source = build(['', _createSurface, '  ']);

      expect(await source.entries().length, 1);
    });

    test('rejette un JSON invalide avec le numéro de ligne', () {
      final source = build([_createSurface, '{pas du json']);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>()
              .having((e) => e.lineNumber, 'lineNumber', 2)
              .having((e) => e.message, 'message', contains('JSON')),
        ),
      );
    });

    test('rejette une version non admise', () {
      final source = build([
        '{"t_ms": 0, "message": {"version":"v0.8","createSurface":{}}}',
      ]);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.message,
            'message',
            contains('"1.0"'),
          ),
        ),
      );
    });

    test('rejette un journal v0.9 par défaut (1.0 seule admise)', () {
      final source = build([_legacyLine(0)]);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.lineNumber,
            'lineNumber',
            1,
          ),
        ),
      );
    });

    test('lit un journal v0.9 si v0.9 est admise', () async {
      final source = build(
        [_legacyLine(0), _legacyLine(10)],
        admitted: <String>{'1.0', 'v0.9'},
      );

      final entries = await source.entries().toList();

      expect(entries.map((e) => e.raw['version']), ['v0.9', 'v0.9']);
    });

    test('rejette un journal mixte à la première ligne divergente', () {
      final source = build(
        [
          '',
          _legacyLine(0),
          _legacyLine(10),
          _createSurface.replaceFirst('"t_ms": 0', '"t_ms": 20'),
          _legacyLine(30),
        ],
        admitted: <String>{'1.0', 'v0.9'},
      );

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>()
              .having((e) => e.lineNumber, 'lineNumber', 4)
              .having((e) => e.message, 'message', contains('"v0.9"'))
              .having((e) => e.message, 'message', isNot(contains('"1.0"'))),
        ),
      );
    });

    test('rejette un journal mixte qui commence en 1.0', () {
      final source = build(
        [_createSurface, _legacyLine(10)],
        admitted: <String>{'1.0', 'v0.9'},
      );

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.lineNumber,
            'lineNumber',
            2,
          ),
        ),
      );
    });

    test('rejette une ligne à deux corps avec le numéro de ligne', () {
      final source = build([
        _createSurface,
        '{"t_ms": 10, "message": {"version":"1.0",'
            '"createSurface":{"surfaceId":"s1","catalogId":"c"},'
            '"updateComponents":{"surfaceId":"s1","components":'
            '[{"id":"root","component":"KeyIndicator"}]}}}',
      ]);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>()
              .having((e) => e.lineNumber, 'lineNumber', 2)
              .having((e) => e.message, 'message', contains('exactly one')),
        ),
      );
    });

    test('rejette un corps mal formé avec le numéro de ligne', () {
      final source = build([
        '{"t_ms": 0, "message": {"version":"1.0","createSurface":{}}}',
      ]);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.lineNumber,
            'lineNumber',
            1,
          ),
        ),
      );
    });

    test('rejette un t_ms manquant', () {
      final source = build(['{"message": {"version":"1.0"}}']);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>().having(
            (e) => e.message,
            'message',
            contains('t_ms'),
          ),
        ),
      );
    });

    test('rejette un t_ms décroissant', () {
      final source = build([_updateComponents, _createSurface]);

      expect(
        source.entries().toList(),
        throwsA(
          isA<A2uiReplayFormatException>()
              .having((e) => e.lineNumber, 'lineNumber', 2)
              .having((e) => e.message, 'message', contains('décroissant')),
        ),
      );
    });

    test('rejette un message absent', () {
      final source = build(['{"t_ms": 0}']);

      expect(
        source.entries().toList(),
        throwsA(isA<A2uiReplayFormatException>()),
      );
    });
  });
}
