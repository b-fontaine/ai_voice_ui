---
id: test-patrol
title: Patrol — E2E avec automatisation native
tags: [integration, e2e, patrol, native, permissions]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/patrol, https://pub.dev/packages/patrol/changelog, https://pub.dev/packages/patrol_cli, https://pub.dev/packages/patrol_cli/changelog, https://patrol.leancode.co/documentation, https://patrol.leancode.co/documentation/compatibility-table, https://pub.dev/packages/bdd_widget_test]
links: [test-integration-test, test-bdd-build-yaml, test-pyramid-flutter]
---
# Patrol : nécessaire dès qu'un test touche l'UI native (permission micro)

Versions relevées sur pub.dev le 2026-12-04 (CHANGELOG et code lus) :
- **`patrol` 4.12.0** et **`patrol_cli` 4.10.0** (leancode.co, 2026-11-24) ; des **5.0.0-dev.2** existent (2026-12-02), majeure non stable.
- `patrol_cli` s'installe avec `dart pub global activate patrol_cli`.
- Plateformes du plugin : Android, iOS, macOS, web (pas Linux ni Windows).
- 4.11.0 : automatisation macOS (`$.platform.macos`), couverture Dart sur fermes Android (`patrol coverage pull`, CLI ≥ 4.9.0). 4.12.0 : captures web, règles R8, import de `flutter/widgets.dart` au lieu de `flutter/material.dart`.

```dart
patrolTest('accepte la permission micro et démarre la session', ($) async {
  await $.pumpWidgetAndSettle(const App());
  await $(#mic).tap();
  if (await $.platform.mobile.isPermissionDialogVisible()) {
    await $.platform.mobile.grantPermissionWhenInUse();
  }
});
```

## Points clés
- **Finders `$` :** recherche par `#key`, par type ou par texte, chaînables : `$(Scaffold).$(#box1).$('Log in')`.
- **Outillage CLI :**
  - `patrol doctor` vérifie la toolchain
  - `patrol test -t patrol_test/x_test.dart` lance un test
  - les tests vivent dans `patrol_test/` par défaut (`test_directory` dans `pubspec.yaml`)
- **Bundle de tests :** `test_bundle.dart` est généré : l'ajouter au `.gitignore`, comme `.patrol.env`.
- **Couplage avec bdd_widget_test :** options `testMethodName: patrolTest`, `testerName: $`, `testerType: PatrolIntegrationTester`, `includeIntegrationTestBinding: false`, plus les imports via `customHeaders`.

## ⚠️ Pièges
- Compatibilité (table officielle et CHANGELOG relus le 2026-12-04) : `patrol_cli` 4.7.0+ ↔ `patrol` 4.9.0+, Flutter >= 3.32.0. Les fonctions opt-in ont leur propre minimum (découverte au build en une classe par fichier, captures natives Android : CLI 4.8.0 / `patrol` 4.10.0 ; couverture par test Android 12+ : CLI 4.10.0 / `patrol` 4.12.0). Épingler les deux en CI.
- Permissions : `$.platform.mobile` expose aussi `grantPermissionOnlyThisTime()` et `denyPermission()` ; les garder derrière `isPermissionDialogVisible()` (relu dans `platform_automator.dart` de la 4.12.0).
- iOS/macOS : depuis Patrol 4.7.0, le support de Swift Package Manager demande quelques ajustements de setup (relevé du 2026-10-26, non vérifié le 2026-12-04).
