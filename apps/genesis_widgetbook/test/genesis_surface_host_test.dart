import 'package:a2ui_core/a2ui_core.dart' show A2uiRendererError;
import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;
import 'package:feature_canvas/feature_canvas.dart' show GenesisEngine;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_widgetbook/genesis/genesis_components.dart'
    show genesisExamples;
import 'package:genesis_widgetbook/genesis/genesis_surface_host.dart';
import 'package:genesis_widgetbook/scene_app_builder.dart';
import 'package:shared_design_system/shared_design_system.dart'
    show SceneMotionScope;

/// Plafond d'attente d'un contenu (tours de 20 ms réelles + 50 ms simulées).
const _maxRounds = 100;

/// Monte (ou remonte, en conservant l'état de l'hôte) l'hôte comme le fait une
/// story : thème de scène, sans animation, dans une cellule de 624×302.
Future<void> _mount(
  WidgetTester tester,
  String example,
  GenesisSurfaceState state,
) => tester.pumpWidget(
  SceneMotionScope(
    disabled: true,
    child: Builder(
      builder: (context) => sceneAppBuilder(
        context,
        SizedBox(
          width: 624,
          height: 302,
          child: GenesisSurfaceHost(example: example, state: state),
        ),
      ),
    ),
  ),
);

/// Avance par petits tours jusqu'à ce que [expected] apparaisse. Les assets se
/// lisent en E/S réelles (`runAsync`), hors de l'horloge simulée. Échec
/// explicite si le plafond est atteint.
Future<void> _settle(WidgetTester tester, Finder expected) async {
  for (var i = 0; i < _maxRounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (expected.evaluate().isNotEmpty) return;
  }
  fail('contenu attendu absent après $_maxRounds tours : $expected');
}

Future<void> _pump(
  WidgetTester tester,
  String example,
  GenesisSurfaceState state,
  Finder expected,
) async {
  await _mount(tester, example, state);
  await _settle(tester, expected);
}

void main() {
  testWidgets('données : le texte du contrat apparaît (moteur A2UI)', (
    tester,
  ) async {
    await _pump(
      tester,
      'act1-kpi',
      GenesisSurfaceState.data,
      find.text('99,57 %'),
    );
    // L'étiquette de l'en-tête s'affiche en capitales (pdr-0088 F6).
    expect(find.text('SESSIONS SANS CRASH'), findsOneWidget);
    expect(find.text('99,57 %'), findsOneWidget);
    expect(find.byKey(const Key('nodata-kpi')), findsNothing);
    expect(find.byKey(const Key('neutral-kpi')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sans données : la cellule reconnaissable, sans texte', (
    tester,
  ) async {
    await _pump(
      tester,
      'act1-kpi',
      GenesisSurfaceState.noData,
      find.byKey(const Key('nodata-kpi')),
    );
    expect(find.byKey(const Key('nodata-kpi')), findsOneWidget);
    expect(find.text('99,57 %'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('neutre : données invalides, état neutre sans exception', (
    tester,
  ) async {
    await _pump(
      tester,
      'act1-kpi',
      GenesisSurfaceState.neutral,
      find.byKey(const Key('neutral-kpi')),
    );
    expect(find.byKey(const Key('neutral-kpi')), findsOneWidget);
    expect(find.text('Données indisponibles'), findsOneWidget);
    expect(find.text('99,57 %'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('changer d\'état recharge la surface : data puis noData', (
    tester,
  ) async {
    await _pump(
      tester,
      'act1-kpi',
      GenesisSurfaceState.data,
      find.text('99,57 %'),
    );
    await _mount(tester, 'act1-kpi', GenesisSurfaceState.noData);
    await _settle(tester, find.byKey(const Key('nodata-kpi')));
    expect(find.text('99,57 %'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  /// Moteur de l'hôte monté, et les erreurs qu'il signale par `onError`.
  /// L'abonnement précède la lecture de l'asset (E/S réelle) : aucune erreur
  /// d'application ni de rendu ne lui échappe.
  (GenesisEngine, List<A2uiRendererError>) watchEngine(WidgetTester tester) {
    final GenesisEngine engine = GenesisSurfaceHost.engineOf(
      tester.state<State<GenesisSurfaceHost>>(find.byType(GenesisSurfaceHost)),
    );
    final List<A2uiRendererError> errors = <A2uiRendererError>[];
    engine.onError(errors.add);
    return (engine, errors);
  }

  group('les 6 composants, rendus par le moteur, sans erreur sur onError', () {
    for (final String component in GenesisContract.components) {
      final String example = genesisExamples[component]!;
      final String surface = GenesisContract.surfaceOf(component)!;
      for (final GenesisSurfaceState state in GenesisSurfaceState.values) {
        testWidgets('$component ($example), ${state.name}', (tester) async {
          await _mount(tester, example, state);
          final (_, errors) = watchEngine(tester);
          await _settle(tester, switch (state) {
            GenesisSurfaceState.data => find.byType(A2uiSurface),
            GenesisSurfaceState.noData => find.byKey(Key('nodata-$surface')),
            GenesisSurfaceState.neutral => find.byKey(Key('neutral-$surface')),
          });
          await tester.pump();

          expect(find.byType(A2uiSurface), findsOneWidget);
          expect(find.byKey(const Key('host-error')), findsNothing);
          if (state == GenesisSurfaceState.data) {
            expect(find.byKey(Key('nodata-$surface')), findsNothing);
            expect(find.byKey(Key('neutral-$surface')), findsNothing);
          }
          expect(errors, isEmpty);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('le moteur de l\'hôte est libéré au démontage', (tester) async {
    await _mount(tester, 'act1-kpi', GenesisSurfaceState.data);
    final (engine, errors) = watchEngine(tester);
    await _settle(tester, find.text('99,57 %'));
    final surface = tester
        .widget<A2uiSurface>(find.byType(A2uiSurface))
        .surface;
    expect(engine.surfaceIds, <String>['kpi']);
    expect(surface.isDisposed, isFalse);

    await tester.pumpWidget(const SizedBox());

    // `GenesisEngine.dispose` libère le modèle : toutes ses surfaces sont
    // supprimées et libérées.
    expect(engine.surfaceIds, isEmpty);
    expect(surface.isDisposed, isTrue);
    expect(errors, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('une erreur de lecture d\'asset est rendue visible', (
    tester,
  ) async {
    await _pump(
      tester,
      'inexistant',
      GenesisSurfaceState.data,
      find.byKey(const Key('host-error')),
    );
    expect(find.textContaining('inexistant'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
