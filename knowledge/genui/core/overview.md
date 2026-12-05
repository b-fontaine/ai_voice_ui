---
id: genui-overview
title: Paquets Dart A2UI — a2ui_core, a2ui_flutter, a2ui_agent (statut déc. 2026)
tags: [genui, a2ui, a2ui_core, a2ui_flutter, flutter, versions]
status: verified
updated: 2026-12-05
sources: [https://pub.dev/api/packages/genui, https://pub.dev/api/packages/genui_a2a, https://pub.dev/api/packages/a2ui_core, https://pub.dev/api/packages/a2ui_flutter, https://pub.dev/api/packages/a2ui_agent, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/dart/a2ui_flutter/CHANGELOG.md, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-architecture, genui-migration-to-a2ui-packages, genui-a2ui-overview, genui-migration-0-10, proto-a2ui-pointer, ma-package-versions]
---
# L'UI générative Flutter passe par trois paquets du dépôt A2UI ; `genui` est arrêté

`genui` est marqué arrêté sur pub.dev (`isDiscontinued: true`, `replacedBy: a2ui_flutter`). Le projet A2UI (`a2ui-project/a2ui`, dossier `dart/`) publie trois paquets qui le remplacent. Un même `MessageProcessor` lit A2UI v0.9 et v1.0.

## Versions relevées sur l'API pub.dev le 2026-12-04

| Paquet | Version | Publiée | Rôle | Contraintes |
|---|---|---|---|---|
| `a2ui_core` | 0.10.0 | 2026-12-01 | messages, `MessageProcessor`, surfaces, `DataModel`, fonctions du catalogue de base | Dart ≥ 3.13.0 (depuis 0.9.0), `json_schema_builder ^0.1.7`, `preact_signals`, sans Flutter |
| `a2ui_flutter` | 0.6.0 | 2026-12-01 | `A2uiSurface`, `ComponentImplementation`, `ComponentProps`, catalogue de base | Dart ≥ 3.13.0, Flutter ≥ 3.47.0, `a2ui_core ^0.10.0`, `video_player` |
| `a2ui_agent` | 0.6.0 | 2026-12-01 | prompt d'un modèle et analyse de sa réponse (pour une app ou un serveur Dart qui appelle le modèle) | Dart ≥ 3.13.0, `a2ui_core ^0.10.0` |
| `genui` | 0.10.4 | 2026-09-29 | **arrêté**, remplacé par `a2ui_flutter` | `a2ui_core ^0.1.0` |
| `genui_a2a` | 0.10.1 | 2026-07-20 | **arrêté**, sans remplaçant déclaré | `genui ^0.10.0` |

Première version d'`a2ui_flutter` : 0.1.0, publiée le 2026-11-04 (API pub.dev, champ `published`, relevé le 2026-12-05).

- Rythme : `a2ui_core` est passé de 0.1.1 (août) à 0.10.0 (décembre) en neuf mineures, dont plusieurs cassantes ; `a2ui_flutter` monte à chaque fois avec lui.
- Une app qui n'appelle aucun modèle n'a besoin que d'`a2ui_core` et `a2ui_flutter` ; `a2ui_agent` remplace `PromptBuilder`, `A2uiTransportAdapter` et `Conversation` côté prompt.
- Correspondances et pièges de migration : [genui-migration-to-a2ui-packages].

## À venir (section « Unreleased » du CHANGELOG `main` d'`a2ui_flutter`, lue le 2026-12-04)
- **Cassant** : passage de `package:flutter/material.dart` au paquet découplé `material_ui` (`^1.0.0`) ; l'app suit le guide Flutter « Material UI » ou enveloppe ses sous-arbres dans `MaterialUiCompatibilityBridge`.
- **Cassant** : un `Text` hors `A2uiMarkdown` rend un Markdown simple (italique, gras, code, puces) au lieu d'ôter les marqueurs.
- `Image` rend les URL `data:image/*`.

⚠️ Pièges
- `genui` 0.10.4 exige `a2ui_core ^0.1.0` : impossible de monter `a2ui_core` sans retirer `genui` de tout le workspace pub dans le même commit.
- `a2ui_flutter` ne ré-exporte pas `a2ui_core` (`lib/a2ui_flutter.dart` n'exporte que ses propres fichiers) : déclarer les deux en `dependencies`.
- Épingler la version exacte : chaque mineure peut casser l'API (opinion fondée sur le CHANGELOG).
- La version suivante d'`a2ui_flutter` demandera la migration `material_ui` côté app : monter Flutter d'abord.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- Alpha (« likely to change »), éditeur `labs.flutter.dev` ; dépendait de `genai_primitives`, `audioplayers`, `url_launcher`, `flutter_markdown_plus`.
- Linux desktop : `audioplayers_linux` exigeait les en-têtes GStreamer (`libgstreamer1.0-dev`, `libgstreamer-plugins-base1.0-dev`), observé le 2026-10-29 ; `a2ui_flutter` 0.6.0 ne dépend plus d'`audioplayers` ni d'`url_launcher`.
- API et ruptures : [genui-migration-0-10].
