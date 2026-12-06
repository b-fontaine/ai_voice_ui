import 'package:flutter_test/flutter_test.dart';

import 'session_harness.dart';

/// Messages A2UI propres au client (spec 022, E-01 et E-02 ; spec 024, W-03
/// et W-04) : ils éprouvent le validateur de l'app sans passer par les
/// fixtures du contrat (`contracts/a2ui/genesis/<version>/invalid/`).
abstract final class ClientA2uiMessages {
  /// Surface visée : une des quatre de l'acte 1, pour que « aucune surface
  /// n'est affichée » la contrôle.
  static const String surfaceId = 'kpi';

  /// Identifiant du catalogue `genesis` de version [catalogVersion] (`v1` :
  /// fil A2UI v0.9 ; `v2` : fil A2UI v1.0, choix C1 de la spec 024 et
  /// pdr-0055). Écrit ici, et non lu du faux backend, pour qu'un message
  /// v1.0 vise le catalogue v2 quel que soit le catalogue de la session.
  static String genesisCatalogId(String catalogVersion) =>
      'https://genesis-canvas.example/a2ui/catalogs/genesis/$catalogVersion';

  /// Catalogue du fil A2UI v1.0 (`genesis` v2).
  static final String v2CatalogId = genesisCatalogId('v2');

  /// Composants en ligne d'un `createSurface` v1.0 (capacité de v1.0 que
  /// Genesis Canvas n'adopte pas, revue du plan 024 P1) : la racine de la
  /// surface [surfaceId], liée par `@path`.
  static const List<Map<String, Object?>> inlineComponents =
      <Map<String, Object?>>[
        <String, Object?>{
          'id': 'root',
          'component': 'KeyIndicator',
          'data': <String, Object?>{'@path': '/$surfaceId'},
        },
      ];

  /// `createSurface` vers [surfaceId], de version [version], avec en plus
  /// les champs [extra] dans le corps de l'opération.
  static Map<String, Object?> createSurface({
    required String version,
    required String catalogId,
    String surface = surfaceId,
    Map<String, Object?> extra = const <String, Object?>{},
  }) => <String, Object?>{
    'version': version,
    'createSurface': <String, Object?>{
      'surfaceId': surface,
      'catalogId': catalogId,
      'sendDataModel': false,
      ...extra,
    },
  };

  /// Ouvre une session voix (le scénario n'en démarre pas) puis publie
  /// [message] comme message `a2ui` de l'agent Qualité, comme les fixtures
  /// refusées du contrat.
  static Future<void> emitInFreshSession(
    WidgetTester tester,
    Map<String, Object?> message,
  ) => emitAllInFreshSession(tester, <Map<String, Object?>>[message]);

  /// Comme [emitInFreshSession], pour plusieurs messages publiés dans l'ordre
  /// d'une même session.
  static Future<void> emitAllInFreshSession(
    WidgetTester tester,
    List<Map<String, Object?>> messages,
  ) async {
    await SessionHarness.tap(tester, SessionHarness.startKey);
    await SessionHarness.waitForActiveSession(tester);
    final session = SessionHarness.backend.lastSessionId!;
    await SessionHarness.onServer(tester, () async {
      for (final message in messages) {
        SessionHarness.backend.emit(
          session,
          'a2ui',
          message,
          tMs: 3500,
          agent: 'Qualité',
          task: 'task_1',
        );
      }
    });
  }
}
