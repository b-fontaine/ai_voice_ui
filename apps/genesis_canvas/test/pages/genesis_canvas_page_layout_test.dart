import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:genesis_canvas/widgets/agents_rail/agents_rail.dart';
import 'package:genesis_canvas/widgets/top_bar/top_bar.dart';
import 'package:shared_design_system/shared_design_system.dart';
import 'package:testing_backend_fakes/testing_backend_fakes.dart';
import 'package:testing_real_fonts/testing_real_fonts.dart';

import '../support/act_indicator_finder.dart';
import '../support/page_rig.dart';
import '../support/paragraphs.dart';

/// Test de page à 1920 × 1080, DPR 1 (A7d du plan 007) : les quatre fixtures du
/// contrat jouées par le faux canal, panneau replié puis déplié. Aucune erreur
/// de rendu (dont les débordements), tout texte de l'écran à 11 px au moins,
/// zones aux hauteurs du budget.
///
/// Les tests de widgets de `flutter_test` rendent le texte avec la police
/// Ahem (chaque glyphe fait un carré de la taille de la police) : c'est un
/// cas bien plus large que Roboto, donc un contrôle de débordement sévère.
void main() {
  Future<PageRig> playAct1(WidgetTester tester) async {
    final rig = PageRig(tester);
    await rig.mount(tester, themed: true);
    await rig.start(tester);
    for (final envelope in await act1Envelopes(tester)) {
      rig.receiveEnvelope(envelope);
      await tester.pump();
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 50));
    return rig;
  }

  Rect rectOf(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(Key(key)));

  void expectCleanScreen(WidgetTester tester, PageRig rig) {
    expect(tester.takeException(), isNull);
    expect(rig.errors.toString(), isEmpty);
    expect(
      paragraphsBelowMinimum(tester),
      isEmpty,
      reason: 'tout texte de l\'écran doit faire au moins 11 px',
    );
  }

  testWidgets('acte 1 complet, panneau replié : zones au budget, aucun '
      'débordement, texte >= 11 px', (tester) async {
    final rig = await playAct1(tester);

    expectCleanScreen(tester, rig);
    // Les quatre surfaces de l'acte 1 sont rendues, aux emplacements
    // déterministes (2 × 2).
    final cells = [
      for (final id in const ['kpi', 'trend', 'reviews', 'checklist'])
        rectOf(tester, 'surface-$id'),
    ];
    expect(cells[1].left, greaterThan(cells[0].left));
    expect(cells[2].top, greaterThan(cells[0].top));
    expect(cells[3].topLeft, Offset(cells[1].left, cells[2].top));
    for (final cell in cells) {
      expect(cell.width, greaterThanOrEqualTo(900));
      expect(cell.height, greaterThanOrEqualTo(302));
    }
    // Budget des zones (A1 de 013, pdr-0075 D1) : barre 128, rail 96, canevas
    // 676 (grille 2 × 302 et bandeau de 72), rangée 140.
    expect(tester.getSize(find.byType(TopBar)).height, 128);
    expect(rectOf(tester, 'agents-rail').height, 96);
    expect(rectOf(tester, 'canvas-board').height, 676);
    for (final cell in cells) {
      expect(cell.height, 302);
    }
    expect(rectOf(tester, 'catalog-shelf').height, lessThanOrEqualTo(140));
    expect(rectOf(tester, 'protocol-panel').height, 140);
    expect(rectOf(tester, 'replay-bar').height, lessThanOrEqualTo(140));
    // A6 de 010 : zone Rejeu de 480 px, étagère de 900 px (1920 - marges,
    // intervalles, zone Rejeu et panneau replié).
    expect(rectOf(tester, 'replay-bar').width, 480);
    expect(rectOf(tester, 'catalog-shelf').width, 900);
    expect(rectOf(tester, 'catalog-shelf').height, lessThanOrEqualTo(140));
    // Le tout tient dans l'écran.
    for (final key in const [
      'agents-rail',
      'canvas-board',
      'catalog-shelf',
      'protocol-panel',
      'replay-bar',
      'act-indicator',
      'reset-button',
    ]) {
      final r = rectOf(tester, key);
      expect(r.left, greaterThanOrEqualTo(0), reason: key);
      expect(r.top, greaterThanOrEqualTo(0), reason: key);
      expect(r.right, lessThanOrEqualTo(1920), reason: key);
      expect(r.bottom, lessThanOrEqualTo(1080), reason: key);
    }
    // Rail, étagère, indicateur d'acte et panneau sont tous présents.
    expect(find.byKey(const Key('agent-Qualité')), findsOneWidget);
    expect(find.text('4 / 6 utilisés'), findsOneWidget);
    expect(findActIndicatorLabel('Acte 1/3'), findsOneWidget);
    expect(find.byKey(const Key('protocol-entry-0')), findsNothing);
    // Le thème de scène est installé au niveau du ThemeData.
    expect(
      Theme.of(rig.context).extension<SceneTheme>(),
      const SceneTheme.dark(),
    );
  });

  testWidgets('acte 2 après l\'acte 1 : lignes de comparaison, deux entrées de '
      'légende, aucun débordement, texte >= 11 px', (tester) async {
    final rig = await playAct1(tester);
    final surfaces = (await tester.runAsync(
      () => ContractFixtures.followUpSurfaces(
        GenesisFollowUp.act2,
        catalogId: rigCatalog,
      ),
    ))!;
    for (final surface in surfaces) {
      for (final message in surface.messages) {
        rig.receiveEnvelope(<String, Object?>{
          'v': 1,
          'type': 'a2ui',
          'session': 's1',
          't_ms': 10,
          'data': message,
          'agent': surface.agent,
          'task': surface.task,
        });
        await tester.pump();
        await tester.pump();
      }
    }
    // Fin de l'acte 2 : la Barre d'actions arrive sous la grille (A1).
    final before = {
      for (final id in const ['kpi', 'trend', 'reviews', 'checklist'])
        id: rectOf(tester, 'surface-$id'),
    };
    final actions = (await tester.runAsync(
      () => ContractFixtures.actionsMessages(catalogId: rigCatalog),
    ))!;
    for (final message in actions) {
      rig.receiveEnvelope(<String, Object?>{
        'v': 1,
        'type': 'a2ui',
        'session': 's1',
        't_ms': 10,
        'data': message,
        'agent': ContractFixtures.actionAgent,
        'task': ContractFixtures.act2ActionsTask,
      });
      await tester.pump();
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 50));

    expectCleanScreen(tester, rig);
    // Cinq surfaces : les quatre cellules n'ont pas bougé, le bandeau est sous
    // la grille et dans l'écran.
    for (final entry in before.entries) {
      expect(rectOf(tester, 'surface-${entry.key}'), entry.value);
    }
    final band = rectOf(tester, 'surface-actions');
    expect(band.top, greaterThanOrEqualTo(before['checklist']!.bottom));
    expect(band.height, 72);
    expect(
      band.bottom,
      lessThanOrEqualTo(rectOf(tester, 'canvas-board').bottom),
    );
    expect(find.text('5 / 6 utilisés'), findsOneWidget);
    // pdr-0088 F3 : la comparaison du KPI est la ligne « vs 3.3 » des deltas.
    expect(find.byKey(const Key('kpi-delta-comparison-label')), findsOneWidget);
    expect(find.byKey(const Key('comparison-reviews')), findsOneWidget);
    expect(find.byKey(const Key('trend-series-Android 3.4')), findsOneWidget);
    expect(find.byKey(const Key('trend-series-Android 3.3')), findsOneWidget);
    for (final key in const [
      'kpi-delta-comparison-value',
      'comparison-reviews',
    ]) {
      final r = rectOf(tester, key);
      expect(r.right, lessThanOrEqualTo(1920), reason: key);
      expect(r.bottom, lessThanOrEqualTo(1080), reason: key);
    }
  });

  testWidgets('panneau déplié : recouvre le canevas à droite sans le '
      'redimensionner, aucun débordement', (tester) async {
    final rig = await playAct1(tester);
    final board = rectOf(tester, 'canvas-board');
    final cells = {
      for (final id in const ['kpi', 'trend', 'reviews', 'checklist'])
        id: rectOf(tester, 'surface-$id'),
    };

    await tester.tap(find.byKey(const Key('protocol-toggle')));
    await tester.pump();
    await tester.pump();

    expectCleanScreen(tester, rig);
    expect(find.byKey(const Key('protocol-entry-11')), findsOneWidget);
    expect(find.byKey(const Key('protocol-current')), findsOneWidget);
    final panel = rectOf(tester, 'protocol-panel');
    expect(panel.height, greaterThan(140));
    expect(panel.overlaps(board), isTrue, reason: 'recouvre le canevas');
    expect(panel.right, lessThanOrEqualTo(1920));
    expect(panel.top, greaterThanOrEqualTo(0));
    // Le panneau déplié se pose au-dessus de la rangée du bas (pdr-0086), dans
    // la hauteur du canevas, sans toucher le rail.
    final bottomRow = rectOf(tester, 'bottom-row');
    final rail = tester.getRect(find.byType(AgentsRail));
    expect(panel.bottom, lessThanOrEqualTo(bottomRow.top));
    expect(panel.top, greaterThanOrEqualTo(board.top));
    expect(panel.bottom, lessThanOrEqualTo(board.bottom));
    expect(panel.overlaps(rail), isFalse, reason: 'ne recouvre pas le rail');
    // Le canevas et ses cellules n'ont pas bougé.
    expect(rectOf(tester, 'canvas-board'), board);
    for (final entry in cells.entries) {
      expect(rectOf(tester, 'surface-${entry.key}'), entry.value);
    }
    // La surface du message en cours est cerclée.
    expect(find.byKey(const Key('highlight-checklist')), findsOneWidget);

    // Replié de nouveau : le panneau reprend sa place de 140 px.
    await tester.tap(find.byKey(const Key('protocol-toggle')));
    await tester.pump();
    await tester.pump();
    expectCleanScreen(tester, rig);
    final folded = rectOf(tester, 'protocol-panel');
    expect(folded.size, const Size(460, 140));
    expect(folded.bottomRight, rectOf(tester, 'bottom-row').bottomRight);
    expect(folded.top, bottomRow.top);
  });

  testWidgets('GENESIS_PROTOCOL_EXPANDED : la page démarre avec le panneau '
      'déplié, un seul basculement', (tester) async {
    final rig = PageRig(
      tester,
      config: const GenesisConfig(protocolExpandedAtStart: true),
    );
    await rig.mount(tester, themed: true);
    await rig.start(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('Replier'), findsOneWidget);
    expect(rectOf(tester, 'protocol-panel').size, const Size(780, 620));
    // Les reconstructions suivantes ne rebasculent pas le panneau.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Replier'), findsOneWidget);
    expect(rectOf(tester, 'protocol-panel').size, const Size(780, 620));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sans GENESIS_PROTOCOL_EXPANDED : le panneau reste replié', (
    tester,
  ) async {
    final rig = PageRig(tester);
    await rig.mount(tester, themed: true);
    await rig.start(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('Déplier'), findsOneWidget);
    final panel = rectOf(tester, 'protocol-panel');
    final bottomRow = rectOf(tester, 'bottom-row');
    expect(panel.size, const Size(460, 140));
    expect(panel.bottomRight, bottomRow.bottomRight);
    expect(panel.top, bottomRow.top);
  });

  testWidgets('bouton du panneau : le focus et la sémantique suivent le '
      'déplacement du panneau', (tester) async {
    final rig = PageRig(tester);
    await rig.mount(tester, themed: true);
    await rig.start(tester);
    final semantics = tester.ensureSemantics();
    final toggle = find.byKey(const Key('protocol-toggle'));
    final FocusNode button = Focus.of(tester.element(find.text('Déplier')));
    button.requestFocus();
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, same(button));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(rectOf(tester, 'protocol-panel').height, greaterThan(140));
    expect(find.text('Replier'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus, same(button));
    expect(tester.getSemantics(toggle).label, contains('Replier'));
    final Rect window = Offset.zero & const Size(1920, 1080);
    final Rect buttonRect = tester.getRect(toggle);
    expect(
      window.expandToInclude(buttonRect),
      window,
      reason: 'le bouton « Replier » reste dans la fenêtre',
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();
    expect(rectOf(tester, 'protocol-panel').height, 140);
    expect(find.text('Déplier'), findsOneWidget);
    expect(FocusManager.instance.primaryFocus, same(button));
    semantics.dispose();
  });

  testWidgets('écran vide au départ : zones présentes, aucun débordement', (
    tester,
  ) async {
    final rig = PageRig(tester);
    await rig.mount(tester, themed: true);
    await rig.start(tester);

    expectCleanScreen(tester, rig);
    expect(find.text('0 / 6 utilisés'), findsOneWidget);
    expect(findTextIgnoringCase('REJEU'), findsOneWidget);
    expect(findActIndicatorLabel('Acte 1/3'), findsOneWidget);
  });

  testWidgets('après la remise à vide : écran initial, aucun débordement', (
    tester,
  ) async {
    final rig = await playAct1(tester);

    await tester.tap(find.byKey(const Key('reset-button')));
    await tester.pump();
    await tester.pump();

    expectCleanScreen(tester, rig);
    expect(find.byKey(const Key('surface-kpi')), findsNothing);
    expect(find.text('0 / 6 utilisés'), findsOneWidget);
    expect(find.byKey(const Key('agent-Qualité')), findsNothing);
    expect(rig.resetClient.calls, 1);
  });
}
