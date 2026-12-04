---
id: test-golden-alchemist
title: Golden tests — alchemist (golden_toolkit discontinué)
tags: [golden, alchemist, golden_toolkit, visual]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/alchemist, https://pub.dev/packages/alchemist/changelog, https://pub.dev/api/packages/alchemist, https://pub.dev/packages/golden_toolkit, https://github.com/Betterment/alchemist]
links: [test-pyramid-flutter, test-bdd-hooks-steps, test-coverage-ci, ds-widgetbook-testing, test-flutter-real-fonts-overflow, ds-material-ui-decoupling]
---
# Utiliser alchemist : golden_toolkit est marqué « discontinued »

État relevé sur pub.dev le 2026-12-04 (API, CHANGELOG et code de la 0.15.0) :
- **golden_toolkit 0.15.0 :** publiée le 2023-02-21, toujours marquée *discontinued*.
- **alchemist 0.15.0 :** publiée le 2026-11-17, éditeur vérifié betterment.dev ; README « heavily inspired » de golden_toolkit.
- **0.15.0 est cassante :** alchemist importe `material_ui` et `cupertino_ui` au lieu de `package:flutter/material.dart` ; `AlchemistConfig`, `PlatformGoldensConfig` et `CiGoldensConfig` attendent le `ThemeData` de `material_ui` ; Dart ≥ 3.12, Flutter ≥ 3.44 (et ≥ 3.47 via `material_ui`). Un projet encore sur `flutter/material.dart` reste en 0.14.x (CHANGELOG) ; migration : [[ds-material-ui-decoupling]].

## Deux familles de goldens
- **CI goldens (`goldens/ci/`) :**
  - texte remplacé par des blocs (police Ahem)
  - identiques quel que soit l'OS, donc ce sont eux qui font foi en CI
- **Platform goldens (`goldens/<platform>/`) :**
  - texte lisible, varient selon l'OS
  - utiles en local pour la revue humaine

```dart
goldenTest(
  'surface A2UI facture',
  fileName: 'a2ui_invoice_card',
  builder: () => GoldenTestGroup(children: [
    GoldenTestScenario(name: 'défaut', child: InvoiceCard(fixture)),
    GoldenTestScenario.withTextScaleFactor(
      name: 'texte x2', textScaleFactor: 2, child: InvoiceCard(fixture)),
  ]),
);
```

## Configuration globale
- `test/flutter_test_config.dart` enveloppe `testMain` dans `AlchemistConfig.runWithConfig(...)`.
- Paramètres réglables : `theme`, `platformGoldensConfig: PlatformGoldensConfig(enabled: !isCI)`, `ciGoldensConfig`.
- `goldenTest` porte le tag `golden` par défaut : `flutter test --update-goldens`, `--tags golden` ou `--exclude-tags golden`.
- `diffThreshold` (défaut `0.0`) tolère une fraction de pixels différents.

## Cas du projet
Figer en golden le rendu d'un message A2UI enregistré : c'est une non-régression du catalogue A2UI.

## ⚠️ Pièges
- Les ombres sont instables : `renderShadows` vaut `false` en CI, `true` en platform. Pour les animations, `pumpBeforeTest` (défaut `onlyPumpAndSettle`) contrôle le pump avant capture.
- Ne jamais committer de platform goldens générés sur des OS différents.
