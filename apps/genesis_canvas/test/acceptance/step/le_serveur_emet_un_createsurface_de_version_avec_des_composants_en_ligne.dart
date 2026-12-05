import 'package:flutter_test/flutter_test.dart';

import '../support/client_a2ui_messages.dart';

/// Usage: le serveur émet un createSurface de version {'1.0'} avec des composants en ligne
///
/// Ouvre une session voix puis publie un `createSurface` de version
/// [version] sur le catalogue `genesis` v2, valide en tout point sauf ses
/// `components` en ligne (capacité v1.0 non adoptée, revue du plan 024 P1).
Future<void> leServeurEmetUnCreatesurfaceDeVersionAvecDesComposantsEnLigne(
  WidgetTester tester,
  String version,
) async {
  await ClientA2uiMessages.emitInFreshSession(
    tester,
    ClientA2uiMessages.createSurface(
      version: version,
      catalogId: ClientA2uiMessages.v2CatalogId,
      extra: <String, Object?>{
        'components': ClientA2uiMessages.inlineComponents,
      },
    ),
  );
}
