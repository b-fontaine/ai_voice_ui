---
id: ma-backend-sdk-landscape
title: SDK backend par langage — matrice (versions relevées le 2026-12-04)
tags: [multi-agent, backend, sdk, versions, rust, gpt-live, mcp, a2a, a2ui]
status: verified
updated: 2026-12-04
sources: [https://github.com/openai/openai-go/releases, https://proxy.golang.org/google.golang.org/genai/@latest, https://proxy.golang.org/google.golang.org/adk/v2/@latest, https://proxy.golang.org/go.temporal.io/sdk/@latest, https://pypi.org/pypi/a2a-sdk/json, https://pypi.org/pypi/google-genai/json, https://pypi.org/pypi/google-adk/json, https://pypi.org/pypi/openai-agents/json, https://pypi.org/pypi/temporalio/json, https://pypi.org/pypi/a2ui-agent-sdk/json, https://registry.npmjs.org/@a2ui/agent, https://registry.npmjs.org/@google/genai, https://pub.dev/api/packages/a2ui_agent, https://crates.io/crates/rmcp, https://github.com/openai/openai-go/tree/main/live, https://crates.io/crates/oai-rt-rs, https://pypi.org/pypi/openai/json, https://registry.npmjs.org/openai, https://pub.dev/packages/openai_dart, https://github.com/a2ui-project/a2ui, https://developers.openai.com/api/docs/guides/live-delegation]
links: [ma-openai-go-v4-migration, genui-overview, genui-a2ui-v1-rc, ma-backend-sdk-go, ma-backend-sdk-rust, ma-backend-sdk-python, ma-backend-sdk-typescript, ma-backend-sdk-dart, ma-backend-stack-options, rt-gpt-live-sideband, rt-ephemeral-keys]
---
# Matrice des SDK backend (dernières versions publiées au 2026-12-04)

Versions relevées le 2026-12-04 sur les registres (proxy Go, PyPI, npm, pub.dev, crates.io). Les qualificatifs (officiel, communautaire, expérimental) datent de l'inspection du code du 2026-10-27, sauf mention.

| Brique | Go | Python | TypeScript | Dart | Rust |
|---|---|---|---|---|---|
| GPT-Live : création + sideband | openai-go v4.2.0 (officiel) | openai 3.63.0 (officiel) | openai 7.69.0 (officiel) | openai_dart 13.0.0 (communautaire) | **aucun officiel** ; oai-rt-rs 0.6.0 (communautaire) |
| Gemini : jetons éphémères | genai v1.80.0 (expérimental, revu le 2026-12-04) | google-genai 3.7.0 | @google/genai 3.7.0 | googleai_dart 14.0.0 (communautaire) | **aucun** (REST à la main) |
| MCP 2026-07-28 | go-sdk v1.9.0 | mcp 2.3.0 | @modelcontextprotocol/client 2.4.0 | mcp_dart 2.4.5 (auto-déclaré) | rmcp 3.12.1 |
| A2A v1.0 | a2a-go/v2 v2.9.0 | a2a-sdk 1.4.0 | @a2a-js/sdk 1.3.0 | **aucun** (a2a 4.3.1 = v0.3) | a2a-lf 0.4.3 (officiel, 0.x) |
| A2UI côté agent | **aucun SDK** officiel | a2ui-agent-sdk 0.13.0 | @a2ui/agent 0.3.0 | a2ui_agent 0.6.0 (labs.flutter.dev) | **aucun SDK** |
| Framework d'agents | ADK Go v2.9.0 | google-adk 2.16.0 | @openai/agents 0.23.1 | aucun | rig-core 0.47.2 (communautaire) |
| Temporal | sdk-go v1.52.0 | temporalio 1.37.0 | @temporalio/client 1.27.0 | **aucun SDK** | temporalio-sdk 1.3.0 (GA) |

Détails, pièges et URLs : [[ma-backend-sdk-go]], [[ma-openai-go-v4-migration]], [[ma-backend-sdk-python]], [[ma-backend-sdk-typescript]], [[ma-backend-sdk-dart]], [[ma-backend-sdk-rust]].

**Faits transverses (API, pas SDK) :**
- GPT-Live n'a pas de client secret : `resources/live` des SDK ne contient ni `client_secret` ni `ephemeral`. Le relais SDP serveur est obligatoire ([[rt-ephemeral-keys]]).
- `session.delegation.created` ne contient pas l'énoncé de l'utilisateur : il faut tamponner `input_transcript.delta` / `output_transcript.delta` ([[rt-gpt-live-sideband]]).
- `thinking.append` / `commentary.append` : 500 tokens maximum par envoi. Tout envoi annule **tous** les accusés automatiques en attente de la session, y compris ceux d'autres délégations.
- Interrompre la voix n'annule pas le travail backend : confirmer l'annulation avant de l'annoncer.
- Les SDK openai (Python, Go) exposent un **troisième mode de délégation `decisions`** (`target: client | responses | decisions`).
- Modèles Live : openai-go v4.2.0, openai 3.63.0 (Python) et openai 7.69.0 (TS) connaissent `gpt-live-1` et `gpt-live-1.1` (constantes relevées dans le code le 2026-12-04).
- Aucun framework haut niveau ne gère la délégation `client` : `openai-agents` 0.26.2 (Python) ne connaît toujours que `/v1/realtime` (code relu le 2026-12-04) ; `@openai/agents` 0.23.1 et Pydantic AI : non vérifié le 2026-12-04 (constat du 2026-10-27 sur JS 0.21 et Pydantic AI 2.62, qui refusait `client`).
- A2UI : état de la spécification v1.0 et des paquets Dart (`genui` arrêté, `a2ui_core` / `a2ui_flutter` / `a2ui_agent`) dans [[genui-a2ui-v1-rc]] et [[genui-overview]].
- MCP 2026-07-28 en HTTP n'est négocié que si le **serveur** est sans état (go-sdk : `StreamableHTTPOptions.Stateless = true`) ; sinon repli en 2025-11-25 (constat du 2026-10-27).

⚠️ Pièges
- Ces SDK sortent plusieurs versions par semaine (openai-go : v3.83 → v3.88 en 6 jours ; v3.111.0 → v4.2.0 en 3 jours). Épingler et re-vérifier avant tout usage.
