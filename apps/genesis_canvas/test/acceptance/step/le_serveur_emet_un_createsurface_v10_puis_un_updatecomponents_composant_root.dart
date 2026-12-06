import 'package:flutter_test/flutter_test.dart';

import '../support/client_a2ui_messages.dart';

/// Usage: le serveur émet un createSurface v1.0 puis un updateComponents {'sans'} composant root
///
/// Ouvre une session voix puis publie, pour la surface `crashes` (catalogue
/// `genesis` v2), un `createSurface` v1.0 puis un `updateComponents` v1.0 d'un
/// seul composant `CrashList` lié à `/crashes`. [withRoot] vaut `avec` (le
/// composant a l'id `root`) ou `sans` (id `crash_list`, pas de `root`).
Future<void> leServeurEmetUnCreatesurfaceV10PuisUnUpdatecomponentsComposantRoot(
  WidgetTester tester,
  String withRoot,
) async {
  final hasRoot = switch (withRoot) {
    'avec' => true,
    'sans' => false,
    _ => fail('« avec » ou « sans » attendu, reçu : $withRoot'),
  };
  const surface = 'crashes';
  await ClientA2uiMessages.emitAllInFreshSession(tester, <Map<String, Object?>>[
    ClientA2uiMessages.createSurface(
      version: '1.0',
      catalogId: ClientA2uiMessages.v2CatalogId,
      surface: surface,
    ),
    <String, Object?>{
      'version': '1.0',
      'updateComponents': <String, Object?>{
        'surfaceId': surface,
        'components': <Map<String, Object?>>[
          <String, Object?>{
            'id': hasRoot ? 'root' : 'crash_list',
            'component': 'CrashList',
            'data': <String, Object?>{'@path': '/$surface'},
          },
        ],
      },
    },
  ]);
}
