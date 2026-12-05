import 'package:flutter_test/flutter_test.dart';

import '../support/client_a2ui_messages.dart';

/// Usage: le serveur émet un createSurface v1.0 avec le champ inconnu {'extra'}
///
/// Ouvre une session voix puis publie un `createSurface` v1.0 valide (catalogue
/// `genesis` v2) auquel s'ajoute le champ [field] (valeur `1`) dans le corps
/// de l'opération.
Future<void> leServeurEmetUnCreatesurfaceV10AvecLeChampInconnu(
  WidgetTester tester,
  String field,
) async {
  await ClientA2uiMessages.emitInFreshSession(
    tester,
    ClientA2uiMessages.createSurface(
      version: '1.0',
      catalogId: ClientA2uiMessages.v2CatalogId,
      extra: <String, Object?>{field: 1},
    ),
  );
}
