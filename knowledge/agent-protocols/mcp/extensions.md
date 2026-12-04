---
id: proto-mcp-extensions
title: MCP — extensions Tasks et MCP Apps
tags: [mcp, extensions, task, mcp-apps, ui]
status: verified
updated: 2026-12-04
sources: [https://modelcontextprotocol.io/extensions/overview, https://modelcontextprotocol.io/specification/2026-07-28/changelog, https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning, https://modelcontextprotocol.io/extensions/apps/overview]
links: [proto-mcp-overview, proto-a2ui-pointer, proto-agui-overview, genui-a2ui-transports, genui-overview]
---
# Extensions MCP officielles utiles pour un orchestrateur voix

Les extensions sont **opt-in** et négociées via le champ `extensions` des capacités : côté client dans `_meta` de chaque requête, côté serveur dans le résultat de `server/discover` (en 2025-11-25, dans `initialize`). Identifiant `{préfixe}/{nom}`, préfixe `io.modelcontextprotocol` pour les officielles.

Étapes (page « Extensions », relue le 2026-12-04) : Experimental → Beta → Stable ou intégration au cœur. **Stable** : MCP Apps (`io.modelcontextprotocol/ui`), OAuth Client Credentials, Enterprise-Managed Authorization. **Beta** : Tasks (vers le cœur), Skills over MCP, Server Cards, Events.

## Tasks (`io.modelcontextprotocol/tasks`, Beta)
- Gère les opérations longues : handle durable, polling via `tasks/get`, saisie en cours de route via `tasks/update`.
- `tasks/result` (bloquant) et `tasks/list` ont été supprimés lors du passage en extension.
- Le serveur peut renvoyer un handle de task sans opt-in préalable de la requête.
- Usage type : une génération de document ou une recherche lente, sans bloquer l'agent vocal.

## MCP Apps (`io.modelcontextprotocol/ui`, Stable)
- Le client annonce `mimeTypes: ["text/html;profile=mcp-app"]`.
- Un tool déclare `_meta.ui.resourceUri`, qui pointe vers une resource `ui://` : une **page HTML** rendue par le host dans une **iframe sandboxée**.
- La communication passe par postMessage, dans un dialecte JSON-RPC (`ui/initialize`, `tools/call`…).
- Hosts compatibles : Claude, VS Code Copilot, M365 Copilot, Goose, etc. (relevé du 2026-10-28, non vérifié le 2026-12-04).

## MCP Apps et A2UI (opinion)
- **MCP Apps** livre du **HTML/JS exécutable**, isolé par la sandbox. Il suppose un host web ou webview.
- **A2UI** livre du **JSON déclaratif**, limité à un catalogue de widgets natifs. C'est le format adapté à Flutter natif, via `a2ui_flutter` ([genui-overview], proto-a2ui-pointer) ; MCP fait partie des transports d'A2UI ([genui-a2ui-transports]).
- Pour une app Flutter native, A2UI est donc préférable. MCP Apps n'aurait de sens qu'au travers d'une WebView, au prix de la cohérence visuelle et de la sécurité.

⚠️ **Pièges**
- Le support des extensions varie selon le client. Il faut vérifier ce qui a été négocié avant de les utiliser.
