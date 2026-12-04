---
id: genui-a2ui-transports
title: Transports A2UI — A2A, AG-UI, MCP, SSE, WebSocket
tags: [a2ui, a2a, ag-ui, mcp, transport]
status: verified
updated: 2026-12-04
sources: [https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/docs/a2ui_protocol.md, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/extensions/a2a/docs/a2ui_extension_specification.md, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/docs/a2ui_extension_specification.md, https://pub.dev/packages/a2ui_agent/versions/0.6.0]
links: [genui-a2a-connector, genui-a2ui-overview, genui-a2ui-client-messages, genui-custom-llm-adapter, proto-agui-overview, proto-a2a-overview, proto-mcp-extensions]
---
# A2UI ne fixe pas de transport, mais impose un contrat

Contrat de transport (spécifications v0.9.1 et v1.0, identique, relu le 2026-12-04) :
1. **Livraison fiable et ordonnée.**
2. **Délimitation des messages :** lignes JSONL, frames WebSocket, événements SSE.
3. **Support de métadonnées :** capacités et `sendDataModel`.
4. **Canal retour (optionnel)** pour les `action`.

Bindings décrits :
- **AG-UI** : présenté en v1.0 comme le binding standard pour l'interaction agent-utilisateur (intégrations prêtes avec de nombreux frameworks, état partagé à faible latence).
- **A2A** : extension A2A (`https://a2ui.org/a2a-extension/a2ui/v0.9`, puis `.../v1.0`) ; `DataPart` de type `application/a2ui+json` dont `data` est un **tableau** de messages A2UI, traités dans l'ordre et sans transaction. Capacités et data model vont dans `message.metadata` ([genui-a2ui-client-messages]). Une session A2UI correspond en général à un `contextId` A2A (v0.9.1).
- **MCP** : appels d'outil, sorties d'outil ou abonnements à des ressources.
- **SSE + JSON-RPC**, **WebSocket**, **REST** (sans streaming).

Côté Dart (relevé le 2026-12-04) : `genui_a2a` (arrêté, historique) implémentait le binding A2A ; aucun paquet `a2ui_*` n'en fournit. `a2ui_agent` 0.6.0 lit les clés de capacités (`a2uiClientCapabilities`, `a2uiRendererCapabilities`) et analyse la sortie d'un modèle (remplace `A2uiTransportAdapter` de `genui`) ; le transport reste à l'application.

⚠️ Pièges
- La section « A2A binding » du protocole v0.9.1 dit « un envelope = une Part », l'extension A2A (v0.9 à v1.0) impose un tableau dans `DataPart.data` : suivre l'extension, plus précise.
- Pour un agent vocal, le canal de données de la session temps réel (WebRTC ou WebSocket) ne doit **pas** transporter l'A2UI : passer par un canal séparé, vers l'agent GenUI (opinion).
