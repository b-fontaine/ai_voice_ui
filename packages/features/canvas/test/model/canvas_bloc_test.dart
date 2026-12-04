import 'dart:async';

import 'package:a2ui_core/a2ui_core.dart' show AgentToRendererMessage;
import 'package:a2ui_flutter/v0_9/basic_catalog.dart' as v0_9;
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:testing_bloc_harness/testing_bloc_harness.dart';

import '../support/messages.dart';

void main() {
  late GenesisEngine engine;
  late CanvasBloc bloc;

  setUp(() {
    engine = GenesisEngine(catalog: v0_9.basicCatalog());
    bloc = CanvasBloc(engine);
  });
  tearDown(() => engine.dispose());

  test("l'état initial est un canevas vide", () async {
    expect(bloc.state.surfaceIds, isEmpty);
    await bloc.close();
  });

  test('A2uiMessageReceived applique createSurface, updateComponents puis updateDataModel', () async {
    final states = await statesAfter(bloc, (b) {
      b
        ..add(A2uiMessageReceived(createSurface('s')))
        ..add(A2uiMessageReceived(updateBoundComponents('s', '/kpi/label')))
        ..add(
          A2uiMessageReceived(
            updateDataModel('s', '/kpi/label', 'Sessions sans crash'),
          ),
        );
    });

    expect(states.map((s) => s.phaseOf('s')), <SurfacePhase>[
      SurfacePhase.skeleton,
      SurfacePhase.components,
      SurfacePhase.data,
    ]);
    expect(engine.surfaceIds, <String>['s']);
  });

  test("A2uiMessageReceived deleteSurface retire la surface du moteur et de l'état", () async {
    final states = await statesAfter(bloc, (b) {
      b
        ..add(A2uiMessageReceived(createSurface('s')))
        ..add(A2uiMessageReceived(deleteSurface('s')));
    });

    expect(states.map((s) => s.surfaceIds), <List<String>>[
      <String>['s'],
      <String>[],
    ]);
    expect(engine.surfaceIds, isEmpty);
  });

  test(
    'CanvasResetRequested vide le canevas et supprime les surfaces du moteur',
    () async {
      final states = await statesAfter(bloc, (b) {
        b
          ..add(A2uiMessageReceived(createSurface('a')))
          ..add(A2uiMessageReceived(createSurface('b')))
          ..add(const CanvasResetRequested());
      });

      expect(states.last.surfaceIds, isEmpty);
      expect(engine.surfaceIds, isEmpty);
    },
  );

  group('message refusé par le moteur : état du Bloc inchangé', () {
    test('updateComponents refusé : la surface reste en squelette', () async {
      final states = await statesAfter(bloc, (b) {
        b
          ..add(A2uiMessageReceived(createSurface('s')))
          ..add(A2uiMessageReceived(updateUnknownComponent('s')));
      });

      expect(states.last.phaseOf('s'), SurfacePhase.skeleton);
    });

    test('createSurface refusé : aucune surface ajoutée', () async {
      final states = await statesAfter(bloc, (b) {
        b.add(A2uiMessageReceived(createSurfaceOnUnknownCatalog('s')));
      });

      expect(states.map((s) => s.surfaceIds), everyElement(isEmpty));
      expect(bloc.state.surfaceIds, isEmpty);
    });

    test('createSurface en double : la phase atteinte est gardée', () async {
      final states = await statesAfter(bloc, (b) {
        b
          ..add(A2uiMessageReceived(createSurface('s')))
          ..add(A2uiMessageReceived(updateComponents('s', 'Texte')))
          ..add(A2uiMessageReceived(createSurface('s')));
      });

      expect(states.last.phaseOf('s'), SurfacePhase.components);
      expect(engine.surfaceIds, <String>['s']);
    });
  });

  group('CanvasSourceSubscribed', () {
    test('flux terminé : playing puis completed, messages appliqués', () async {
      final source = StreamController<AgentToRendererMessage>();
      final states = await statesAfter(bloc, (b) async {
        b.add(CanvasSourceSubscribed(source.stream));
        await Future<void>.delayed(Duration.zero);
        source.add(createSurface('s'));
        await source.close();
        await Future<void>.delayed(Duration.zero);
      });

      expect(states.map((s) => s.sourceStatus), <CanvasSourceStatus>[
        CanvasSourceStatus.playing,
        CanvasSourceStatus.playing,
        CanvasSourceStatus.completed,
      ]);
      expect(states.last.surfaceIds, <String>['s']);
    });

    test('erreur du flux : failed avec le message', () async {
      final source = StreamController<AgentToRendererMessage>();
      final states = await statesAfter(bloc, (b) async {
        b.add(CanvasSourceSubscribed(source.stream));
        await Future<void>.delayed(Duration.zero);
        source.addError(StateError('boum'));
        await source.close();
        await Future<void>.delayed(Duration.zero);
      });

      expect(states.last.sourceStatus, CanvasSourceStatus.failed);
      expect(states.last.sourceError, contains('boum'));
      expect(
        states.map((s) => s.sourceStatus),
        isNot(contains(CanvasSourceStatus.completed)),
      );
    });

    test("close() pendant le flux annule l'abonnement", () async {
      var cancelled = false;
      final source = StreamController<AgentToRendererMessage>(
        onCancel: () => cancelled = true,
      );
      bloc.add(CanvasSourceSubscribed(source.stream));
      await Future<void>.delayed(Duration.zero);

      await bloc.close();

      expect(cancelled, isTrue);
      expect(bloc.state.sourceStatus, CanvasSourceStatus.playing);
    });
  });

  test('decisionStatus suit /checklist/decisionStatus du data model', () async {
    bloc
      ..add(A2uiMessageReceived(createSurface('checklist')))
      ..add(
        A2uiMessageReceived(
          updateDataModel('checklist', '/checklist', <String, dynamic>{
            'decisionStatus': 'En attente',
          }),
        ),
      );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.decisionStatus, 'En attente');

    bloc.add(
      A2uiMessageReceived(
        updateDataModel('checklist', '/checklist/decisionStatus', 'Bloquée'),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.decisionStatus, 'Bloquée');

    bloc.add(const CanvasResetRequested());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.decisionStatus, isNull);
    await bloc.close();
  });
}
