---
id: ds-material-ui-decoupling
title: Flutter 3.47 à 3.50 — Material et Cupertino sortent du framework (dépréciés en 3.50)
tags: [material-ui, cupertino-ui, flutter-3-47, flutter-3-50, migration, material-3-expressive]
status: verified
updated: 2026-12-04
sources: [https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui, https://flutter.dev/blog/decoupling-material-cupertino, https://docs.flutter.dev/release/breaking-changes, https://docs.flutter.dev/release/release-notes/release-notes-3.50.0, https://pub.dev/packages/material_ui, https://pub.dev/packages/material_ui/changelog]
links: [ds-package-structure, ds-governance-versioning, ds-typography, ds-motion, arch-pub-workspaces, test-bdd-widget-test]
---
# Material vit dans `package:material_ui` : opt-in en 3.47, `package:flutter/material.dart` déprécié en 3.50

- **Flutter 3.47** publie `material_ui` et `cupertino_ui` en 1.0.0, **opt-in** : des copies du code gelé depuis Flutter 3.44.
- **Flutter 3.50** (Dart 3.14) publie la **dépréciation formelle** des bibliothèques intégrées (PR « Deprecate design libraries » #192957, « Deprecate decoupled localizations, add dart fixes » #192954). Chaque import de `package:flutter/material.dart` produit un `deprecated_member_use` : bloquant pour une analyse à zéro avertissement. Vérifié le 2026-12-04 (3.50.1).
- `material_ui` **1.12.0** (2026-11-30, éditeur flutter.dev, Flutter >= 3.47.0) dépend de `cupertino_ui ^1.0.0`, `flutter_localizations` et `intl ^0.20.2`. Il évolue hors du cycle du framework.

## Migration (README de `material_ui`, appliquée le 2026-12-04)
1. `dart fix --apply --code=migrate_design_widgets` : ajoute le paquet et réécrit les imports en `package:material_ui/material_ui.dart` (et non `--code=deprecated_member_use`). Le lancer sur **tout** le workspace ; ajouter le paquet à la main si besoin (`flutter pub add material_ui`).
2. Localisations : `GlobalMaterialLocalizations` de `material_ui` (`localizationsDelegates: GlobalMaterialLocalizations.delegates`), seulement si l'app les utilisait.
3. Sous-arbres ou paquets tiers encore en `flutter/material` : `MaterialUiCompatibilityBridge` fait le pont pour `ThemeData` et `MaterialLocalizations` (par exemple dans `MaterialApp.builder`).

## ⚠️ Pièges
- **Types distincts.** `Theme`, `ThemeData` et `MaterialLocalizations` de `material_ui` ne sont pas ceux de `flutter/material`. Un paquet tiers resté en `flutter/material` ne voit pas le thème posé par le `MaterialApp` de `material_ui` : il lit un `ThemeData` **de repli** (constaté le 2026-12-04 avec le widget d'erreur de `genui` 0.10.4 : texte par défaut quasi illisible sur un fond sombre).
- **Le pont est lui-même `@Deprecated`** (`material_ui` 1.12.0 : « temporary migration utility… will be removed in a future release ») : l'utiliser fait réapparaître un `deprecated_member_use`. Avec une analyse à zéro avertissement, choisir entre une exception d'analyse temporaire, accepter le repli sur les seuls widgets tiers concernés, ou attendre que le paquet tiers migre.
- Ne pas mélanger les deux imports dans un même paquet.

## M3 Expressive
Le billet officiel du 2026-09-09 dit seulement que des implémentations officielles de Material 3 Expressive (et de Liquid Glass) sont **en cours**. Rien n'est livré, canal de livraison non précisé (non revérifié le 2026-12-04).

## Conséquences pour un design system (opinion)
- Le paquet du DS dépend **explicitement** de `material_ui`, épinglé dans le workspace ([[arch-pub-workspaces]]) ; chaque montée se vérifie (goldens, Widgetbook) : les composants ne suivent plus la version de Flutter.
- Rester sur M3 baseline derrière les tokens du DS, pour migrer quand Expressive sortira.
