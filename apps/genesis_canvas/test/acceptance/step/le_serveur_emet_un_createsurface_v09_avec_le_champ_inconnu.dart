import 'package:flutter_test/flutter_test.dart';

import '../support/client_a2ui_messages.dart';
import '../support/session_harness.dart';

/// Usage: le serveur émet un createSurface v0.9 avec le champ inconnu {'extra'}
///
/// Ouvre une session voix puis publie un `createSurface` v0.9 valide auquel
/// s'ajoute le champ [field] (valeur `1`) dans le corps de l'opération.
Future<void> leServeurEmetUnCreatesurfaceV09AvecLeChampInconnu(
  WidgetTester tester,
  String field,
) async {
  await ClientA2uiMessages.emitInFreshSession(
    tester,
    ClientA2uiMessages.createSurface(
      version: 'v0.9',
      catalogId: SessionHarness.backend.catalogId,
      extra: <String, Object?>{field: 1},
    ),
  );
}
