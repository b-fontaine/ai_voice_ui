---
id: ds-widgetbook-versions
title: Widgetbook — 3.25.0 stable, 4.0.0-beta.15 en préversion
tags: [widgetbook, versions, design-system]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/api/packages/widgetbook/versions/4.0.0-beta.15, https://pub.dev/packages/widgetbook/versions, https://pub.dev/packages/widgetbook/changelog, https://pub.dev/packages/widgetbook_annotation/changelog, https://pub.dev/api/packages/widgetbook_generator, https://pub.dev/api/packages/widgetbook]
links: [adr-0008-ds-widgetbook-4-beta, di-setup-versions, ds-widgetbook-4-risks, ds-widgetbook-4-setup, ds-widgetbook-4-beta, ds-widgetbook-4-genui, ds-widgetbook-setup, ds-widgetbook-api-history]
---
# Widgetbook : la stable est 3.25.0, la préversion 4.0.0-beta.15

État sur pub.dev au 2026-10-28, préversion revérifiée le 2026-12-04 :
- **stable (`latest`) : `widgetbook 3.25.0`** (2026-06-25, Flutter >=3.44) ;
- **préversion : `4.0.0-beta.15`** (2026-11-02, Dart >=3.10.0 <4.0.0, Flutter >=3.38.0 ; dépend de `build ^4.0.0`, `analyzer >=8 <15`, `source_gen ^4`). Seul changement : l'arbre de navigation suit le chemin sélectionné (liens profonds). Montée beta.14 → beta.15 sans changement de code, code généré identique, sous Flutter 3.50.1 (2026-12-04) ;
- `4.0.0-beta.14` (2026-09-11), accompagnée de `widgetbook_cli 4.0.0-beta.14` (Dart >=3.11).

Packages compagnons de la 3.25.0 (Dart >=3.10, Flutter >=3.44) :
- `widgetbook_annotation 3.11.0` (2026-02-18, Dart >=3.10) ;
- `widgetbook_generator 3.24.0` (2026-06-08, Dart >=3.10, préversions 4.0.0-alpha.x) ;
- `widgetbook_cli 3.15.0` (2026-06-08, **Dart >=3.11**).
Ils ne servent pas en v4 : générateur et tests y sont fusionnés dans `widgetbook` ([[ds-widgetbook-4-setup]]).

## Règles si l'on adopte la bêta v4 ([[adr-0008-ds-widgetbook-4-beta]])
- Épingler **`widgetbook: 4.0.0-beta.15` en version exacte** (sans `^`). La CLI, si on l'utilise, suit le même numéro (opinion).
- Intérêt de la v4 : elle documente le catalogue GenUI ([[ds-widgetbook-4-genui]]). C'est une avance de phase à assumer explicitement.
- Chaque montée de bêta passe par une PR dédiée, après lecture du CHANGELOG de la branche `v4`.
- La **3.25.0 reste la stable** et sert de repli. Les notes 3.x (setup, knobs, addons, api-history) restent une référence.

## ⚠️ Pièges
- Beaucoup d'articles et d'exemples de 2023-2024 utilisent des API dépréciées depuis : DeviceFrameAddon, AccessibilityAddon, WidgetbookCloudIntegration. Voir [[ds-widgetbook-api-history]].
- Les exemples v4 antérieurs à la beta.7 ne compilent plus ([[ds-widgetbook-4-beta]]).
- **Toutes les versions ≥ 4.0.0-alpha.5 dépendent de `build ^4`** : `widgetbook` bloque `build_runner` ≥ 2.17 (`build` 5) au même titre qu'`injectable_generator` 3.1.3 ([[di-setup-versions]]). Vérifié le 2026-12-04. La section « Unreleased » de la branche `v4` autorise `build` 5.x (#2073), non publiée au 2026-12-04 : voir [[ds-widgetbook-4-risks]].
- Revérifier sur pub.dev avant chaque nouveau chantier : l'information est datée.
