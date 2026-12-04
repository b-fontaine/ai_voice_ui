---
id: proto-a2ui-pointer
title: A2UI — format d'UI déclaratif (renvoi vers genui-*)
tags: [a2ui, ui, protocol, versions]
status: verified
updated: 2026-12-04
sources: [https://a2ui.org/, https://a2ui.org/specification/versions.json, https://pub.dev/api/packages/genui, https://pub.dev/api/packages/genui_a2a, https://pub.dev/api/packages/a2ui_core, https://pub.dev/api/packages/a2ui_flutter]
links: [proto-agui-overview, proto-a2a-message-parts-artifacts, proto-mcp-extensions, proj-avw-genui-bridge, proto-protocol-map, genui-overview, genui-a2ui-overview, genui-a2ui-v1-rc, genui-a2ui-v09-to-v10, genui-a2ui-messages, genui-a2ui-transports, genui-a2a-connector, genui-a2ui-security]
---
# A2UI dans la carte des protocoles

A2UI (Agent-to-UI) est un **format** et non un transport. L'agent envoie du **JSON déclaratif**, et non du code exécutable, qui décrit des surfaces construites **uniquement à partir d'un catalogue de composants approuvé par le client**. Le rendu est natif : Flutter, Lit, Angular…

## Résumé (relu le 2026-12-04)
- Créé par Google, avec des contributions de CopilotKit. Licence Apache 2.0.
- Versions (`a2ui.org/specification/versions.json`) : **v1.0 `current`**, v0.9.1 et v0.9 `previous`, v0.8 `deprecated`. Changements de v1.0 : [genui-a2ui-v1-rc] ; réécrire un émetteur v0.9 : [genui-a2ui-v09-to-v10].
- Flutter : `genui` est arrêté sur pub.dev (remplacé par `a2ui_flutter`) ; le rendu passe par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0, qui lisent v0.9 et v1.0 ([genui-overview]).
- Il peut circuler sur plusieurs transports ([genui-a2ui-transports]) :
  - **A2A** : Part `data` dans un Message ou un Artifact, avec l'extension A2UI de A2A. `genui_a2a`, qui le faisait en A2A v0.3, est arrêté sans remplaçant ([genui-a2a-connector]).
  - **AG-UI** : payload de génération d'UI.
  - **MCP** : sorties d'outil ou abonnements à des ressources.
  - Texte LLM direct, analysé par l'application (`a2ui_agent` côté Dart).

## Où lire la suite
- **genui-overview**, **genui-a2ui-overview**, **genui-a2ui-messages** (fil v0.9), **genui-a2ui-v1-rc** (v1.0) : paquets Dart, messages, catalogues et pièges.
- **proj-avw-genui-bridge** : pattern existant, l'outil vocal `show_screen` qui pilote un agent d'UI générative.

## Pourquoi A2UI plutôt que MCP Apps pour Flutter (opinion)
- Rendu natif et cohérent avec le design system.
- Aucune exécution de code distant.
- Fonctionne sur mobile et desktop sans WebView.

⚠️ **Pièges**
- La garantie « pas d'injection d'UI » est affirmée par le projet A2UI lui-même : il reste à valider les données liées (data model) côté app ([genui-a2ui-security]).
- Les paquets `a2ui_*` sont en 0.x et cassent souvent d'une mineure à l'autre ([genui-overview]).
