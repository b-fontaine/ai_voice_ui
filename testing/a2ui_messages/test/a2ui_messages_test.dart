import 'package:entity_catalog/entity_catalog.dart';
import 'package:test/test.dart';
import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

void main() {
  group('par défaut, A2UI 1.0 sur le catalogue genesis v2', () {
    const A2uiMessages wire = A2uiMessages();

    test('createSurface porte la version, le catalogue et sendDataModel', () {
      expect(wire.createSurface('kpi'), <String, Object?>{
        'version': '1.0',
        'createSurface': <String, Object?>{
          'surfaceId': 'kpi',
          'catalogId': GenesisContract.defaultCatalogId,
          'sendDataModel': false,
        },
      });
    });

    test('un catalogId explicite remplace celui de la forme du fil', () {
      final Map<String, Object?> body =
          wire.createSurface(
                'kpi',
                catalogId: 'https://autre.test/c',
              )['createSurface']!
              as Map<String, Object?>;
      expect(body['catalogId'], 'https://autre.test/c');
    });

    test('la liaison data est {"@path": …}', () {
      expect(wire.updateComponents('kpi'), <String, Object?>{
        'version': '1.0',
        'updateComponents': <String, Object?>{
          'surfaceId': 'kpi',
          'components': <Object?>[
            <String, Object?>{
              'id': 'root',
              'component': 'KeyIndicator',
              'data': <String, Object?>{'@path': '/kpi'},
            },
          ],
        },
      });
      expect(wire.binding('/x'), <String, Object?>{'@path': '/x'});
    });

    test('updateDataModel garde la clé path et porte toujours value', () {
      expect(wire.updateDataModel('kpi', 3), <String, Object?>{
        'version': '1.0',
        'updateDataModel': <String, Object?>{
          'surfaceId': 'kpi',
          'path': '/kpi',
          'value': 3,
        },
      });
      final Map<String, Object?> body =
          wire.updateDataModel('kpi', null, path: '/kpi/a')['updateDataModel']!
              as Map<String, Object?>;
      expect(body.containsKey('value'), isTrue);
      expect(body['path'], '/kpi/a');
    });

    test('deleteSurface', () {
      expect(wire.deleteSurface('kpi'), <String, Object?>{
        'version': '1.0',
        'deleteSurface': <String, Object?>{'surfaceId': 'kpi'},
      });
    });
  });

  test(
    'forme héritée (journaux v0.9) : version, catalogue v1, liaison path',
    () {
      const A2uiMessages legacy = A2uiMessages(GenesisWire.legacyV09);
      expect(legacy.createSurface('kpi')['version'], 'v0.9');
      expect(
        (legacy.createSurface('kpi')['createSurface']!
            as Map<String, Object?>)['catalogId'],
        GenesisContract.legacyCatalogId,
      );
      expect(legacy.binding('/kpi'), <String, Object?>{'path': '/kpi'});
    },
  );

  test('chaque appel rend une copie modifiable et indépendante', () {
    const A2uiMessages wire = A2uiMessages();
    final Map<String, Object?> a = wire.updateComponents('kpi');
    final List<Object?> components =
        (a['updateComponents']! as Map<String, Object?>)['components']!
            as List<Object?>;
    (components.single! as Map<String, Object?>)['color'] = '#f00';
    expect(
      ((wire.updateComponents('kpi')['updateComponents']!
                  as Map<String, Object?>)['components']!
              as List<Object?>)
          .single,
      isNot(contains('color')),
    );
  });
}
