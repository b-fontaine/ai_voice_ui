import 'package:flutter_test/flutter_test.dart';

import '../support/client_a2ui_messages.dart';

/// Usage: le serveur émet un createSurface de version {'1.0'} sur le catalogue genesis {'v1'}
///
/// Ouvre une session voix puis publie un `createSurface` de version
/// [version] dont le `catalogId` est celui du catalogue `genesis`
/// [catalogVersion] (`v1` : catalogue du fil v0.9).
Future<void> leServeurEmetUnCreatesurfaceDeVersionSurLeCatalogueGenesis(
  WidgetTester tester,
  String version,
  String catalogVersion,
) async {
  await ClientA2uiMessages.emitInFreshSession(
    tester,
    ClientA2uiMessages.createSurface(
      version: version,
      catalogId: ClientA2uiMessages.genesisCatalogId(catalogVersion),
    ),
  );
}
