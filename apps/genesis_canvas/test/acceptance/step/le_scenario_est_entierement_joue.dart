import 'package:flutter_test/flutter_test.dart';

import '../support/wire_harness.dart';

/// Usage: le scénario est entièrement joué
///
/// Le rejeu s'enchaîne sans attente ; un scénario illisible (asset absent,
/// ligne invalide) est signalé « Rejeu impossible » par l'app.
Future<void> leScenarioEstEntierementJoue(WidgetTester tester) async {
  await WireHarness.playToEnd(tester);
  final errors = WireHarness.errors.toString();
  expect(
    errors.contains('Rejeu impossible'),
    isFalse,
    reason:
        "le scénario « ${WireHarness.scenario} » n'a pas pu être joué : "
        '$errors',
  );
}
