import 'dart:convert';
import 'dart:io';

import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:feature_replay/feature_replay.dart'
    show ReplayActive, ReplayBloc, ReplaySeeked;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show ReadContext;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_core/shared_core.dart' show AppClock;

import '../support/page_rig.dart';

/// Horloge pilotée par le test (frontière système) : les instants du journal
/// de la page suivent les `t_ms` du scénario rejoué.
class _ManualClock implements AppClock {
  int now = 1000000;

  @override
  int nowUnixMs() => now;
}

/// Une ligne du scénario de l'acte 2 : son instant relatif et son message.
typedef _Line = ({int tMs, Map<String, Object?> message});

/// Remise à vide du moteur et ordre des messages qui la suivent (022, T13,
/// revue P5) : `a2ui_core` refuse un second `createSurface` de même id
/// (`INTEGRITY_ERROR`). Une remise à vide du moteur traitée APRÈS le
/// `createSurface` suivant laisserait le canevas vide. Pour chaque
/// enchaînement : aucune erreur du moteur, et la surface rendue.
void main() {
  const String engineError = 'Erreur du moteur A2UI';
  const List<String> act2Surfaces = <String>[
    'kpi',
    'trend',
    'reviews',
    'checklist',
    'actions',
  ];

  Future<List<_Line>> act2Lines(WidgetTester tester) async {
    final List<String> lines = (await tester.runAsync(
      () => File('assets/replays/act2-replay.jsonl').readAsLines(),
    ))!;
    return <_Line>[
      for (final String line in lines)
        if (line.trim().isNotEmpty)
          () {
            final Map<String, Object?> json =
                jsonDecode(line) as Map<String, Object?>;
            return (
              tMs: json['t_ms']! as int,
              message: json['message']! as Map<String, Object?>,
            );
          }(),
    ];
  }

  Map<String, Object?> envelopeOf(Map<String, Object?> message) =>
      <String, Object?>{
        'v': 1,
        'type': 'a2ui',
        'session': 's1',
        't_ms': 10,
        'data': message,
      };

  /// La page en direct, avec une horloge pilotée.
  Future<({PageRig rig, _ManualClock clock})> mountLive(
    WidgetTester tester,
  ) async {
    final PageRig rig = PageRig(tester);
    final _ManualClock clock = _ManualClock();
    rig.getIt
      ..unregister<AppClock>()
      ..registerSingleton<AppClock>(clock);
    await rig.mount(tester, themed: true);
    await rig.start(tester);
    return (rig: rig, clock: clock);
  }

  /// Pousse [lines] en direct, l'horloge réglée sur leur `t_ms`.
  Future<void> feed(
    WidgetTester tester,
    PageRig rig,
    _ManualClock clock,
    Iterable<_Line> lines,
  ) async {
    final int base = clock.now;
    for (final _Line line in lines) {
      clock.now = base + line.tMs;
      rig.receiveEnvelope(envelopeOf(line.message));
      await tester.pump();
      await tester.pump();
    }
    await tester.pump(const Duration(milliseconds: 50));
  }

  /// L'`A2uiSurface` montée sous la cellule de [surfaceId].
  Finder surfaceWidget(String surfaceId) => find.descendant(
    of: find.byKey(ValueKey<String>('surface-$surfaceId')),
    matching: find.byType(A2uiSurface),
  );

  void expectRendered(PageRig rig, Iterable<String> surfaceIds) {
    expect(rig.errors.toString(), isNot(contains(engineError)));
    for (final String id in surfaceIds) {
      expect(surfaceWidget(id), findsOneWidget, reason: 'surface $id rendue');
    }
  }

  /// La page en rejeu de l'acte 2 complet, enregistré en direct.
  Future<PageRig> mountInReplay(WidgetTester tester) async {
    final m = await mountLive(tester);
    await feed(tester, m.rig, m.clock, await act2Lines(tester));
    expectRendered(m.rig, act2Surfaces);
    await tester.tap(find.byKey(const Key('replay-play')));
    await tester.pump();
    await tester.pump();
    expect(m.rig.context.read<ReplayBloc>().state, isA<ReplayActive>());
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();
    return m.rig;
  }

  testWidgets('seek arrière pendant le rejeu : aucune erreur du moteur, '
      'les surfaces sont rendues', (tester) async {
    final PageRig rig = await mountInReplay(tester);
    expectRendered(rig, act2Surfaces);

    // 1 700 ms : kpi, trend, reviews et checklist complets ; pas `actions`.
    rig.context.read<ReplayBloc>().add(
      const ReplaySeeked(Duration(milliseconds: 1700)),
    );
    // Le lecteur réinjecte après la barrière d'un tour de boucle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expectRendered(rig, const <String>['kpi', 'trend', 'reviews', 'checklist']);
    expect(surfaceWidget('actions'), findsNothing);
  });

  testWidgets('« Recommencer » : aucune erreur du moteur, les surfaces sont '
      'rendues', (tester) async {
    final PageRig rig = await mountInReplay(tester);

    await tester.tap(find.byKey(const Key('replay-restart')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();

    expectRendered(rig, act2Surfaces);
  });

  testWidgets('« Remettre à vide » suivi aussitôt d\'un createSurface vivant '
      'de même id : aucune erreur du moteur, la surface est rendue', (
    tester,
  ) async {
    final m = await mountLive(tester);
    final List<_Line> kpi = (await act2Lines(tester))
        .where((l) => l.tMs <= 100)
        .toList();
    await feed(tester, m.rig, m.clock, kpi);
    expectRendered(m.rig, const <String>['kpi']);

    // Même tour de boucle : aucun `pump` entre la remise à vide et le
    // `createSurface` suivant.
    await tester.tap(find.byKey(const Key('reset-button')));
    for (final _Line line in kpi) {
      m.rig.receiveEnvelope(envelopeOf(line.message));
    }
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expectRendered(m.rig, const <String>['kpi']);
    expect(m.rig.errors.toString(), isNot(contains('refusé')));
  });

  testWidgets('l\'acte 2 met à jour sur place : même State d\'A2uiSurface '
      'avant et après ses updateDataModel', (tester) async {
    final m = await mountLive(tester);
    final List<_Line> lines = await act2Lines(tester);
    // Jusqu'à 1 600 ms : les quatre surfaces de l'acte 1, avec leurs données.
    await feed(tester, m.rig, m.clock, lines.where((l) => l.tMs <= 1600));
    const List<String> updated = <String>[
      'kpi',
      'trend',
      'reviews',
      'checklist',
    ];
    final Map<String, State> before = <String, State>{
      for (final String id in updated) id: tester.state(surfaceWidget(id)),
    };

    final List<_Line> act2Updates = lines
        .where((l) => l.tMs > 1600 && l.message.containsKey('updateDataModel'))
        .where(
          (l) => updated.contains(
            (l.message['updateDataModel']! as Map)['surfaceId'],
          ),
        )
        .toList();
    expect(act2Updates, hasLength(updated.length));
    await feed(tester, m.rig, m.clock, act2Updates);

    expect(m.rig.errors.toString(), isNot(contains(engineError)));
    for (final String id in updated) {
      expect(
        identical(tester.state(surfaceWidget(id)), before[id]),
        isTrue,
        reason: 'surface $id mise à jour sur place',
      );
    }
    // Les données de l'acte 2 sont bien rendues (tendance Android du kpi).
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('surface-kpi')),
        matching: find.textContaining('−0,54 pt'),
      ),
      findsWidgets,
    );
  });
}
