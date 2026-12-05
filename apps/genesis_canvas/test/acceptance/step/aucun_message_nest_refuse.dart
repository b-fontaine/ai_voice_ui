import 'package:flutter_test/flutter_test.dart';

import '../support/wire_harness.dart';

/// Usage: aucun message n'est refusé
///
/// Aucune entrée du panneau du protocole n'est marquée refusée, et la sortie
/// d'erreurs de l'app en mode scénario ne signale aucun refus du validateur.
Future<void> aucunMessageNestRefuse(WidgetTester tester) async {
  await tester.pump();
  final refused = <String>[
    for (final e in WireHarness.panelEntries(tester))
      if (!e.accepted)
        '#${e.index} ${e.operation.name} · ${e.surfaceId} : '
            '${e.rejectionCode} ${e.json}',
  ];
  expect(
    refused,
    isEmpty,
    reason: 'le panneau du protocole montre des messages refusés : $refused',
  );
  final errors = WireHarness.errors.toString();
  expect(
    errors.contains('refusé'),
    isFalse,
    reason: "le validateur A2UI de l'app a refusé un message : $errors",
  );
}
