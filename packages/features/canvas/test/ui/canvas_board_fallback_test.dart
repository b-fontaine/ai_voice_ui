import 'package:a2ui_core/a2ui_core.dart' as a2ui;
import 'package:flutter_test/flutter_test.dart';
import 'package:genui/genui.dart' show Surface;
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;
import 'package:shared_design_system/shared_design_system.dart'
    show sceneMaterialTheme;

import '../support/catalog_harness.dart';

/// Test de caractérisation de Q-95 : le widget d'erreur de `genui`
/// (`FallbackWidget`, seul contact de genui 0.10.4 avec Material) se rend sans
/// exception sous le `MaterialApp` de `material_ui` et le thème de la scène.
/// Il fige l'état actuel (option 1 de Q-95) et sera supprimé avec `genui`
/// en 022.
void main() {
  testWidgets('composant absent du catalogue : widget d erreur de genui rendu '
      'sans exception sous material_ui', (tester) async {
    final h = CatalogHarness('kpi', 'kpi');
    await tester.pumpWidget(
      MaterialApp(
        theme: sceneMaterialTheme(),
        home: Scaffold(
          body: Surface(surfaceContext: h.controller.contextFor('kpi')),
        ),
      ),
    );

    h.controller.handleMessage(a2ui.A2uiMessage.fromJson(h.fixture[0]));
    h.controller.handleMessage(
      a2ui.A2uiMessage.fromJson(<String, dynamic>{
        'version': 'v0.9',
        'updateComponents': <String, dynamic>{
          'surfaceId': 'kpi',
          'components': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'root', 'component': 'AbsentFromCatalog'},
          ],
        },
      }),
    );
    for (var i = 0; i < 6; i++) {
      await tester.pump();
    }

    expect(tester.takeException(), isNull);
    expect(find.text('An error occurred'), findsOneWidget);
  });
}
