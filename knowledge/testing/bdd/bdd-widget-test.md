---
id: test-bdd-widget-test
title: bdd_widget_test — tests de widgets générés depuis Gherkin
tags: [bdd, gherkin, bdd_widget_test, build_runner, widgets]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/bdd_widget_test, https://pub.dev/packages/bdd_widget_test/changelog, https://pub.dev/api/packages/bdd_widget_test/versions/3.1.0, https://pub.dev/packages/material_ui]
links: [di-setup-versions, ds-material-ui-decoupling, test-bdd-feature-syntax, test-bdd-build-yaml, test-bdd-hooks-steps, test-bdd-gherkin-practices, test-bdd-app-running-fixture, proj-sk-patterns]
---
# Des fichiers `.feature` transformés en `testWidgets` par build_runner

Versions observées sur pub.dev (2026-12-04) : **3.0.5** (2026-11-11, `build ^4`) et **3.1.0** (2026-11-13, `build ^5`, `build_runner` ≥ 2.17.1, Dart ^3.11) ; 3.0.4 au 2026-10-26. Éditeur vérifié : leushchenko.com, licence MIT.

- **3.0.5** : option `literalParameters` (désactivée par défaut), corrections d'accolades et de plans de scénario. Montée 3.0.4 → 3.0.5 : tests générés identiques (après `dart format`), constaté le 2026-12-04.
- **3.1.0** : passe à `build` 5 ; changelog : « tests générés inchangés ». Inutilisable tant qu'un autre générateur du workspace reste en `build` 4 (`injectable_generator` 3.1.3, `widgetbook` 4 bêta : [[di-setup-versions]]).

## Fonctionnement
- **Parsing :** les `*.feature` sont lus par `cucumber_gherkin`. Un Gherkin invalide fait échouer le build, avec fichier, ligne et colonne.
- **Mapping :** chaque `Feature` devient un `group` et chaque `Scenario` un `testWidgets`.
- **Steps :** chaque step correspond à une fonction Dart dans un dossier `step/` voisin. Le keyword (Given, When, Then...) est ignoré pour l'appariement.
- **Fichiers générés :** les fichiers `_test.dart` sont régénérés et **ne doivent pas être édités**. Les fichiers de steps ne sont jamais écrasés.

## Installation
```yaml
dev_dependencies:
  build_runner: any
  bdd_widget_test: ^3.0.5
```
- Le README demande d'ajouter **`material_ui`** aux dépendances de l'app (`flutter pub add material_ui`), car les tests et steps prédéfinis générés l'importent. `material_ui` (1.12.0 au 2026-12-04) est la bibliothèque Material sortie du framework (ex-`package:flutter/material.dart`, déprécié depuis Flutter 3.50) et exige Flutter >= 3.47.0. Migration : `dart fix --apply --code=migrate_design_widgets` ([[ds-material-ui-decoupling]]).
- Commandes : `dart run build_runner watch --delete-conflicting-outputs`, puis `flutter test`.

```gherkin
Feature: Counter
  Scenario: Initial counter value is 0
    Given the app is running
    Then I see {'0'} text
```

## ⚠️ Pièges
- Les paramètres entre `{}` sont recopiés tels quels en Dart : `{'0'}` est une `String`, `{0}` un `int`.
- Le README conseille 3 à 5 steps par scénario.
- Les doc strings (`"""`) sont parsées mais ignorées.
- Versionner ou non les `_test.dart` générés : décision d'équipe (opinion : les versionner simplifie la CI, sinon lancer `build_runner build` avant `flutter test`).
