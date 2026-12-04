---
id: genui-a2ui-overview
title: A2UI — protocole Agent-to-UI (statut déc. 2026)
tags: [a2ui, protocol, versions]
status: verified
updated: 2026-12-04
sources: [https://a2ui.org/specification/versions.json, https://github.com/a2ui-project/a2ui/blob/main/specification/versions.json, https://a2ui.org/specification/v1.0-a2ui/, https://github.com/a2ui-project/a2ui/blob/main/README.md, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/docs/a2ui_protocol.md, https://github.com/a2ui-project/a2ui/blob/main/docs/site/src/content/docs/concepts/catalogs.mdx, https://pub.dev/packages/a2ui_core/versions/0.10.0]
links: [genui-a2ui-messages, genui-a2ui-v1-rc, genui-a2ui-v09-to-v10, genui-a2ui-client-messages, genui-a2ui-security, genui-a2ui-transports, genui-overview, genui-migration-to-a2ui-packages, proto-a2ui-pointer, proto-protocol-map]
---
# A2UI : l'agent envoie une description JSON déclarative, le renderer la rend avec ses propres widgets

A2UI (Agent-to-User Interface) est un projet open source sous licence Apache 2.0 : un protocole de streaming d'UI, des renderers natifs (web, mobile, Flutter) et des SDK d'agent. Le dépôt `github.com/google/A2UI` redirige vers `github.com/a2ui-project/a2ui` (relevé le 2026-12-04). L'agent décrit l'**intention** d'UI ; chaque renderer la rend avec ses widgets natifs, sans HTML, CSS ni script venant de l'agent.

## Statut des versions (`specification/versions.json`, relu le 2026-12-04)

| Version | Statut | Valeur `version` sur le fil |
|---|---|---|
| **v1.0** | **current** | `"1.0"` (sans `v`) |
| v0.9.1 | previous | `"v0.9"` ou `"v0.9.1"` (schémas v0.9.1) |
| v0.9 | previous | `"v0.9"` |
| v0.8 | deprecated | — |

`versions.json` est la source unique du statut ; le README renvoie vers la spécification v1.0. Changements de v0.9 à v1.0 : [genui-a2ui-v1-rc] (vue d'ensemble), [genui-a2ui-v09-to-v10] (réécrire les messages).

## Principes (spécification v1.0)
- **Liste plate de composants** reliés par id (liste d'adjacence) : simple à générer pour un LLM, propice au rendu progressif ; le composant `root` est l'enfant du conteneur implicite `Surface`.
- **Séparation structure / données :** `updateComponents` décrit l'arbre, `updateDataModel` les valeurs ; en v1.0, `createSurface` peut porter les deux d'un coup.
- **Agnostique du transport :** AG-UI, A2A, MCP, SSE + JSON-RPC, WebSocket, REST ([genui-a2ui-transports]).
- **Catalogue négocié :** l'agent n'emploie que des composants et fonctions d'un catalogue annoncé par le renderer ([genui-a2ui-security]).
- Vocabulaire v1.0 : **agent** et **renderer** remplacent « serveur » et « client » (fichiers `agent_to_renderer.json`, `renderer_to_agent.json`).

## Côté Flutter (2026-12-04)
- `a2ui_core` 0.10.0 lit `"v0.9"`, `"v0.9.1"` et `"1.0"` et refuse toute autre valeur ou une enveloppe sans `version` (`lib/src/primitives/protocol_version.dart`) ; un même `MessageProcessor` route chaque message selon sa version ([genui-migration-to-a2ui-packages], [genui-overview]).
- `genui` 0.10.4 (arrêté) ne parlait que v0.9, via `a2ui_core` 0.1.x qui refusait `"v0.9.1"` : forcer `"v0.9"` côté agent tant qu'il reste dans le code (historique).

⚠️ Pièges
- A2UI ne remplace ni A2A ni MCP : c'est le format de la charge utile UI qu'ils transportent.
- v0.9 et v1.0 ne se mélangent pas dans une surface : un catalogue sert une seule version ([genui-a2ui-v09-to-v10]).
