import 'package:flutter_test/flutter_test.dart';

import '../support/client_a2ui_messages.dart';
import '../support/session_harness.dart';

/// Usage: le serveur émet un createSurface de version {'1.0'}
///
/// Ouvre une session voix puis publie un `createSurface` complet, valide en
/// tout point sauf sa version.
Future<void> leServeurEmetUnCreatesurfaceDeVersion(
  WidgetTester tester,
  String version,
) async {
  await ClientA2uiMessages.emitInFreshSession(
    tester,
    ClientA2uiMessages.createSurface(
      version: version,
      catalogId: SessionHarness.backend.catalogId,
    ),
  );
}
