import 'package:flutter_test/flutter_test.dart';

import '../support/keys.dart';
import '../support/wire_harness.dart';

/// Usage: les quatre cellules de l'acte 1 sont affichées comme avec le scénario {'act1-replay'}
///
/// Photographie les quatre cellules du scénario courant, relance l'app sur le
/// scénario de référence [reference] pour photographier les siennes, compare,
/// puis relance et rejoue le scénario courant : les étapes suivantes le
/// retrouvent dans l'état où il était.
Future<void> lesQuatreCellulesDeLacte1SontAfficheesCommeAvecLeScenario(
  WidgetTester tester,
  String reference,
) async {
  final current = WireHarness.scenario!;
  final shown = WireHarness.act1Cells(tester);
  expect(
    shown.keys,
    containsAll(AcceptanceKeys.act1Surfaces),
    reason:
        "le scénario « $current » n'affiche pas les quatre cellules de "
        "l'acte 1 : ${shown.keys.toList()}",
  );
  await WireHarness.relaunchScenario(tester, reference);
  await WireHarness.playToEnd(tester);
  final expected = WireHarness.act1Cells(tester);
  expect(
    expected.keys,
    containsAll(AcceptanceKeys.act1Surfaces),
    reason: "le scénario de référence « $reference » n'affiche pas l'acte 1",
  );
  expect(
    shown,
    expected,
    reason:
        "les cellules de l'acte 1 du scénario « $current » diffèrent de "
        'celles de « $reference »',
  );
  await WireHarness.relaunchScenario(tester, current);
  await WireHarness.playToEnd(tester);
}
