---
id: ma-openai-go-v4-migration
title: openai-go v3 → v4 — ce qui casse pour un backend Live + Responses (2026-12-04)
tags: [backend, go, sdk, openai, gpt-live, responses-api, migration, versions, security]
status: verified
updated: 2026-12-05
sources: [https://github.com/openai/openai-go/releases/tag/v4.0.0, https://github.com/openai/openai-go/blob/v4.0.0/docs/MIGRATION_4.0.0.md, https://github.com/openai/openai-go/blob/v4.2.0/README.md#local-http-development, https://pkg.go.dev/github.com/openai/openai-go/v4@v4.2.0/option, https://github.com/openai/openai-go/blob/v4.2.0/option/unsafe_http.go, https://github.com/openai/openai-go/blob/v4.2.0/internal/requestconfig/credential_transport.go, https://github.com/openai/openai-go/releases, https://proxy.golang.org/google.golang.org/adk/v2/@v/v2.9.0.mod]
links: [ma-backend-sdk-go, ma-openai-responses-structured-request, ma-openai-responses-structured-response, rt-gpt-live-delegation, rt-gpt-live-sideband]
---
# `openai-go` v4 : imports `/v4`, HTTPS exigé, types Live renommés

Relevé le 2026-12-04 sur les notes de version, le guide `docs/MIGRATION_4.0.0.md` (tag v4.0.0) et le code de v4.2.0 (archive du module, `go mod download`).

**Versions.** v4.0.0 (2026-12-02), v4.1.0 (2026-12-03, plafonds de dépense des clés projet), v4.2.0 (2026-12-04, profils d'organisation). Dernière v3 : v3.111.0 (2026-12-01). `go.mod` de v4 : `go 1.26.0`.

**Montée.** `go get github.com/openai/openai-go/v4@<version>`, `/v3` → `/v4` dans tous les imports (racine, `option`, `live`, `responses`…), `go mod tidy`. Seul `openai-go/v3/vertex` reste en `/v3`.

**HTTPS exigé pour toute requête authentifiée ; `127.0.0.1` n'est pas épargné par défaut.**
- Une base `http://` (y compris par `OPENAI_BASE_URL`) échoue avant l'envoi des identifiants, sans nouvel essai : `openai: authenticated requests require HTTPS; option.WithUnsafeAllowHTTP permits HTTP only for direct loopback development endpoints`.
- Exception à demander explicitement : `option.WithUnsafeAllowHTTP()`, limitée à `localhost` (casse ignorée) ou à une IP littérale de bouclage (`validateCredentialURL`, `internal/requestconfig/credential_transport.go`). Le README : « The exception never permits remote HTTP ».
- **HTTPS garde le client HTTP configuré** (« HTTPS keeps the configured HTTP client », `option/unsafe_http.go`) : `WithHTTPClient`, transport, proxy et `HTTPDoer` s'appliquent comme en v3. Seul le chemin **HTTP de bouclage** ouvert par l'exception passe par un transport direct dédié (`directLoopbackTransport`, choisi par `credentialTransport` pour une URL `http`), qui ignore proxys, transports, dialers et `HTTPDoer` personnalisés. Un test qui a besoin d'un transport maison passe donc en HTTPS (relu dans le code v4.2.0 le 2026-12-05).
- Le sideband WebSocket suit la même règle : les tests du SDK ouvrent leurs `httptest.Server` avec `WithUnsafeAllowHTTP` (`internal/websockettest`).

**Délégation Live `responses` : choix d'outil renommés, types requête et réponse séparés** (paquet `live`).
- `ResponsesDelegationConfigToolChoiceLiveFunctionToolChoiceParam` → `ResponsesDelegationConfigToolChoiceFunctionParam` (requête) / `ResponsesDelegationConfigToolChoiceFunction` (réponse) ; même schéma pour `Mcp` ; les variantes `ResponsesDelegationUpdateConfig…` n'existent qu'en requête.
- Champs d'union `Of…LiveFunctionToolChoiceParam` / `Of…LiveMcpToolChoiceParam` → `OfResponsesDelegationConfigToolChoiceFunction` / `…Mcp` ; accesseurs `As…` renommés de même.
- `Name` d'un choix MCP en requête devient `param.Opt[string]` (`openai.String("x")`, `param.Null[string]()` ou omis) ; `ServerLabel` reste requis.

**Decisions.** `live.DecisionItemCreateEventItemParam` → `live.DecisionItemCreateEventItemUnionParam`, une variante par item (messages par rôle, appels de fonction ou d'outil custom et leurs sorties). Instructions des questions Choice, Predicate et Score : `DecisionQuestionInstructionsUnionParam` (`OfString` / `OfParts`). Partie JSON : `DecisionQuestionInstructionPartInputJSON` remplace `shared.DecisionInputJSON`. Les nombres décodés deviennent `json.Number`.

**Responses.** Seule la sortie de compaction change de type : `[]responses.ResponseOutputItemUnion` → `[]responses.ResponseItemUnion` (messages d'entrée retenus). Le format `json_schema` (`ResponseFormatTextJSONSchemaConfigParam` : `Name`, `Schema`, `Strict param.Opt[bool]`) est inchangé dans le code de v4.2.0.

**Même code, autre JSON.** Un booléen facultatif non renseigné est omis (v3 envoyait parfois `false`) ; un objet requis vide est envoyé. Les options par appel l'emportent désormais sur les en-têtes typés (ordre inverse de v3).

**API retirées.** Assistants, Beta Threads (Messages, Runs, Run Steps), Videos (Sora) ; constantes `ChatModelGPT4VisionPreview`, `ChatModelGPT3_5Turbo0613`, `ChatModelGPT3_5Turbo16k0613`. Autres ruptures : clés brutes de webhook ≥ 24 octets, `MultiGrader` à entrées nommées, embeddings float ou base64, dépendance Azure Identity à gérer soi-même pour Entra ID.

**Inchangé (code v4.2.0).** `client.Live.New`, `Live.Sessions` (`Accept`, `DownloadRecording`, `Fork`, `Hangup`, `Refer`, `Reject`), `SidebandService.Connect`, `ClientDelegation.AcknowledgementDelayMs`, `websocket.ErrPendingLimit` (« pending send limit exceeded ») ; constantes de modèle `gpt-live-1` et `gpt-live-1.1`.

⚠️ Pièges
- Faux serveur `httptest` en `http://127.0.0.1` : sans `WithUnsafeAllowHTTP()` sur le client de test, toutes les requêtes échouent. Ne jamais passer cette option en production.
- ADK Go v2.9.0 (2026-12-01) tire encore `openai-go/v3` v3.99.0 : `/v3` et `/v4` sont deux modules distincts qui coexistent, avec des types non interchangeables.
