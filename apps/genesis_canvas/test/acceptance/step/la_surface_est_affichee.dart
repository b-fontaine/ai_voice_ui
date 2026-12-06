import 'package:flutter_test/flutter_test.dart';

import '../support/keys.dart';
import '../support/session_harness.dart';

/// Usage: la surface {'crashes'} est affichée
///
/// La cellule de la surface existe à l'écran.
Future<void> laSurfaceEstAffichee(WidgetTester tester, String surface) async {
  await SessionHarness.waitFor(
    tester,
    find.byKey(AcceptanceKeys.surface(surface)),
    'la surface $surface doit être affichée',
  );
}
