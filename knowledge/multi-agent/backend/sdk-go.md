---
id: ma-backend-sdk-go
title: SDK Go pour l'orchestrateur — faits vérifiés (2026-10-27, revus le 2026-12-04)
tags: [backend, go, sdk, gpt-live, gemini, mcp, a2a, a2ui, temporal]
status: verified
updated: 2026-12-04
sources: [https://github.com/openai/openai-go/releases/tag/v4.0.0, https://github.com/openai/openai-go/blob/v4.2.0/live/api.md, https://github.com/openai/openai-go/blob/main/live/api.md, https://github.com/openai/openai-go/blob/main/live/live_sideband_websocket.go, https://github.com/openai/openai-go/releases, https://github.com/googleapis/go-genai/blob/main/tokens.go, https://github.com/modelcontextprotocol/go-sdk/releases, https://github.com/modelcontextprotocol/go-sdk/releases/tag/v1.9.0, https://proxy.golang.org/github.com/modelcontextprotocol/go-sdk/@v/list, https://proxy.golang.org/google.golang.org/adk/v2/@v/v2.9.0.mod, https://proxy.golang.org/google.golang.org/genai/@latest, https://proxy.golang.org/go.temporal.io/sdk/@latest, https://github.com/a2aproject/a2a-go, https://github.com/a2aproject/a2a-go/releases/tag/v2.9.0, https://go.dev/doc/devel/release, https://github.com/google/adk-go/blob/main/go.mod, https://github.com/temporalio/ai-integrations/tree/main/go/googleadk, https://github.com/temporalio/sdk-go/releases, https://github.com/firebase/genkit/tree/main/go/plugins/a2ui/exp, https://github.com/google/jsonschema-go]
links: [ma-openai-go-v4-migration, ma-openai-responses-structured-request, proto-a2a-go-v03-compat, proto-a2a-go-v2-9-changes, ma-backend-sdk-landscape, ma-backend-stack-recommendation, rt-gpt-live-sideband, rt-gpt-live-delegation, rt-gpt-live-webrtc-session, rt-gemini-ephemeral-tokens, proto-mcp-overview, proto-a2a-overview]
---
# Écosystème Go (vérifié dans le code le 2026-10-27, versions revues le 2026-12-04)

**GPT-Live — `github.com/openai/openai-go/v4` (v4.2.0 le 2026-12-04, `go 1.26.0` ; dernière v3 : v3.111.0 du 2026-12-01)**. Surface ci-dessous relue dans le code de v4.2.0 ; montée v3 → v4 (imports, HTTPS exigé, types de délégation et Decisions) : [[ma-openai-go-v4-migration]]. Constantes de modèle `gpt-live-1` et `gpt-live-1.1`.
- `client.Live.New(ctx, live.LiveNewParams{Session, Transport})` : POST `live/sessions`, Bearer ; la réponse porte `Session.ID` et `Transport.Sdp`. Vérifié en vrai : le SDK suffit pour un relais SDP, sans POST brut ([[rt-gpt-live-webrtc-session]]).
- `client.Live.Sessions` : `Accept`, `Fork`, `Hangup`, `Refer`, `Reject`, `DownloadRecording`.
- `live.SidebandService.Connect(ctx, sessionID, opts)` : GET `live/sessions/{id}/attach` ; `Send`, `Recv`, `SendRaw`, `RecvRaw`, `Close`, `Reconnect`, `Abort`.
- Événements typés : `session.delegation.created`, `commentary.append(ed)`, `thinking.append(ed)`, `instructions.append`, `input/output_transcript.delta`, `input_audio.mute`, `close/closed`. `ClientDelegation.AcknowledgementDelayMs` existe. Trois modes de délégation (`client`, `responses`, `decisions`) et événements `decision.*`, `info`, `response.event` ([[rt-gpt-live-delegation]]).
- Historique v3 : commit « add delegation controls » le 2026-10-23 (v3.86, `Instructions` des Decisions en union typée) ; essais réels avec v3.90.0 le 2026-10-29.

**Gemini — `google.golang.org/genai` v1.80.0 (2026-12-02, `go 1.25.0` ; v1.76.0 au 2026-10-22)** : `client.AuthTokens.Create(ctx, *CreateAuthTokenConfig)` (`Uses`, `LiveConnectConstraints`), qui journalise encore en v1.80.0 « ephemeral tokens implementation is experimental ». Exemple `examples/live_with_ephemeral_token/`.

**MCP — `modelcontextprotocol/go-sdk` v1.9.0** (proxy Go : 2026-11-17 ; release GitHub : 2026-11-30, `go 1.25.0`) : 2026-07-28 reste la révision la plus récente négociée (complète depuis v1.7.0 : `server/discover`, `input_required`, repli `initialize`). v1.9.0 : redirections HTTP limitées à la même origine, `StreamKeepAlive`, notifications par session, nombres de `StructuredContent` en `json.Number` ; chaque changement est réversible par un drapeau `MCPGODEBUG` (retirés en v1.11.0). `ClientCredentialsHandler` depuis v1.6.0 ; OAuth client marqué expérimental.

**A2A — `github.com/a2aproject/a2a-go/v2` v2.9.0 (2026-11-17, `go 1.26.0` ; v2.7.0 au 2026-10-21)** : spec v1.0, bindings gRPC / REST / JSON-RPC, compat v0.3 via `a2acompat/a2av0` (vérifié le 2026-10-29 en v2.7.0 face à `genui_a2a` : [[proto-a2a-go-v03-compat]]). 2.8.0 et 2.9.0 changent le comportement du client (erreur HTTP sans corps → `*a2a.Error`, type d'événement de flux inconnu ignoré) : [[proto-a2a-go-v2-9-changes]]. Par MVS, 2.9.0 monte `x/mod` ≥ v0.41.0, `x/sync` ≥ v0.23.0, `x/net` ≥ v0.60.0, `x/sys` ≥ v0.48.0, `x/text` ≥ v0.42.0.

**ADK Go — `google.golang.org/adk/v2` v2.9.0 (2026-12-01, `go 1.26.10`)** : `openaimodel`, `RunLive`, mcptoolset, `server/adka2a/v2` (relevés en v2.6.0). Le go.mod de v2.9.0 tire `openai-go/v3` **v3.99.0**, otel **v1.47.0**, go-sdk v1.8.0, a2a-go v0.3.15 **et** v2.8.0.

**Temporal** : sdk-go v1.52.0 (2026-11-24 ; v1.50.0 au 2026-10-15). `go.temporal.io/googleadk` (`go 1.26.6`, otel v1.45) : chaque tour LLM devient une Activity, `NewMCPToolset` ; remplace `sdk/contrib/googleadk`.

**A2UI** : pas de SDK Go dans `a2ui-project/a2ui`, mais les JSON Schemas `specification/v0_9`, `v0_9_1`, `v1_0` et `conformance/` sont publiés. Genkit Go `plugins/a2ui/exp` : preview, `ValidateStrict|Warn|Off` = contrôle de structure, pas d'assainissement (les URL d'`Image` passent), versions v0.9 et v0.9.1 seulement. `google/jsonschema-go` v0.4.3 valide du JSON contre un schéma.

**Toolchain** : Go **1.27.4** (2026-11-10, correctifs de sécurité cgo, commande `go`, compilateur, éditeur de liens, `net/http`), revérifié le 2026-12-04 avec openai-go, a2a-go 2.9.0 et les images `golang:1.27.4`.

⚠️ Pièges
- Planchers réels : **Go ≥ 1.26.10** et **OTel ≥ v1.47** dès qu'on importe adk/v2.
- ADK Go tire `openai-go/v3` : avec `/v4`, deux modules distincts coexistent (types non interchangeables). En v3, MVS : épingler ≥ v3.86 pour les contrôles de délégation.
- **Sideband : un seul envoi à la fois.** `SidebandConnection.Send*` renvoie `pending send limit exceeded` si deux envois se chevauchent : sérialiser les envois par un mutex (vérifié le 2026-10-29, `v3.90.0` ; erreur `websocket.ErrPendingLimit` toujours présente en v4.2.0) ; l'acquittement `…appended` se lit dans la boucle de réception.
- Dates divergentes entre fact-checks sur l'arrivée du sideband typé (2026-09-10 #912 ou 2026-10-17 #1088) : traiter le package `live` comme jeune.
- **Images Docker : épingler `golang:<version>@sha256:<digest d'index>`** (multi-architecture, relevé par `docker buildx imagetools inspect`). Un tag de patch peut être reconstruit : le digest épinglé de `golang:1.27.3` n'apparaissait plus dans l'index du tag au 2026-12-04 ; l'épinglage par digest protège de ce changement silencieux. Monter `go.mod` et les `Dockerfile` dans le même commit.
