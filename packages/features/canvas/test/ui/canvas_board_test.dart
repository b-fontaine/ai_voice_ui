import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:a2ui_flutter/basic_catalog.dart' show basicCatalog;
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_design_system/shared_design_system.dart' show SceneTheme;

import '../support/messages.dart';

void main() {
  late GenesisEngine engine;
  late CanvasBloc bloc;

  /// Construit le moteur et le Bloc dans la zone du test : un Bloc créé dans
  /// `setUp` vit hors de la zone `FakeAsync` et `pump` ne vide pas ses flux.
  void createEngine() {
    engine = GenesisEngine(catalogs: [basicCatalog()]);
    bloc = CanvasBloc(engine);
    addTearDown(() async {
      await bloc.close();
      engine.dispose();
    });
  }

  late ValueNotifier<String?> highlight;

  Future<void> pumpBoard(WidgetTester tester, {String? highlightedSurfaceId}) {
    highlight = ValueNotifier<String?>(highlightedSurfaceId);
    addTearDown(highlight.dispose);
    return tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: BlocProvider<CanvasBloc>.value(
          value: bloc,
          child: CanvasBoard(
            key: const Key('canvas-board'),
            engine: engine,
            highlight: highlight,
          ),
        ),
      ),
    );
  }

  /// Les events du Bloc sont traités en différé : on laisse passer quelques
  /// cadres pour que chaque état émis soit rendu.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }
  }

  testWidgets('sans surface, le canevas est vide', (tester) async {
    createEngine();
    await pumpBoard(tester);

    expect(find.byKey(const Key('canvas-board')), findsOneWidget);
    expect(find.byType(A2uiSurface), findsNothing);
  });

  testWidgets(
    'une surface créée par messages A2UI 1.0 affiche sa valeur liée',
    (tester) async {
      createEngine();
      await pumpBoard(tester);

      bloc
        ..add(A2uiMessageReceived(createSurface('kpi')))
        ..add(A2uiMessageReceived(updateBoundComponents('kpi', '/label')))
        ..add(
          A2uiMessageReceived(
            updateDataModel('kpi', '/label', 'Sessions sans crash'),
          ),
        );
      await settle(tester);

      expect(find.byType(A2uiSurface), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(A2uiSurface),
          matching: find.text('Sessions sans crash'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('la cellule existe dès createSurface et peint le squelette', (
    tester,
  ) async {
    createEngine();
    await pumpBoard(tester);

    bloc.add(A2uiMessageReceived(createSurface('kpi')));
    await settle(tester);

    expect(find.byKey(const Key('surface-kpi')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('surface-kpi')),
        matching: find.byKey(const Key('skeleton-kpi')),
      ),
      findsOneWidget,
    );
    expect(find.byType(A2uiSurface), findsNothing);
  });

  testWidgets('Surface est montée dès updateComponents et le squelette part', (
    tester,
  ) async {
    createEngine();
    await pumpBoard(tester);
    bloc.add(A2uiMessageReceived(createSurface('kpi')));
    await settle(tester);

    bloc.add(A2uiMessageReceived(updateComponents('kpi', 'Bonjour')));
    await settle(tester);

    expect(
      find.descendant(
        of: find.byKey(const Key('surface-kpi')),
        matching: find.byType(A2uiSurface),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('skeleton-kpi')), findsNothing);
  });

  testWidgets('surface connue du Bloc mais absente du moteur du board : '
      'squelette, jamais une cellule vide muette (point 4)', (tester) async {
    createEngine();
    // Le board lit un autre moteur que celui du Bloc : la surface `kpi`, en
    // phase `components` dans le Bloc, n'y existe pas.
    final GenesisEngine other = GenesisEngine(catalogs: [basicCatalog()]);
    addTearDown(other.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: BlocProvider<CanvasBloc>.value(
          value: bloc,
          child: CanvasBoard(engine: other),
        ),
      ),
    );
    bloc
      ..add(A2uiMessageReceived(createSurface('kpi')))
      ..add(A2uiMessageReceived(updateComponents('kpi', 'Bonjour')));
    await settle(tester);

    expect(bloc.state.phaseOf('kpi'), SurfacePhase.components);
    expect(other.surfaceOf('kpi'), isNull);
    expect(
      find.descendant(
        of: find.byKey(const Key('surface-kpi')),
        matching: find.byKey(const Key('skeleton-kpi')),
      ),
      findsOneWidget,
    );
    expect(find.byType(A2uiSurface), findsNothing);
  });

  testWidgets('une surface supprimée disparaît du canevas', (tester) async {
    createEngine();
    await pumpBoard(tester);
    bloc
      ..add(A2uiMessageReceived(createSurface('kpi')))
      ..add(A2uiMessageReceived(updateComponents('kpi', 'Bonjour')));
    await settle(tester);
    expect(find.text('Bonjour'), findsOneWidget);

    bloc.add(A2uiMessageReceived(deleteSurface('kpi')));
    await settle(tester);

    expect(find.byType(A2uiSurface), findsNothing);
  });

  testWidgets(
    'quatre surfaces : grille 2 × 2 de cellules égales, dans l\'ordre '
    'd\'arrivée',
    (tester) async {
      tester.view.physicalSize = const Size(
        1920,
        520 + CanvasBoard.actionsBandHeight,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      createEngine();
      await pumpBoard(tester);

      for (final String id in <String>[
        'kpi',
        'trend',
        'reviews',
        'checklist',
      ]) {
        bloc.add(A2uiMessageReceived(createSurface(id)));
      }
      await settle(tester);

      Rect cell(String id) => tester.getRect(find.byKey(Key('surface-$id')));
      final Rect kpi = cell('kpi');
      final Rect trend = cell('trend');
      final Rect reviews = cell('reviews');
      final Rect checklist = cell('checklist');
      expect(kpi.size, trend.size);
      expect(kpi.size, reviews.size);
      expect(kpi.size, checklist.size);
      expect(kpi.width, 960);
      expect(kpi.height, 260);
      expect(trend.topLeft, kpi.topRight);
      expect(reviews.topLeft, kpi.bottomLeft);
      expect(checklist.topLeft, kpi.bottomRight);
    },
  );

  testWidgets('une surface occupe toute la largeur ; six surfaces : 3 × 2', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(
      1800,
      600 + CanvasBoard.actionsBandHeight,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    createEngine();
    await pumpBoard(tester);

    bloc.add(A2uiMessageReceived(createSurface('a')));
    await settle(tester);
    expect(tester.getSize(find.byKey(const Key('surface-a'))).width, 1800);

    for (final String id in <String>['b', 'c', 'd', 'e', 'f']) {
      bloc.add(A2uiMessageReceived(createSurface(id)));
    }
    await settle(tester);
    final Rect a = tester.getRect(find.byKey(const Key('surface-a')));
    expect(a.size, const Size(600, 300));
    expect(
      tester.getRect(find.byKey(const Key('surface-d'))).topLeft,
      a.bottomLeft,
    );
  });

  testWidgets(
    'emplacement déterministe : kpi, trend, reviews, checklist quel que soit '
    'l\'ordre d\'arrivée, les surfaces inconnues ensuite',
    (tester) async {
      tester.view.physicalSize = const Size(
        1800,
        600 + CanvasBoard.actionsBandHeight,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      createEngine();
      await pumpBoard(tester);

      for (final String id in <String>[
        'inconnue',
        'checklist',
        'reviews',
        'trend',
        'kpi',
      ]) {
        bloc.add(A2uiMessageReceived(createSurface(id)));
      }
      await settle(tester);

      Rect cell(String id) => tester.getRect(find.byKey(Key('surface-$id')));
      // Cinq surfaces : 3 × 2, ordre du contrat puis surfaces inconnues.
      final Rect kpi = cell('kpi');
      expect(kpi.size, const Size(600, 300));
      expect(kpi.topLeft, Offset.zero);
      expect(cell('trend').topLeft, kpi.topRight);
      expect(cell('reviews').topLeft, cell('trend').topRight);
      expect(cell('checklist').topLeft, kpi.bottomLeft);
      expect(cell('inconnue').topLeft, cell('checklist').topRight);
    },
  );

  testWidgets(
    'quatre surfaces arrivées à l\'envers : kpi en haut à gauche, checklist '
    'en bas à droite',
    (tester) async {
      tester.view.physicalSize = const Size(
        1920,
        520 + CanvasBoard.actionsBandHeight,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      createEngine();
      await pumpBoard(tester);

      for (final String id in <String>[
        'checklist',
        'reviews',
        'trend',
        'kpi',
      ]) {
        bloc.add(A2uiMessageReceived(createSurface(id)));
      }
      await settle(tester);

      Rect cell(String id) => tester.getRect(find.byKey(Key('surface-$id')));
      expect(cell('kpi').topLeft, Offset.zero);
      expect(cell('trend').topLeft, cell('kpi').topRight);
      expect(cell('reviews').topLeft, cell('kpi').bottomLeft);
      expect(cell('checklist').topLeft, cell('kpi').bottomRight);
    },
  );

  group('cinquième surface : crashes (A7, 012)', () {
    const List<String> act1 = <String>['kpi', 'trend', 'reviews', 'checklist'];

    Future<void> pumpAct1(WidgetTester tester) async {
      tester.view.physicalSize = const Size(
        1920,
        520 + CanvasBoard.actionsBandHeight,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      createEngine();
      await pumpBoard(tester);
      for (final String id in act1) {
        bloc
          ..add(A2uiMessageReceived(createSurface(id)))
          ..add(A2uiMessageReceived(updateComponents(id, 'Texte $id')));
      }
      await settle(tester);
    }

    Finder engineOf(String id) => find.descendant(
      of: find.byKey(Key('surface-$id')),
      matching: find.byType(A2uiSurface),
    );

    testWidgets('à l\'arrivée de crashes, les quatre Surface gardent leur '
        'State et la grille passe à 3 × 2', (tester) async {
      await pumpAct1(tester);
      final Map<String, State> states = <String, State>{
        for (final String id in act1) id: tester.state(engineOf(id)),
      };

      bloc
        ..add(A2uiMessageReceived(createSurface('crashes')))
        ..add(A2uiMessageReceived(updateComponents('crashes', 'Liste')));
      await settle(tester);

      for (final String id in act1) {
        expect(
          tester.state(engineOf(id)),
          same(states[id]),
          reason: 'le State de Surface $id a été recréé',
        );
      }
      Rect cell(String id) => tester.getRect(find.byKey(Key('surface-$id')));
      expect(cell('kpi').size, const Size(640, 260));
      expect(cell('trend').topLeft, cell('kpi').topRight);
      expect(cell('reviews').topLeft, cell('trend').topRight);
      expect(cell('checklist').topLeft, cell('kpi').bottomLeft);
      expect(cell('crashes').topLeft, cell('checklist').topRight);
      expect(tester.takeException(), isNull);
    });

    testWidgets('le bandeau actions reste sous la grille à 3 × 2, State '
        'conservés', (tester) async {
      await pumpAct1(tester);
      for (final String id in <String>['crashes', 'actions']) {
        bloc
          ..add(A2uiMessageReceived(createSurface(id)))
          ..add(A2uiMessageReceived(updateComponents(id, 'Texte $id')));
      }
      await settle(tester);

      final Rect bar = tester.getRect(find.byKey(const Key('surface-actions')));
      final Rect board = tester.getRect(find.byKey(const Key('canvas-board')));
      final Rect checklist = tester.getRect(
        find.byKey(const Key('surface-checklist')),
      );
      final Rect crashes = tester.getRect(
        find.byKey(const Key('surface-crashes')),
      );
      expect(bar.top, greaterThanOrEqualTo(crashes.bottom));
      expect(bar.top, greaterThanOrEqualTo(checklist.bottom));
      expect(bar.left, board.left);
      expect(bar.right, board.right);
      expect(bar.height, CanvasBoard.actionsBandHeight);
      expect(bar.bottom, board.bottom);
    });

    testWidgets('le retrait de crashes revient à 2 × 2 sans recréer les '
        'quatre autres', (tester) async {
      await pumpAct1(tester);
      bloc
        ..add(A2uiMessageReceived(createSurface('crashes')))
        ..add(A2uiMessageReceived(updateComponents('crashes', 'Liste')));
      await settle(tester);
      final Map<String, State> states = <String, State>{
        for (final String id in act1) id: tester.state(engineOf(id)),
      };

      bloc.add(A2uiMessageReceived(deleteSurface('crashes')));
      await settle(tester);

      expect(tester.getSize(find.byKey(const Key('surface-kpi'))).width, 960);
      for (final String id in act1) {
        expect(tester.state(engineOf(id)), same(states[id]));
      }
    });
  });

  group('bandeau de la Barre d\'actions (A1, pdr-0065 D7)', () {
    const List<String> act1 = <String>['kpi', 'trend', 'reviews', 'checklist'];

    Future<void> pumpAct1(WidgetTester tester) async {
      tester.view.physicalSize = const Size(
        1920,
        520 + CanvasBoard.actionsBandHeight,
      );
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      createEngine();
      await pumpBoard(tester);
      for (final String id in act1) {
        bloc
          ..add(A2uiMessageReceived(createSurface(id)))
          ..add(A2uiMessageReceived(updateComponents(id, 'Texte $id')));
      }
      await settle(tester);
    }

    Finder engineOf(String id) => find.descendant(
      of: find.byKey(Key('surface-$id')),
      matching: find.byType(A2uiSurface),
    );

    testWidgets('à l\'arrivée de actions, les quatre surfaces gardent leur '
        'position, leur taille et leur State', (tester) async {
      await pumpAct1(tester);
      final Map<String, Rect> rects = <String, Rect>{
        for (final String id in act1)
          id: tester.getRect(find.byKey(Key('surface-$id'))),
      };
      final Map<String, State> states = <String, State>{
        for (final String id in act1) id: tester.state(engineOf(id)),
      };

      bloc
        ..add(A2uiMessageReceived(createSurface('actions')))
        ..add(A2uiMessageReceived(updateComponents('actions', 'Barre')));
      await settle(tester);

      for (final String id in act1) {
        expect(
          tester.getRect(find.byKey(Key('surface-$id'))),
          rects[id],
          reason: 'la surface $id a bougé ou changé de taille',
        );
        expect(
          tester.state(engineOf(id)),
          same(states[id]),
          reason: 'le State de Surface $id a été recréé',
        );
      }
    });

    testWidgets('le bandeau est sous la grille, sur sa largeur, sans '
        'déborder', (tester) async {
      await pumpAct1(tester);
      bloc
        ..add(A2uiMessageReceived(createSurface('actions')))
        ..add(A2uiMessageReceived(updateComponents('actions', 'Barre')));
      await settle(tester);

      final Rect bar = tester.getRect(find.byKey(const Key('surface-actions')));
      final Rect board = tester.getRect(find.byKey(const Key('canvas-board')));
      final Rect kpi = tester.getRect(find.byKey(const Key('surface-kpi')));
      final Rect checklist = tester.getRect(
        find.byKey(const Key('surface-checklist')),
      );
      expect(bar.top, greaterThanOrEqualTo(checklist.bottom));
      expect(bar.left, kpi.left);
      expect(bar.right, checklist.right);
      expect(bar.height, CanvasBoard.actionsBandHeight);
      expect(bar.bottom, lessThanOrEqualTo(board.bottom));
      expect(CanvasBoard.actionsBandHeight, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });

    testWidgets('le bandeau n\'est pas une cinquième cellule de la grille', (
      tester,
    ) async {
      await pumpAct1(tester);
      bloc.add(A2uiMessageReceived(createSurface('actions')));
      await settle(tester);

      expect(
        tester.getSize(find.byKey(const Key('surface-kpi'))).width,
        960,
        reason: 'la grille reste à deux colonnes',
      );
      expect(find.byKey(const Key('surface-actions')), findsOneWidget);
    });
  });

  group('contour pointillé de la surface mise en évidence (D2)', () {
    Future<void> createTwo(WidgetTester tester, {String? highlighted}) async {
      createEngine();
      await pumpBoard(tester, highlightedSurfaceId: highlighted);
      bloc
        ..add(A2uiMessageReceived(createSurface('kpi')))
        ..add(A2uiMessageReceived(createSurface('trend')))
        ..add(A2uiMessageReceived(updateComponents('trend', 'Bonjour')));
      await settle(tester);
    }

    testWidgets('sans surface en évidence, aucun contour', (tester) async {
      await createTwo(tester);

      expect(find.byKey(const Key('highlight-kpi')), findsNothing);
      expect(find.byKey(const Key('highlight-trend')), findsNothing);
    });

    testWidgets('le contour est posé sur la seule surface visée, dans sa '
        'cellule', (tester) async {
      await createTwo(tester, highlighted: 'trend');

      final Finder outline = find.byKey(const Key('highlight-trend'));
      expect(outline, findsOneWidget);
      expect(find.byKey(const Key('highlight-kpi')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('surface-trend')),
          matching: outline,
        ),
        findsOneWidget,
      );
      // Le tracé est un peintre de tirets, dans la couleur du thème de scène.
      final CustomPaint paint = tester.widget<CustomPaint>(outline);
      expect(paint.painter, isNotNull);
      expect(paint.painter.runtimeType.toString(), contains('Dashed'));
      // Plusieurs tirets (chemins disjoints), traits de la couleur du thème de
      // scène.
      final Color color = const SceneTheme.dark().highlightOutline;
      expect(
        tester.renderObject(outline),
        paints
          ..path(color: color, style: PaintingStyle.stroke)
          ..path(color: color, style: PaintingStyle.stroke)
          ..path(color: color, style: PaintingStyle.stroke),
      );
      // Le contour suit le panneau, en retrait de 4 px dans la cellule (T18).
      expect(
        tester.getRect(outline),
        tester.getRect(find.byKey(const Key('surface-trend'))).deflate(4),
      );
    });

    testWidgets('le contour peut cercler un squelette', (tester) async {
      await createTwo(tester, highlighted: 'kpi');

      expect(
        find.descendant(
          of: find.byKey(const Key('surface-kpi')),
          matching: find.byKey(const Key('highlight-kpi')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('une surface absente (refusée) ne reçoit aucun contour', (
      tester,
    ) async {
      await createTwo(tester, highlighted: 'fantome');

      expect(find.byKey(const Key('highlight-fantome')), findsNothing);
      expect(find.byKey(const Key('highlight-kpi')), findsNothing);
      expect(find.byKey(const Key('highlight-trend')), findsNothing);
    });

    testWidgets('changer de surface en évidence ne remonte pas le moteur', (
      tester,
    ) async {
      await createTwo(tester, highlighted: 'kpi');
      final Element before = tester.element(find.byType(A2uiSurface));

      highlight.value = 'trend';
      await tester.pump();

      expect(find.byKey(const Key('highlight-kpi')), findsNothing);
      expect(find.byKey(const Key('highlight-trend')), findsOneWidget);
      expect(tester.element(find.byType(A2uiSurface)), same(before));
    });
  });
}
