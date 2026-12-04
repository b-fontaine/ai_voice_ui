import 'package:a2ui_core/a2ui_core.dart' show AgentToRendererMessage;
import 'package:a2ui_flutter/a2ui_flutter.dart'
    show A2uiSurface, CatalogImplementation, ComponentImplementation;
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;
import 'package:feature_canvas/feature_canvas.dart' show GenesisEngine;
import 'package:feature_canvas/src/catalog/bound_item.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

AgentToRendererMessage _msg(Map<String, Object?> body) =>
    AgentToRendererMessage.fromJson(<String, dynamic>{
      'version': 'v0.9',
      ...body,
    });

void main() {
  // `data` porte `{path}` : le moteur la traite comme une liaison
  // (`_isDynamicBranch`) et `props.value('data')` rend l'objet du data model
  // (piège 2 de genui-migration-to-a2ui-packages).
  testWidgets("props.value('data') rend l'objet lié du data model", (
    tester,
  ) async {
    final List<Object> seen = <Object>[];
    final GenesisEngine engine = GenesisEngine(
      catalog: CatalogImplementation(
        id: GenesisContract.defaultCatalogId,
        components: <ComponentImplementation>[
          boundCatalogItem<Map<Object?, Object?>>(
            name: 'KeyIndicator',
            description: 'Test de liaison.',
            parse: (Object raw) => raw is Map ? raw : null,
            build:
                (BuildContext context, Map<Object?, Object?> value, String id) {
                  seen.add(value);
                  return Text('${value['label']}', key: Key('bound-$id'));
                },
          ),
        ],
      ),
    );
    addTearDown(engine.dispose);
    for (final AgentToRendererMessage m in <AgentToRendererMessage>[
      _msg(<String, Object?>{
        'createSurface': <String, Object?>{
          'surfaceId': 'kpi',
          'catalogId': GenesisContract.defaultCatalogId,
        },
      }),
      _msg(<String, Object?>{
        'updateComponents': <String, Object?>{
          'surfaceId': 'kpi',
          'components': <Object?>[
            <String, Object?>{
              'id': 'root',
              'component': 'KeyIndicator',
              'data': <String, Object?>{'path': '/kpi'},
            },
          ],
        },
      }),
      _msg(<String, Object?>{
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
