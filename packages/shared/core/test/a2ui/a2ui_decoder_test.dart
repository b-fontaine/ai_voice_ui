import 'dart:convert';
import 'dart:io';

import 'package:shared_core/shared_core.dart';
import 'package:flutter_test/flutter_test.dart';

/// `protocolVersion` du contrat `genesis` v2 (source unique de la version du
/// fil, spec 024 P7).
String _contractProtocolVersion() {
  var dir = Directory.current.absolute;
  while (!File('${dir.path}/contracts/a2ui/genesis/v2/catalog.json')
      .existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('contracts/ introuvable');
    dir = parent;
  }
  final Object? catalog = jsonDecode(
    File('${dir.path}/contracts/a2ui/genesis/v2/catalog.json')
        .readAsStringSync(),
  );
  return (catalog! as Map<String, Object?>)['protocolVersion']! as String;
}

/// Versions admises pour relire un journal A2UI v0.9.
const Set<String> _legacy = <String>{'v0.9'};

void main() {
  group('A2uiDecoder', () {
    final valid = <String, Map<String, Object?>>{
      'createSurface': {
        'version': '1.0',
        'createSurface': {'surfaceId': 's1', 'catalogId': 'c'},
      },
      'updateComponents': {
        'version': '1.0',
        'updateComponents': {
          'surfaceId': 's1',
          'components': <Object?>[
            {'id': 'root', 'component': 'KeyIndicator'},
          ],
        },
      },
      'updateDataModel': {
        'version': '1.0',
        'updateDataModel': {
          'surfaceId': 's1',
          'path': '/crashFree',
          'value': '99,57 %',
        },
      },
      'deleteSurface': {
        'version': '1.0',
        'deleteSurface': {'surfaceId': 's1'},
      },
    };

    for (final entry in valid.entries) {
      test('décode un message ${entry.key} 1.0', () {
        final message = A2uiDecoder.decode(entry.value);
        expect(message.version, '1.0');
        expect(message.toJson().keys, contains(entry.key));
      });
    }

    test('accepte une Map<String, dynamic>', () {
      final Map<String, dynamic> raw = Map<String, dynamic>.from(
        valid['deleteSurface']!,
      );
      expect(A2uiDecoder.decode(raw).version, '1.0');
    });

    test('la version est celle du contrat genesis v2', () {
      expect(A2uiDecoder.version, _contractProtocolVersion());
    });

    test('refuse v0.9 par défaut', () {
      expect(
        () => A2uiDecoder.decode({
          'version': 'v0.9',
          'deleteSurface': {'surfaceId': 's1'},
        }),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    test('accepte v0.9 si elle est admise', () {
      final message = A2uiDecoder.decode({
        'version': 'v0.9',
        'deleteSurface': {'surfaceId': 's1'},
      }, admitted: _legacy);
      expect(message.version, 'v0.9');
    });

    test('refuse 1.0 si seule v0.9 est admise', () {
      expect(
        () => A2uiDecoder.decode({
          'version': '1.0',
          'deleteSurface': {'surfaceId': 's1'},
        }, admitted: _legacy),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    test('accepte les deux versions si elles sont admises', () {
      for (final String version in <String>['1.0', 'v0.9']) {
        expect(
          A2uiDecoder.decode(
            {
              'version': version,
              'deleteSurface': {'surfaceId': 's1'},
            },
            admitted: <String>{'1.0', 'v0.9'},
          ).version,
          version,
        );
      }
    });

    test('l\'erreur de version ne recopie pas la valeur reçue', () {
      const received = 'VERSION-RECUE-42';
      try {
        A2uiDecoder.decode({
          'version': received,
          'deleteSurface': {'surfaceId': 's1'},
        });
        fail('une A2uiDecodeException était attendue');
      } on A2uiDecodeException catch (e) {
        expect(e.message, isNot(contains(received)));
        expect(e.message, contains('"1.0"'));
      }
    });

    test('refuse une version non admise', () {
      expect(
        () => A2uiDecoder.decode({
          'version': 'v0.8',
          'createSurface': <String, Object?>{},
        }),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    // `a2ui_core` lit aussi v0.9 et v0.9.1 : seules les versions admises
    // passent (1.0 par défaut, spec 024).
    for (final String version in <String>['v0.9.1', 'v0.9', '1.0.0']) {
      test('refuse la version $version, pourtant lue par le moteur', () {
        expect(
          () => A2uiDecoder.decode({
            'version': version,
            'deleteSurface': {'surfaceId': 's1'},
          }),
          throwsA(isA<A2uiDecodeException>()),
        );
      });
    }

    test('refuse un message sans version', () {
      expect(
        () => A2uiDecoder.decode({
          'deleteSurface': {'surfaceId': 's1'},
        }),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    test('refuse un champ inconnu dans le corps', () {
      expect(
        () => A2uiDecoder.decode({
          'version': '1.0',
          'createSurface': {'surfaceId': 's1', 'catalogId': 'c', 'extra': 1},
        }),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    test('refuse un updateComponents sans composant', () {
      expect(
        () => A2uiDecoder.decode({
          'version': '1.0',
          'updateComponents': {'surfaceId': 's1', 'components': <Object?>[]},
        }),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    test('refuse un corps invalide', () {
      expect(
        () => A2uiDecoder.decode({
          'version': '1.0',
          'createSurface': <String, Object?>{},
        }),
        throwsA(isA<A2uiDecodeException>()),
      );
    });

    test('refuse une entrée qui n\'est pas une Map', () {
      for (final raw in <Object?>[null, 'texte', 42, <Object?>[]]) {
        expect(
          () => A2uiDecoder.decode(raw),
          throwsA(isA<A2uiDecodeException>()),
        );
      }
    });

    test('le message d\'erreur ne contient jamais le corps brut', () {
      const secret = 'SECRET-CORPS-123';
      try {
        A2uiDecoder.decode({
          'version': '1.0',
          'createSurface': {'surfaceId': secret, 'catalogId': 7},
        });
        fail('une A2uiDecodeException était attendue');
      } on A2uiDecodeException catch (e) {
        expect(e.message, isNot(contains(secret)));
        expect(e.toString(), isNot(contains(secret)));
      }
    });
  });
}
