import 'package:flutter_test/flutter_test.dart';

import 'session_harness.dart';

/// Messages A2UI propres au client (spec 022, E-01 et E-02) : le validateur
/// Go les laisse passer ou ne les voit jamais, ce ne sont donc pas des
/// fixtures du contrat (`contracts/a2ui/genesis/v1/invalid/`).
abstract final class ClientA2uiMessages {
  /// Surface visée : une des quatre de l'acte 1, pour que « aucune surface
  /// n'est affichée » la contrôle.
  static const String surfaceId = 'kpi';

  /// `createSurface` vers [surfaceId], de version [version], avec en plus
  /// les champs [extra] dans le corps de l'opération.
  static Map<String, Object?> createSurface({
    required String version,
    required String catalogId,
    Map<String, Object?> extra = const <String, Object?>{},
  }) => <String, Object?>{
    'version': version,
    'createSurface': <String, Object?>{
      'surfaceId': surfaceId,
      'catalogId': catalogId,
      'sendDataModel': false,
      ...extra,
    },
  };

  /// Ouvre une session voix (le scénario n'en démarre pas) puis publie
  /// [message] comme message `a2ui` de l'agent Qualité, comme les fixtures
  /// refusées du contrat.
  static Future<void> emitInFreshSession(
    WidgetTester tester,
    Map<String, Object?> message,
  ) async {
    await SessionHarness.tap(tester, SessionHarness.startKey);
    await SessionHarness.waitForActiveSession(tester);
    final session = SessionHarness.backend.lastSessionId!;
    await SessionHarness.onServer(
      tester,
      () async => SessionHarness.backend.emit(
        session,
        'a2ui',
        message,
        tMs: 3500,
        agent: 'Qualité',
        task: 'task_1',
      ),
    );
  }
}
