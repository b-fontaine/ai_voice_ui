import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:a2ui_core/a2ui_core.dart' as a2ui;
import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:entity_catalog/entity_catalog.dart';
import 'package:entity_session/entity_session.dart';
import 'package:feature_canvas/feature_canvas.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_design_system/shared_design_system.dart';

/// Sonde du moteur A2UI (feature 010, T05, reprise en 022) : la remise à vide
/// du canevas (`CanvasResetRequested` = `GenesisEngine.clear`), du validateur
/// (`A2uiGate.reset`) puis la réinjection des mêmes messages bruts redonnent le
/// même rendu, sans refus ni erreur du moteur : en particulier, aucun
/// `INTEGRITY_ERROR` sur le second `createSurface` d'un même id. C'est le
/// mécanisme du rejeu.

List<Map<String, Object?>> _act1() {
  var dir = Directory.current.absolute;
  while (!File(
    '${dir.path}/apps/genesis_canvas/assets/replays/act1-replay.jsonl',
  ).existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('act1-replay.jsonl introuvable');
    }
    dir = parent;
  }
  return File(
        '${dir.path}/apps/genesis_canvas/assets/replays/act1-replay.jsonl',
      )
      .readAsLinesSync()
      .where((String l) => l.trim().isNotEmpty)
      .map(
        (String l) =>
            (jsonDecode(l) as Map<String, dynamic>)['message']
                as Map<String, Object?>,
      )
      .toList();
}

void main() {
  late GenesisEngine engine;
  late CanvasBloc bloc;
  late A2uiGate gate;
  late StreamController<SessionEvent> input;
  late List<String> rejected;
  late List<String> engineErrors;
  late List<CanvasState> states;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump();
    }
  }

  /// Tous les textes affichés (Text et RichText), dans l'ordre de l'arbre.
  List<String> shownTexts(WidgetTester tester) => <String>[
    for (final Element e in find.byType(RichText).evaluate())
      (e.widget as RichText).text.toPlainText(),
  ];

  Future<void> inject(
    WidgetTester tester,
    List<Map<String, Object?>> raws,
  ) async {
    for (final Map<String, Object?> raw in raws) {
      input.add(A2uiEnvelopeReceived(raw: raw));
      await settle(tester);
    }
    // Le compteur du KPI descend de 100 vers sa valeur pendant
    // `SceneMotion.count` (pdr-0088 F3 et F13) : on compare les rendus finis.
    await tester.pump(SceneMotion.count + const Duration(milliseconds: 50));
  }

  testWidgets(
    'remise à vide puis réinjection de l\'acte 1, deux fois : même rendu, aucun refus',
    (tester) async {
      final List<Map<String, Object?>> messages = _act1();
      final List<String> expectedIds = <String>[
        'kpi',
        'trend',
        'reviews',
        'checklist',
      ];
      engine = GenesisEngine(catalogs: [genesisCatalog(), genesisCatalogV09()]);
      bloc = CanvasBloc(engine);
      input = StreamController<SessionEvent>.broadcast();
      rejected = <String>[];
      engineErrors = <String>[];
      states = <CanvasState>[];
      // Scénario embarqué : la forme du fil suit le journal (spec 024, C3).
      gate = A2uiGate(
        policy: const A2uiWirePolicy.recorded(<GenesisWire>[
          GenesisWire.v10,
          GenesisWire.legacyV09,
        ]),
        onRejected: rejected.add,
      );
      final a2ui.Subscription errors = engine.onError(
        (a2ui.A2uiRendererError e) => engineErrors.add(jsonEncode(e.toJson())),
      );
      final StreamSubscription<CanvasState> stateSub = bloc.stream.listen(
        states.add,
      );
      final StreamSubscription<CanvasCommand> acceptedSub = gate.accepted
          .listen(bloc.add);
      gate.attach(input.stream);
      addTearDown(() async {
        errors.unsubscribe();
        await stateSub.cancel();
        await acceptedSub.cancel();
        await gate.dispose();
        await input.close();
        await bloc.close();
        engine.dispose();
      });

      await tester.binding.setSurfaceSize(const Size(1800, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            brightness: Brightness.dark,
            extensions: const <ThemeExtension<dynamic>>[SceneTheme.dark()],
          ),
          home: Scaffold(
            body: BlocProvider<CanvasBloc>.value(
              value: bloc,
              child: CanvasBoard(engine: engine),
            ),
          ),
        ),
      );

      // Premier passage : référence.
      await inject(tester, messages);
      expect(bloc.state.surfaceIds, expectedIds);
      for (final String id in expectedIds) {
        expect(bloc.state.phaseOf(id), SurfacePhase.data, reason: id);
      }
      expect(find.byType(A2uiSurface), findsNWidgets(expectedIds.length));
      final List<String> reference = shownTexts(tester);
      // L'étiquette du KPI s'affiche en capitales (pdr-0088 F6).
      expect(reference, contains('SESSIONS SANS CRASH'));
      expect(reference, contains('99,57 %'));
      expect(rejected, isEmpty);
      expect(engineErrors, isEmpty);

      for (var round = 1; round <= 2; round++) {
        // Remise à vide : validateur, puis surfaces du moteur dans le flux.
        if (!gate.reset()) bloc.add(const CanvasResetRequested());
        await settle(tester);
        expect(bloc.state.surfaceIds, isEmpty, reason: 'tour $round');
        expect(engine.surfaceIds, isEmpty, reason: 'tour $round');
        expect(find.byType(A2uiSurface), findsNothing, reason: 'tour $round');

        states.clear();
        await inject(tester, messages);

        expect(bloc.state.surfaceIds, expectedIds, reason: 'tour $round');
        expect(engine.surfaceIds, unorderedEquals(expectedIds));
        for (final String id in expectedIds) {
          expect(
            bloc.state.phaseOf(id),
            SurfacePhase.data,
            reason: '$id, tour $round',
          );
        }
        // Mêmes phases traversées : skeleton, components, data par surface.
        for (final String id in expectedIds) {
          expect(
            states.map((s) => s.phaseOf(id)).whereType<SurfacePhase>().toSet(),
            <SurfacePhase>{
              SurfacePhase.skeleton,
              SurfacePhase.components,
              SurfacePhase.data,
            },
            reason: '$id, tour $round',
          );
        }
        expect(find.byType(A2uiSurface), findsNWidgets(expectedIds.length));
        expect(shownTexts(tester), reference, reason: 'tour $round');
        expect(rejected, isEmpty, reason: 'tour $round');
        expect(engineErrors, isEmpty, reason: 'tour $round');
      }
    },
  );
}
