import 'package:flutter_test/flutter_test.dart';

import '../support/keys.dart';
import '../support/session_harness.dart';

/// Usage: le panneau protocole affiche le code de refus {'bad_version'}
///
/// Le code est écrit à côté de la marque « refusé » de l'entrée du panneau.
Future<void> lePanneauProtocoleAfficheLeCodeDeRefus(
  WidgetTester tester,
  String code,
) async {
  await SessionHarness.waitFor(
    tester,
    find.descendant(
      of: find.byKey(AcceptanceKeys.protocolPanel),
      matching: find.text(code),
    ),
    'le panneau protocole doit montrer le code de refus « $code »',
  );
}
