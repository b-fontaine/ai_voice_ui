---
id: proto-mcp-dart-sdks
title: MCP en Dart/Flutter — mcp_dart vs dart_mcp
tags: [mcp, dart, flutter, sdk, pub.dev]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/api/packages/mcp_dart, https://pub.dev/packages/mcp_dart/versions/2.4.5, https://pub.dev/packages/mcp_dart/changelog, https://pub.dev/api/packages/dart_mcp, https://pub.dev/packages/dart_mcp/versions/0.6.0-beta.0, https://pub.dev/packages/dart_mcp/versions/0.5.2]
links: [ma-where-to-run-agents, proto-mcp-transports, proto-mcp-deprecations, proto-mcp-overview, proto-stack-recommendation, ma-package-versions]
---
# Deux SDK MCP Dart : `mcp_dart` complet, `dart_mcp` qui rattrape en bêta

Relevé le 2026-12-04 sur l'API pub.dev et dans les archives publiées (README, CHANGELOG, code).

| | `mcp_dart` 2.4.5 (2026-12-03) | `dart_mcp` 0.5.2 (2026-06-29) | `dart_mcp` 0.6.0-beta.0 (2026-11-18) |
|---|---|---|---|
| Éditeur | leehack.com (communautaire) | labs.dart.dev (équipe Dart) | idem |
| Statut | actif ; 2.4.4 et 2.4.5 = correctifs (base64 volumineux, gabarits d'URI) | « still experimental » | pré-version, très cassante |
| Révisions | **2026-07-28** + repli jusqu'à 2024-10-07 ; profils `stable` (dual-era), `legacy`, `require2026` | jusqu'à 2025-11-25 | **2026-07-28** ajoutée ; stdio négocie encore jusqu'à 2025-11-25 |
| Transports | stdio, **Streamable HTTP**, IO stream, custom | stdio seulement | stdio + **Streamable HTTP** (2026-07-28 seulement, sans repli) |
| MRTR / elicitation | oui, selon l'ère négociée | elicitation par requête serveur | `InputRequiredResult` ; `elicit`, `listRoots`, `createMessage` retirés (shim avant 2026-07-28) |
| OAuth | hooks client PKCE, callbacks serveur | non | non (« not supported at this time ») |
| Extensions | Tasks expérimental (hors conformité), aides MCP Apps | — | négociation générique |
| Plateformes | toutes, web compris | toutes, web compris | toutes, web compris |

`mcp_dart` revendique la conformité à la suite officielle (alpha.11) pour 2025-11-25 et 2026-07-28, client et serveur, dont les 25 scénarios d'autorisation 2026.

## Choix (opinion)
- Pour une **app Flutter cliente** d'un serveur MCP distant, prendre `mcp_dart`. ⚠️ Si les clients MCP vivent dans un orchestrateur backend (placement recommandé : [[ma-where-to-run-agents]]), un SDK Dart n'a de sens que si cet orchestrateur est écrit en Dart.
- `dart_mcp` 0.5.2 reste adapté à l'outillage Dart (serveur MCP local en stdio, par exemple pour un IDE). La 0.6.0 le rapprochera de `mcp_dart` ; attendre la version stable.
- Alternative : laisser l'app ignorer MCP. C'est alors l'orchestrateur backend qui consomme MCP, et l'app ne parle qu'à l'orchestrateur.

⚠️ **Pièges**
- La conformité de `mcp_dart` est une auto-déclaration du README : à valider par ses propres tests.
- `dart_mcp` 0.6.0-beta.0 casse l'API : canaux `StreamChannel<Map<String, Object?>>`, `initialize` déprécié au profit de `initializeAcrossVersions`, lots JSON-RPC refusés.
- Le code de `dart_mcp` 0.5.2 (`ProtocolVersion`) nomme la révision `2025-11-25` : la mention « 2025-11-05 » relevée sur sa page pub.dev le 2026-10-26 était une coquille.
