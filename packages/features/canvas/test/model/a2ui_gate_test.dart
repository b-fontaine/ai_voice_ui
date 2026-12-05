import 'dart:async';

import 'package:a2ui_core/a2ui_core.dart' as a2ui;
import 'package:entity_catalog/entity_catalog.dart';
import 'package:entity_session/entity_session.dart';
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';

const String _catalog = GenesisContract.defaultCatalogId;

Map<String, Object?> _create(String id, {String catalogId = _catalog}) =>
    <String, Object?>{
      'version': 'v0.9',
      'createSurface': <String, Object?>{
        'surfaceId': id,
        'catalogId': catalogId,
        'sendDataModel': false,
      },
    };

Map<String, Object?> _components(
  String id, {
  String component = 'KeyIndicator',
}) => <String, Object?>{
  'version': 'v0.9',
  'updateComponents': <String, Object?>{
    'surfaceId': id,
    'components': <Object?>[
      <String, Object?>{
        'id': 'root',
        'component': component,
        'data': <String, Object?>{'path': '/kpi'},
      },
    ],
  },
};

Map<String, Object?> _delete(String id) => <String, Object?>{
  'version': 'v0.9',
  'deleteSurface': <String, Object?>{'surfaceId': id},
};

A2uiEnvelopeReceived _event(Map<String, Object?> raw, {String? agent}) =>
    A2uiEnvelopeReceived(
      raw: raw,
      agent: agent,
      task: agent == null ? null : 'task_1',
    );

typedef Replayed = ({Map<String, Object?> raw});

Replayed _replayed(Map<String, Object?> raw) => (raw: raw);

Map<String, Object?> _data(String id, Object? value) => <String, Object?>{
  'version': 'v0.9',
  'updateDataModel': <String, Object?>{
    'surfaceId': id,
    'path': '/$id',
    'value': value,
  },
};

/// Messages A2UI du flux de commandes (sans les remises à vide).
Stream<a2ui.AgentToRendererMessage> _messagesOf(Stream<CanvasCommand> s) => s
    .where((CanvasCommand c) => c is A2uiMessageReceived)
    .map((CanvasCommand c) => (c as A2uiMessageReceived).message);

String _kind(a2ui.AgentToRendererMessage m) =>
    m.toJson().keys.firstWhere((k) => k != 'version');

void main() {
  late StreamController<SessionEvent> input;
  late List<String> rejected;
  late A2uiGate gate;
  late List<ValidatedEnvelope> validated;
  late List<a2ui.AgentToRendererMessage> accepted;

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUp(() {
    input = StreamController<SessionEvent>.broadcast();
    rejected = <String>[];
    gate = A2uiGate(catalogId: _catalog, onRejected: rejected.add);
    validated = <ValidatedEnvelope>[];
    accepted = <a2ui.AgentToRendererMessage>[];
    gate.validatedBranch().listen(validated.add);
    _messagesOf(gate.accepted).listen(accepted.add);
    gate.attach(input.stream);
  });
  tearDown(() async {
    await gate.dispose();
    await input.close();
  });

  test('les messages conformes passent aux deux flux, dans l\'ordre', () async {
    input
      ..add(_event(_create('kpi'), agent: 'Qualité'))
      ..add(_event(_components('kpi'), agent: 'Qualité'));
    await settle();

    expect(accepted.map(_kind), <String>['createSurface', 'updateComponents']);
    expect(
      validated.map((e) => e.verdict),
      everyElement(isA<ValidationAccepted>()),
    );
    expect(validated.first.agent, 'Qualité');
    expect(validated.first.task, 'task_1');
    expect(rejected, isEmpty);
  });

  test(
    'R4 : seuls /<surfaceId> et les sous-chemins déclarés sont écrits',
    () async {
      Map<String, Object?> write(String path, Object? value) =>
          <String, Object?>{
            'version': 'v0.9',
            'updateDataModel': <String, Object?>{
              'surfaceId': 'checklist',
              'path': path,
              'value': value,
            },
          };

      // Un refus supprime la surface (compensation) : on la recrée entre deux.
      input
        ..add(_event(_create('checklist')))
        ..add(_event(write('/checklist/decisionStatus', 'blocked')))
        ..add(_event(write('/checklist/decisionStatus', 3)))
        ..add(_event(_create('checklist')))
        ..add(_event(write('/checklist/recommendation/level', 'high')));
      await settle();

      expect(rejected, <String>[
        ValidationCodes.pathNotAllowed,
        ValidationCodes.pathNotAllowed,
      ]);
      expect(accepted.map(_kind), <String>[
        'createSurface',
        'updateDataModel',
        'deleteSurface',
        'createSurface',
        'deleteSurface',
      ]);
    },
  );

  test(
    'les événements qui ne sont pas des messages A2UI sont ignorés',
    () async {
      input.add(const OrbLevelChanged(0.5));
      await settle();

      expect(validated, isEmpty);
      expect(accepted, isEmpty);
    },
  );

  test(
    'un message refusé va au flux validé seul et consigne le code',
    () async {
      input.add(_event(_create('kpi', catalogId: 'https://autre.test/c')));
      await settle();

      expect(accepted, isEmpty);
      expect(validated.single.verdict, const ValidationRejected('bad_catalog'));
      expect(rejected, <String>['bad_catalog']);
    },
  );

  test('un refus n\'interrompt pas le flux', () async {
    input
      ..add(_event(_components('absente')))
      ..add(_event(_create('kpi')))
      ..add(_event(_components('kpi')));
    await settle();

    expect(validated.map((e) => e.verdict), <ValidationVerdict>[
      const ValidationRejected('unknown_surface'),
      const ValidationAccepted(),
      const ValidationAccepted(),
    ]);
    expect(accepted.map(_kind), <String>['createSurface', 'updateComponents']);
  });

  test(
    'un refus sur une surface existante envoie un deleteSurface local',
    () async {
      input
        ..add(_event(_create('kpi')))
        ..add(_event(_components('kpi', component: 'Inconnu')))
        ..add(_event(_components('kpi')));
      await settle();

      expect(accepted.map(_kind), <String>['createSurface', 'deleteSurface']);
      expect((accepted.last as a2ui.DeleteSurfaceMessage).surfaceId, 'kpi');
      expect(
        validated[1].verdict,
        const ValidationRejected('component_not_allowed'),
      );
      // Surface bloquée jusqu'à un nouveau createSurface.
      expect(validated[2].verdict, const ValidationRejected('unknown_surface'));
      expect(rejected, <String>['component_not_allowed', 'unknown_surface']);
    },
  );

  test(
    'un createSurface en double est refusé sans deleteSurface local',
    () async {
      input
        ..add(_event(_create('kpi')))
        ..add(_event(_create('kpi')))
        ..add(_event(_components('kpi')));
      await settle();

      expect(validated.map((e) => e.verdict), <ValidationVerdict>[
        const ValidationAccepted(),
        const ValidationRejected('surface_exists'),
        const ValidationAccepted(),
      ]);
      expect(validated[1].compensations, isEmpty);
      expect(accepted.map(_kind), <String>[
        'createSurface',
        'updateComponents',
      ]);
      expect(rejected, <String>['surface_exists']);
    },
  );

  test(
    'un deleteSurface d\'une surface absente est ignoré : flux validé seul',
    () async {
      input.add(_event(_delete('fantome')));
      await settle();

      expect(validated.single.verdict, const ValidationIgnored());
      expect(accepted, isEmpty);
      expect(rejected, isEmpty);
    },
  );

  test('reset remet le validateur à zéro', () async {
    input
      ..add(_event(_create('kpi')))
      ..add(_event(_create('kpi')));
    await settle();
    expect(validated.last.verdict, const ValidationRejected('surface_exists'));

    gate.reset();
    input.add(_event(_create('kpi')));
    await settle();

    expect(validated.last.verdict, const ValidationAccepted());
  });

  test(
    'reset pousse CanvasResetRequested dans le flux accepté, au point du reset',
    () async {
      final source = StreamController<SessionEvent>(sync: true);
      final g = A2uiGate(catalogId: _catalog);
      final commands = <CanvasCommand>[];
      g.accepted.listen(commands.add);
      g.attach(source.stream);

      source.add(_event(_create('kpi')));
      final bool inStream = g.reset();
      source.add(_event(_create('kpi')));
      await settle();

      expect(inStream, isTrue);
      expect(commands.map((c) => c.runtimeType), <Type>[
        A2uiMessageReceived,
        CanvasResetRequested,
        A2uiMessageReceived,
      ]);

      await source.close();
      await settle();
      expect(g.reset(), isFalse, reason: 'source terminée');
      await g.dispose();
      expect(g.reset(), isFalse, reason: 'gate libéré');
    },
  );

  test('le rejeu passe par le même gate (raw = ligne brute)', () async {
    final replay = StreamController<Replayed>();
    final second = A2uiGate(catalogId: _catalog, onRejected: rejected.add);
    addTearDown(second.dispose);
    final out = <a2ui.AgentToRendererMessage>[];
    final seen = <ValidatedEnvelope>[];
    second.validatedBranch().listen(seen.add);
    _messagesOf(second.accepted).listen(out.add);
    second.attach(A2uiGate.replayEvents(replay.stream));

    replay
      ..add(_replayed(_create('kpi')))
      ..add(_replayed(_components('kpi', component: 'Inconnu')));
    await settle();

    expect(seen.map((e) => e.verdict), <ValidationVerdict>[
      const ValidationAccepted(),
      const ValidationRejected('component_not_allowed'),
    ]);
    expect(seen.first.raw['createSurface'], isA<Map<String, Object?>>());
    expect(out.map(_kind), <String>['createSurface', 'deleteSurface']);
  });

  test('le rejeu valide la ligne BRUTE : une propriété hors contrat est '
      'refusée', () async {
    final replay = StreamController<Replayed>();
    final second = A2uiGate(catalogId: _catalog, onRejected: rejected.add);
    addTearDown(second.dispose);
    final seen = <ValidatedEnvelope>[];
    second.validatedBranch().listen(seen.add);
    second.attach(A2uiGate.replayEvents(replay.stream));
    final Map<String, Object?> raw = _components('kpi');
    final List<Object?> components =
        (raw['updateComponents']! as Map<String, Object?>)['components']!
            as List<Object?>;
    (components.single! as Map<String, Object?>)['color'] = '#ff0000';

    replay
      ..add(_replayed(_create('kpi')))
      ..add(_replayed(raw));
    await settle();

    expect(seen.last.verdict, const ValidationRejected('bad_property'));
    expect(rejected, contains('bad_property'));
  });

  group('décodage par le moteur avant le validateur (pdr-0096 D3, D4)', () {
    test('une version refusée se voit au panneau : bad_version', () async {
      input.add(
        _event(<String, Object?>{..._create('kpi'), 'version': 'v0.8'}),
      );
      await settle();

      expect(validated.map((e) => e.verdict), <ValidationVerdict>[
        const ValidationRejected('bad_version'),
      ]);
      expect(accepted, isEmpty);
      expect(rejected, <String>['bad_version']);
    });

    test('corps refusé par le décodeur sur une surface active : bad_operation '
        'et deleteSurface local', () async {
      // Conforme aux règles sans état du validateur (`theme` n'y est pas
      // contrôlé), mais un `theme` qui n'est pas un objet fait échouer le
      // décodeur : le refus suit la compensation commune (pdr-0056).
      final Map<String, Object?> undecodable = _create('kpi');
      (undecodable['createSurface']! as Map<String, Object?>)['theme'] = 'dark';
      input
        ..add(_event(_create('kpi')))
        ..add(_event(undecodable));
      await settle();

      expect(validated.last.verdict, const ValidationRejected('bad_operation'));
      expect(validated.last.compensations, <String>['kpi']);
      expect(accepted.map(_kind), <String>['createSurface', 'deleteSurface']);
      expect(rejected, <String>['bad_operation']);
    });

    group('champ inconnu (point 2, T12)', () {
      test('un createSurface avec un champ inconnu : bad_operation, rien '
          'n\'est transmis au moteur, aucune exception', () async {
        final List<Object> errors = <Object>[];
        gate.validatedBranch().listen((_) {}, onError: errors.add);
        final Map<String, Object?> withExtra = _create('kpi');
        (withExtra['createSurface']! as Map<String, Object?>)['extra'] = 1;

        input.add(_event(withExtra));
        await settle();

        expect(
          validated.single.verdict,
          const ValidationRejected('bad_operation'),
        );
        expect(validated.single.compensations, isEmpty);
        expect(accepted, isEmpty);
        expect(rejected, <String>['bad_operation']);
        expect(errors, isEmpty);
      });

      test(
        'sur une surface active, un updateComponents avec un champ inconnu : '
        'bad_operation et deleteSurface local',
        () async {
          final Map<String, Object?> withExtra = _components('kpi');
          (withExtra['updateComponents']! as Map<String, Object?>)['extra'] = 1;

          input
            ..add(_event(_create('kpi')))
            ..add(_event(withExtra));
          await settle();

          expect(
            validated.last.verdict,
            const ValidationRejected('bad_operation'),
          );
          expect(validated.last.compensations, <String>['kpi']);
          expect(accepted.map(_kind), <String>[
            'createSurface',
            'deleteSurface',
          ]);
          expect((accepted.last as a2ui.DeleteSurfaceMessage).surfaceId, 'kpi');
          expect(rejected, <String>['bad_operation']);
        },
      );
    });

    test('le brut gelé du journal est décodé et appliqué au moteur sans '
        'erreur ; modifier le data model du moteur ne change pas le journal, '
        'qui redonne la valeur d\'origine au rejeu (point 6)', () async {
      final A2uiJournal journal = A2uiJournal(maxEntries: 8);
      for (final Map<String, Object?> raw in <Map<String, Object?>>[
        _create('kpi'),
        _components('kpi'),
        _data('kpi', <String, Object?>{
          'label': 'Sessions sans crash',
          'tags': <Object?>['a', 'b'],
        }),
      ]) {
        journal.append(_event(raw), 0);
      }

      Future<GenesisEngine> replayInto() async {
        final GenesisEngine engine = GenesisEngine(
          catalogs: [genesisCatalogV09(catalogId: _catalog)],
        );
        addTearDown(engine.dispose);
        final int from = accepted.length;
        gate.reset();
        for (final JournalEntry entry in journal.entries) {
          input.add(entry.toEnvelope());
        }
        await settle();
        for (final a2ui.AgentToRendererMessage m in accepted.skip(from)) {
          expect(engine.apply(m), isEmpty);
        }
        return engine;
      }

      final GenesisEngine first = await replayInto();
      expect(rejected, isEmpty);
      expect(first.read('kpi', '/kpi/label'), 'Sessions sans crash');

      // Le moteur modifie son data model : le journal (gelé) n'en voit rien.
      first.surfaceOf('kpi')!.dataModel
        ..set('/kpi/label', 'muté')
        ..set('/kpi/tags/0', 'z');
      expect(first.read('kpi', '/kpi/label'), 'muté');
      final Map<String, Object?> body =
          journal.entries.last.raw['updateDataModel']! as Map<String, Object?>;
      expect(body['value'], <String, Object?>{
        'label': 'Sessions sans crash',
        'tags': <Object?>['a', 'b'],
      });

      // Le rejeu redécode depuis le brut : la valeur d'origine revient.
      final GenesisEngine second = await replayInto();
      expect(rejected, isEmpty);
      expect(second.read('kpi', '/kpi/label'), 'Sessions sans crash');
      expect(second.read('kpi', '/kpi/tags/0'), 'a');
    });
  });

  test(
    'la fin et l\'erreur de la source sont relayées au flux accepté',
    () async {
      final source = StreamController<SessionEvent>();
      final other = A2uiGate(catalogId: _catalog);
      final events = <String>[];
      other.accepted.listen(
        (_) {},
        onError: (Object e) => events.add('erreur $e'),
        onDone: () => events.add('fin'),
      );
      other.attach(source.stream);

      source.addError('boom');
      await source.close();
      await settle();

      expect(events, <String>['erreur boom', 'fin']);
      await other.dispose();
    },
  );

  test('dispose ferme les flux et se désabonne de la source', () async {
    final done = <String>[];
    final other = A2uiGate(catalogId: _catalog);
    other.validatedBranch().listen(null, onDone: () => done.add('validated'));
    other.accepted.listen(null, onDone: () => done.add('accepted'));
    other.attach(input.stream);

    await other.dispose();
    await other.dispose();

    expect(done, unorderedEquals(<String>['validated', 'accepted']));
    expect(input.hasListener, isTrue); // celui du gate de `setUp`.
    other.reset(); // sans effet ni exception après fermeture.
  });

  group('validatedBranch : branche à abonné unique, mise en mémoire', () {
    test(
      'reçoit les messages émis AVANT son écoute, avec leur verdict',
      () async {
        final other = A2uiGate(catalogId: _catalog);
        final branch = other.validatedBranch();
        final source = StreamController<SessionEvent>();
        other.attach(source.stream);
        source
          ..add(_event(_create('kpi')))
          ..add(_event(_components('kpi', component: 'Column')));
        await settle();

        // Le consommateur (un Bloc) ne s'abonne qu'après quelques tours.
        final seen = <ValidatedEnvelope>[];
        branch.listen(seen.add);
        await settle();

        expect(seen, hasLength(2));
        expect(seen.first.verdict, isA<ValidationAccepted>());
        expect(seen.last.verdict, isA<ValidationRejected>());
        await other.dispose();
        await source.close();
      },
    );

    test('deux branches reçoivent chacune tous les messages', () async {
      final a = <ValidatedEnvelope>[];
      final b = <ValidatedEnvelope>[];
      gate.validatedBranch().listen(a.add);
      gate.validatedBranch().listen(b.add);

      input.add(_event(_create('kpi')));
      await settle();

      expect(a, hasLength(1));
      expect(b, hasLength(1));
    });

    test('la fin du gate ferme la branche écoutée', () async {
      final other = A2uiGate(catalogId: _catalog);
      final done = <String>[];
      other.validatedBranch().listen(null, onDone: () => done.add('fin'));
      other.attach(input.stream);

      await other.dispose();
      await settle();

      expect(done, <String>['fin']);
    });

    test('une branche demandée après la fermeture est déjà terminée', () async {
      final other = A2uiGate(catalogId: _catalog);
      await other.dispose();
      final done = <String>[];

      other.validatedBranch().listen(null, onDone: () => done.add('fin'));
      await settle();

      expect(done, <String>['fin']);
    });

    test(
      'une branche annulée ne retient rien et n\'empêche pas la suite',
      () async {
        final branch = gate.validatedBranch().listen((_) {});
        await branch.cancel();

        input.add(_event(_create('kpi')));
        await settle();

        expect(validated, hasLength(1));
      },
    );
  });

  group('remise à vide dans le flux du CanvasBloc (R1)', () {
    late StreamController<SessionEvent> source;
    late A2uiGate other;
    late GenesisEngine engine;
    late CanvasBloc bloc;
    late List<String> engineErrors;

    setUp(() {
      // Source synchrone : le gate traite chaque brut dès son `add`, comme si
      // le message était arrivé avant la remise à vide.
      source = StreamController<SessionEvent>.broadcast(sync: true);
      other = A2uiGate(catalogId: _catalog);
      engine = GenesisEngine(
        catalogs: [genesisCatalogV09(catalogId: _catalog)],
      );
      bloc = CanvasBloc(engine);
      engineErrors = <String>[];
      final a2ui.Subscription errors = engine.onError(
        (a2ui.A2uiRendererError e) => engineErrors.add('${e.toJson()}'),
      );
      other.attach(source.stream);
      addTearDown(() async {
        errors.unsubscribe();
        await other.dispose();
        await source.close();
        await bloc.close();
        engine.dispose();
      });
    });

    /// Remise à vide de la scène, comme `_clearScene` de la page.
    void resetScene() {
      if (!other.reset()) bloc.add(const CanvasResetRequested());
    }

    test('createSurface, reset, createSurface dans le même tour : une seule surface, aucune erreur', () async {
      bloc.add(CanvasSourceSubscribed(other.accepted));
      await settle();

      source.add(_event(_create('kpi')));
      resetScene();
      source.add(_event(_create('kpi')));
      await settle();
      await settle();

      expect(engineErrors, isEmpty);
      expect(engine.surfaceIds, <String>['kpi']);
      expect(bloc.state.surfaceIds, <String>['kpi']);
    });

    test('messages en mémoire avant le reset : le Bloc abonné ensuite les applique dans l\'ordre', () async {
      source.add(_event(_create('kpi')));
      source.add(_event(_components('kpi')));
      resetScene();
      source.add(_event(_create('kpi')));
      bloc.add(CanvasSourceSubscribed(other.accepted));
      await settle();
      await settle();

      expect(engineErrors, isEmpty);
      expect(engine.surfaceIds, <String>['kpi']);
      expect(bloc.state.surfaceIds, <String>['kpi']);
      expect(bloc.state.phaseOf('kpi'), SurfacePhase.skeleton);
    });

    test('source terminée : reset rend false, le Bloc est vidé par CanvasResetRequested', () async {
      bloc.add(CanvasSourceSubscribed(other.accepted));
      await settle();
      source.add(_event(_create('kpi')));
      await source.close();
      await settle();
      expect(bloc.state.sourceStatus, CanvasSourceStatus.completed);

      resetScene();
      await settle();

      expect(engine.surfaceIds, isEmpty);
      expect(bloc.state.surfaceIds, isEmpty);
    });
  });
}
