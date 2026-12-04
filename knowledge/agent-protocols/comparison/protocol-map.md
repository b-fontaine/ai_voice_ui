---
id: proto-protocol-map
title: Quel protocole pour quoi — MCP, A2A, AG-UI, A2UI, RTC
tags: [comparison, mcp, a2a, ag-ui, a2ui, webrtc, architecture]
status: verified
updated: 2026-12-04
sources: [https://a2a-protocol.org/latest/, https://github.com/a2aproject/A2A/releases, https://docs.ag-ui.com/agentic-protocols, https://github.com/ag-ui-protocol/ag-ui/releases/tag/release/2026-09-17, https://www.copilotkit.ai/blog/ag-ui-and-a2ui-explained-how-the-emerging-agentic-stack-fits-together, https://a2ui.org/specification/versions.json, https://modelcontextprotocol.io/specification/versioning, https://pub.dev/api/packages/mcp_dart, https://pub.dev/api/packages/a2a, https://pub.dev/api/packages/ag_ui, https://pub.dev/api/packages/a2ui_flutter, https://pub.dev/api/packages/flutter_webrtc]
links: [proto-mcp-overview, proto-a2a-overview, proto-agui-overview, proto-a2ui-pointer, proto-rtc-transport-choice, proto-stack-recommendation, genui-overview, ma-package-versions]
---
# Carte des protocoles : chacun sa frontière

Ces protocoles sont **complémentaires, pas concurrents**. C'est ce qu'affirment explicitement le site A2A (à propos de MCP) et la doc AG-UI (à propos de MCP, A2A et A2UI).

| Protocole | Frontière | Nature | Transport | État au 2026-12-04 | Dart (pub.dev, 2026-12-04) |
|---|---|---|---|---|---|
| **MCP** | agent ↔ outils et contexte | JSON-RPC, tools, resources, prompts | stdio, Streamable HTTP (SSE) | révision `2026-07-28` (courante) | `mcp_dart` 2.4.5 ; `dart_mcp` 0.6.0-beta.0 |
| **A2A** | agent ↔ agent (opaques) | tasks, messages, artifacts | JSON-RPC, gRPC, REST + SSE et webhooks | v1.0.1 (release 2026-05-28) | `a2a` 4.3.1 (v0.3 seulement) |
| **AG-UI** | agent ↔ app utilisateur (runtime) | flux d'événements typés | HTTP/SSE (WebSocket possible) | 1.0 (SDK TS/Python, 2026-09-17) | `ag_ui` 0.3.0 (communautaire, pré-1.0) |
| **A2UI** | contenu de l'UI | JSON déclaratif et catalogue | n'importe lequel (A2A, AG-UI, texte) | v1.0 courante, v0.9.x précédentes | `a2ui_core` 0.10.0 + `a2ui_flutter` 0.6.0 (`genui` arrêté) |
| **WebRTC** | média temps réel | audio/vidéo + DataChannel | UDP (SRTP) | standard | `flutter_webrtc` 1.7.0 |

Détails et sources par protocole : [proto-mcp-overview], [proto-a2a-overview], [proto-agui-overview], [proto-a2ui-pointer] ; versions de paquets : [ma-package-versions].

## Formules mnémotechniques
- MCP : **ce que l'agent peut faire**.
- A2A : **à qui il peut déléguer**.
- AG-UI : **comment il parle à l'app**.
- A2UI : **ce qu'il affiche**.
- WebRTC : **comment la voix circule**.

## Exemple concret
L'utilisateur parle, et l'audio part en WebRTC vers GPT-Live. Le modèle appelle un tool. L'orchestrateur résout ce tool via **MCP** (serveur métier), ou le délègue via **A2A** à un agent spécialisé. Le résultat revient en Artifact qui contient de l'**A2UI**. Ce payload est poussé à l'app, en AG-UI ou en direct, puis rendu par `a2ui_flutter` ([genui-overview]).

⚠️ **Pièges**
- Ne pas utiliser A2A pour appeler un simple outil, ni MCP pour coordonner des agents autonomes. Ce sont des couplages et des sémantiques de task différents.
