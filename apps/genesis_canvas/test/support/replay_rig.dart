import 'dart:async';

import 'package:entity_session/entity_session.dart';
import 'package:feature_replay/feature_replay.dart';
import 'package:flutter/widgets.dart';
import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

/// Fil A2UI des messages de test (A2UI 1.0, spec 024).
const A2uiMessages _wire = A2uiMessages();

A2uiEnvelopeReceived _envelope(Map<String, Object?> raw) =>
    A2uiEnvelopeReceived(raw: raw);

A2uiEnvelopeReceived _create(String id) => _envelope(<String, Object?>{
  'version': _wire.version,
  'createSurface': <String, Object?>{
    'surfaceId': id,
    'catalogId': 'https://a2ui.org/specification/v0_9/basic_catalog.json',
  },
});

A2uiEnvelopeReceived _delete(String id) => _envelope(<String, Object?>{
  'version': _wire.version,
  'deleteSurface': <String, Object?>{'surfaceId': id},
});

/// Scène de test : compte les appels du port.
class RecordingReplayStage implements ReplayStage {
  int clears = 0;
  int exits = 0;

  @override
  void clear() => clears++;

  @override
  void exit() => exits++;
}

/// Banc : vrai routeur, vrai journal, vrai lecteur : seule la scène est un double.
class ReplayRig {
  ReplayRig({required bool withJournal}) {
    router = ReplayRouter(
      live: live.stream,
      journal: A2uiJournal(maxEntries: 100),
      nowMs: () => now,
    );
    router.events.listen((_) {});
    if (withJournal) {
      live.add(_create('a'));
      now = 1000;
      live.add(_delete('x'));
      now = 2000;
      live.add(_delete('y'));
    }
    bloc = ReplayBloc(
      router: router,
      stage: stage,
      settings: const ReplaySettings(),
      playerFactory:
          (
            List<JournalEntry> entries, {
            required void Function(A2uiEnvelopeReceived) inject,
            required void Function() clearStage,
          }) => ReplayPlayer(
            entries: entries,
            settings: const ReplaySettings(),
            inject: inject,
            clearStage: clearStage,
          ),
    );
  }

  final StreamController<SessionEvent> live =
      StreamController<SessionEvent>.broadcast(sync: true);
  final RecordingReplayStage stage = RecordingReplayStage();
  late final ReplayRouter router;
  late final ReplayBloc bloc;
  int now = 0;

  void dispose() {
    unawaited(bloc.close());
    router.dispose();
    unawaited(live.close());
  }
}

/// Pose un `Overlay` autour de [child] : le curseur de `ReplayBar` en exige un,
/// que les tests montés sous un simple `Directionality` n'ont pas.
Widget withOverlay(Widget child) => Overlay(
  initialEntries: <OverlayEntry>[
    OverlayEntry(builder: (BuildContext context) => child),
  ],
);
