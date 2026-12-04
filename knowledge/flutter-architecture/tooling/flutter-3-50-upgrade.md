---
id: arch-flutter-3-50-upgrade
title: Monter vers Flutter 3.50 / Dart 3.14 — changements cassants et points d'attention
tags: [flutter, dart, sdk-upgrade, breaking-changes, flutter-3-50, dart-3-14, desktop, linux]
status: verified
updated: 2026-12-04
sources: [https://docs.flutter.dev/release/breaking-changes, https://docs.flutter.dev/release/release-notes, https://docs.flutter.dev/release/release-notes/release-notes-3.50.0, https://flutter.dev/blog/whats-new-in-flutter-3-50, https://github.com/flutter/flutter/blob/stable/CHANGELOG.md, https://dart.dev/changelog, https://docs.flutter.dev/release/breaking-changes/soft-hyphen-rendering, https://docs.flutter.dev/release/breaking-changes/widgetspan-rtl-bidi-order, https://docs.flutter.dev/release/breaking-changes/dropdownbuttonformfield-enabled-parameter]
links: [ds-material-ui-decoupling, test-flutter-teardown-invariants, ma-package-versions, perf-desktop-specifics, perf-web-wasm-build, arch-freezed, arch-pub-workspaces]
---
# Flutter 3.50 (Dart 3.14) : peu d'API cassées, mais Material déprécié et du texte rendu autrement

Flutter **3.50** et Dart **3.14** sont sortis le 2026-11-11 (blog 3.50, changelog Dart) ; hotfix **3.50.1** ensuite (CHANGELOG stable, sans date). Aucune version 3.48 ou 3.49 stable : la page des changements cassants passe de 3.47 à 3.50. Relu le 2026-12-04.

## Changements cassants listés pour 3.50 (page officielle)
| Changement | Plateformes | Effet sur une app desktop Linux |
|---|---|---|
| Migrer vers `material_ui` / `cupertino_ui` | toutes | **oui** : `package:flutter/material.dart` déprécié, voir [[ds-material-ui-decoupling]] |
| Soft hyphens (U+00AD) dessinés en fin de ligne (`Hyphens.manual` par défaut, `Hyphens.hidden` pour l'ancien rendu) | natives (web plus tard) | **oui** : lignes plus larges (`longestLine`), goldens à revoir ; toute surcharge de `TextStyle.getParagraphStyle` doit ajouter `Hyphens? hyphens` pour compiler |
| `WidgetSpan` dans un texte RTL ou mixte suit l'ordre bidi visuel | non précisé (mise en page du paragraphe) | seulement en RTL ; retirer les contournements, revoir les goldens |
| `DropdownButtonFormField` : `enabled`, `onChanged` optionnel | `material_ui` ≥ 1.8.0 | compatible ; `enabled: false` coupe l'autovalidation propre au champ |
| Outils de build Android minimum relevés ; drapeaux moteur Android restreints en release ; vérification d'`Intent` plus stricte | Android | non |
| `viewport-fit=cover` et `SafeArea` | web | non |

## Hors de la page, mais ressentis à la montée
- **Fin de test plus stricte** dans `flutter_test` 3.50 (minuteries et rappels de trame contrôlés après les `addTearDown`) : [[test-flutter-teardown-invariants]].
- `test_api` épinglé par le SDK : `test` 1.32.0 au plus sous 3.50.1 ([[ma-package-versions]]).
- `flutter create` : gabarits en `material_ui` (#192947) ; gabarit Linux sans header bar (#190120). Un projet existant garde ses fichiers.
- Linux : compositeur OpenGL de l'embedder remanié ; 3.50.1 corrige un contenu décalé sans `glBlitFramebuffer` (#195885). Détails : [[perf-desktop-specifics]].
- Multi-fenêtre (expérimental) : `RegularWindow*` → `Window*`, `sizedToContent` → `shrinkWrap` (#189363).
- Web : `--no-deprecated-js-interop`, chargement différé Wasm, `--web-content-hash` ([[perf-web-wasm-build]]).
- 3.50.1 corrige aussi : assets Android dont le nom commence par un point (`.env`) ou situés dans un dossier `_…` absents de l'APK/AAB (#196444) ; plantages `flutter run`/`attach` sur `RPCError`.

## Dart 3.14.0 (2026-11-11)
- Cassants : API synchrones expérimentales de `dart:isolate` (exposées par erreur en 3.13) retirées ; `dart:typed_data` : `toString()` SIMD et `min`/`max` de `Float32x4`/`Float64x2` (IEEE 754 pour `NaN`, `-0.0`). `dart:mirrors` déprécié.
- `dart:io` sur macOS : `posix_spawn`, recherche dans le `PATH` du parent (passer des chemins absolus).
- Outils : commande `dart migrate` (relève la contrainte SDK mineure par mineure : `--dry-run`, `--apply`, `--target-sdk`), lint `future_sync_value`, `dart pub upgrade <paquet>@<contrainte>`, `dart run -e`. Aucune entrée sur les plugins d'analyse ni les workspaces.
- Rappel Dart 3.13 (avec Flutter 3.47) : primary constructors ; `final`/`var` interdits sur un paramètre non déclarant ; correctif de promotion de type cassant ([[arch-freezed]]).

## ⚠️ Pièges
- Lire la page des changements cassants **et** le CHANGELOG des hotfix : les correctifs Linux et web de 3.50.1 n'apparaissent que dans ce dernier.
- Viser 3.50.1 plutôt que 3.50.0 sur Linux et en web multi-thread (skwasm).
