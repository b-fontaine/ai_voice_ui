import 'package:flutter_test/flutter_test.dart';

import '../support/keys.dart';
import '../support/session_harness.dart';

/// Usage: le serveur émet les surfaces de l'acte 1
///
/// Ouvre une session voix (le scénario n'en démarre pas), puis publie toute
/// la session de l'acte 1 telle que le faux backend l'émet (plan, activité,
/// trois temps de chacune des quatre surfaces) et attend les quatre cellules.
Future<void> leServeurEmetLesSurfacesDeLacte1(WidgetTester tester) async {
  await SessionHarness.tap(tester, SessionHarness.startKey);
  await SessionHarness.waitForActiveSession(tester);
  final session = SessionHarness.backend.lastSessionId!;
  await SessionHarness.onServer(
    tester,
    () => SessionHarness.backend.emitGenesisAct1(session),
  );
  for (final id in AcceptanceKeys.act1Surfaces) {
    await SessionHarness.waitFor(
      tester,
      find.byKey(AcceptanceKeys.surface(id)),
      "la surface « $id » de l'acte 1 n'est pas affichée",
    );
  }
}
