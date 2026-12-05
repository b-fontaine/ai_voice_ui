import 'package:a2ui_core/a2ui_core.dart'
    show A2uiRendererError, AgentToRendererMessage, ErrorMessage;
import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const String _catalogId = GenesisContract.defaultCatalogId;

AgentToRendererMessage _msg(Map<String, Object?> json) =>
    AgentToRendererMessage.fromJson(<String, dynamic>{
      'version': '1.0',
      ...json,
    });

AgentToRendererMessage _create(String id) => _msg(<String, Object?>{
  'createSurface': <String, Object?>{'surfaceId': id, 'catalogId': _catalogId},
});

AgentToRendererMessage _components(String id, String component) =>
    _msg(<String, Object?>{
      'updateComponents': <String, Object?>{
        'surfaceId': id,
        'components': <Object?>[
          <String, Object?>{
            'id': 'root',
            'component': component,
            'data': <String, Object?>{'@path': '/$id'},
          },
        ],
      },
    });

AgentToRendererMessage _data(String id, String path, Object? value) =>
    _msg(<String, Object?>{
      'updateDataModel': <String, Object?>{
        'surfaceId': id,
        'path': path,
        'value': value,
      },
    });

/// Laisse passer les erreurs qu'une surface signale en microtâche.
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late GenesisEngine engine;

  setUp(() {
    engine = GenesisEngine(catalogs: [genesisCatalog()]);
    addTearDown(engine.dispose);
  });

  test('apply ne lève jamais : un message refusé rend ses erreurs', () {
    late List<ErrorMessage> errors;
    expect(
      () => errors = engine.apply(_data('inconnue', '/inconnue', 1)),
      returnsNormally,
    );
    expect(errors, isNotEmpty);
    expect(engine.surfaceIds, isEmpty);
  });

  test('un createSurface en double donne INTEGRITY_ERROR', () {
    expect(engine.apply(_create('kpi')), isEmpty);

    final List<ErrorMessage> errors = engine.apply(_create('kpi'));

    expect(errors.map((e) => e.error.code), <String>['INTEGRITY_ERROR']);
    expect(engine.surfaceIds, <String>['kpi']);
  });

  test('surfaceIds suit l\'ordre de création', () {
    engine
      ..apply(_create('trend'))
      ..apply(_create('kpi'))
      ..apply(_create('reviews'));

    expect(engine.surfaceIds, <String>['trend', 'kpi', 'reviews']);
    expect(engine.surfaceOf('kpi')?.id, 'kpi');
    expect(engine.surfaceOf('absente'), isNull);
  });

  test(
    'clear() vide toutes les surfaces sans erreur et permet de recréer',
    () async {
      final List<A2uiRendererError> seen = <A2uiRendererError>[];
      engine.onError(seen.add);
      engine
        ..apply(_create('kpi'))
        ..apply(_create('trend'));

      engine.clear();
      await _flush();

      expect(engine.surfaceIds, isEmpty);
      expect(engine.apply(_create('kpi')), isEmpty);
      expect(seen, isEmpty);
    },
  );

  test('read rend l\'objet du data model', () {
    engine
      ..apply(_create('checklist'))
      ..apply(
        _data('checklist', '/checklist', <String, Object?>{
          'decisionStatus': 'Bloquée',
        }),
      );

    expect(engine.read('checklist', '/checklist'), <String, Object?>{
      'decisionStatus': 'Bloquée',
    });
    expect(engine.read('checklist', '/checklist/decisionStatus'), 'Bloquée');
    expect(engine.read('absente', '/x'), isNull);
  });

  test('onError reçoit les erreurs ; dispose() arrête l\'écoute', () async {
    final List<A2uiRendererError> seen = <A2uiRendererError>[];
    engine.onError(seen.add);

    engine.apply(_data('inconnue', '/inconnue', 1));
    await _flush();
    expect(seen, hasLength(1));

    engine.dispose();
    engine.apply(_data('inconnue', '/inconnue', 1));
    await _flush();
    expect(seen, hasLength(1));
  });

  test('onError : unsubscribe arrête l\'écoute', () async {
    final List<A2uiRendererError> seen = <A2uiRendererError>[];
    engine.onError(seen.add).unsubscribe();

    engine.apply(_data('inconnue', '/inconnue', 1));
    await _flush();

    expect(seen, isEmpty);
  });

  testWidgets(
    'un composant hors catalogue ne rend rien et signale une erreur',
    (tester) async {
      final List<A2uiRendererError> seen = <A2uiRendererError>[];
      engine.onError(seen.add);
      engine.apply(_create('kpi'));

      final List<ErrorMessage> errors = engine.apply(
        _components('kpi', 'Inconnu'),
      );
      expect(engine.surfaceOf('kpi'), isNotNull);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: A2uiSurface(surface: engine.surfaceOf('kpi')!),
        ),
      );

      expect(errors, isNotEmpty);
      expect(seen, isNotEmpty);
      expect(find.byKey(const Key('nodata-kpi')), findsNothing);
      expect(
        find.descendant(
          of: find.byType(A2uiSurface),
          matching: find.byType(SizedBox),
        ),
        findsOneWidget,
      );
    },
  );
}
