import 'package:flutter_test/flutter_test.dart';

import '../support/wire_harness.dart';

/// Usage: l'app lancée sur le scénario embarqué {'act1-replay-v09'}
///
/// Mode scénario (`GENESIS_SCENARIO`) : l'app rejoue l'asset
/// `assets/replays/<scénario>.jsonl`, sans backend ; ses erreurs sont captées.
Future<void> lappLanceeSurLeScenarioEmbarque(
  WidgetTester tester,
  String scenario,
) async {
  await WireHarness.launchScenario(tester, scenario);
}
