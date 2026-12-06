import 'package:flutter_test/flutter_test.dart';

import '../../support/pump_until.dart';
import '../support/keys.dart';
import '../support/session_harness.dart';
import '../support/wire_harness.dart';

/// Usage: le panneau protocole affiche un message {'refusé'}
///
/// `refusé` : la marque « refusé » est écrite dans le panneau. `accepté` : le
/// panneau n'écrit aucune marque pour un message accepté ; l'étape attend une
/// entrée acceptée dans le fil du panneau (`ProtocolEntry.accepted`).
Future<void> lePanneauProtocoleAfficheUnMessage(
  WidgetTester tester,
  String mark,
) async {
  if (mark == 'accepté') {
    await pumpUntil(
      tester,
      () => WireHarness.panelEntries(tester).any((e) => e.accepted),
      timeout: SessionHarness.wait,
      reason: 'le panneau protocole doit montrer un message « accepté »',
    );
    return;
  }
  await SessionHarness.waitFor(
    tester,
    find.descendant(
      of: find.byKey(AcceptanceKeys.protocolPanel),
      matching: find.text(mark),
    ),
    'le panneau protocole doit marquer un message « $mark »',
  );
}
