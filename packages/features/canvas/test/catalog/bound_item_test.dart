import 'package:a2ui_core/a2ui_core.dart'
    show A2uiProtocolVersion, AgentToRendererMessage;
import 'package:a2ui_flutter/a2ui_flutter.dart'
    show A2uiSurface, CatalogImplementation, ComponentImplementation;
import 'package:entity_catalog/entity_catalog.dart' show GenesisWire;
import 'package:feature_canvas/feature_canvas.dart' show GenesisEngine;
import 'package:feature_canvas/src/catalog/bound_item.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Forme du fil, version de l'item et version du catalogue qui le porte
/// (aucune avant 1.0).
typedef _Case = ({
  GenesisWire wire,
  A2uiProtocolVersion version,
  A2uiProtocolVersion? catalogVersion,
});

const List<_Case> _cases = <_Case>[
  (
    wire: GenesisWire.v10,
    version: A2uiProtocolVersion.v1_0,
    catalogVersion: A2uiProtocolVersion.v1_0,
  ),
  (
    wire: GenesisWire.legacyV09,
    version: A2uiProtocolVersion.v0_9,
    catalogVersion: null,
  ),
];

void main() {
  // `data` déclare la liaison de sa version (`{"@path"}` en 1.0, `{"path"}`
  // en v0.9) : le moteur la traite comme une liaison et `props.value('data')`
  // rend l'objet du data model (piège 2 de genui-migration-to-a2ui-packages ;
  // `generic_binder.dart` ne résout `@path` que si le schéma le déclare).
  for (final _Case c in _cases) {
    testWidgets("A2UI ${c.wire.version} : props.value('data') rend l'objet lié "
        'du data model', (tester) async {
      AgentToRendererMessage msg(Map<String, Object?> body) =>
          AgentToRendererMessage.fromJson(<String, dynamic>{
            'version': c.wire.version,
            ...body,
          });
      final List<Object> seen = <Object>[];
      final GenesisEngine engine = GenesisEngine(
        catalogs: <CatalogImplementation>[
          CatalogImplementation(
            id: c.wire.catalogId,
            protocolVersion: c.catalogVersion,
            components: <ComponentImplementation>[
              boundCatalogItem<Map<Object?, Object?>>(
                version: c.version,
                name: 'KeyIndicator',
                description: 'Test de liaison.',
                parse: (Object raw) => raw is Map ? raw : null,
                build:
                    (
                      BuildContext context,
                      Map<Object?, Object?> value,
                      String id,
                    ) {
                      seen.add(value);
                      return Text('${value['label']}', key: Key('bound-$id'));
                    },
              ),
            ],
          ),
        ],
      );
      addTearDown(engine.dispose);
      for (final AgentToRendererMessage m in <AgentToRendererMessage>[
        msg(<String, Object?>{
          'createSurface': <String, Object?>{
            'surfaceId': 'kpi',
            'catalogId': c.wire.catalogId,
          },
        }),
        msg(<String, Object?>{
          'updateComponents': <String, Object?>{
            'surfaceId': 'kpi',
            'components': <Object?>[
              <String, Object?>{
                'id': 'root',
                'component': 'KeyIndicator',
                'data': <String, Object?>{c.wire.bindingKey: '/kpi'},
              },
            ],
          },
        }),
        msg(<String, Object?>{
          'updateDataModel': <String, Object?>{
            'surfaceId': 'kpi',
            'path': '/kpi',
            'value': <String, Object?>{'label': 'Sessions sans crash'},
          },
        }),
      ]) {
        expect(engine.apply(m), isEmpty);
      }

      expect(engine.surfaceOf('kpi'), isNotNull);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: A2uiSurface(surface: engine.surfaceOf('kpi')!),
        ),
      );

      expect(find.byKey(const Key('bound-kpi')), findsOneWidget);
      expect(find.text('Sessions sans crash'), findsOneWidget);
      expect(seen.last, <String, Object?>{'label': 'Sessions sans crash'});
    });
  }
}
