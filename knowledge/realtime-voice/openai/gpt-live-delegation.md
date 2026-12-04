---
id: rt-gpt-live-delegation
title: GPT-Live — délégation (responses, client, decisions) et tool calling
tags: [openai, gpt-live, tools, function-calling, delegation, orchestrator, multi-agent]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/live-delegation, https://developers.openai.com/api/docs/guides/live, https://developers.openai.com/api/docs/guides/live-conversations, https://developers.openai.com/api/docs/guides/live-prompting, https://developers.openai.com/api/docs/guides/decisions-voice, https://pkg.go.dev/github.com/openai/openai-go/v4@v4.2.0/live]
links: [rt-gpt-live-delegation-latency, rt-gpt-live-decisions, rt-gpt-live-lifecycle, rt-gpt-live-sideband, rt-gpt-live-session-config, rt-gpt-live-overview, rt-tool-calling-voice, ma-openai-go-v4-migration, ma-target-architecture, ma-filler-acknowledgements, ma-real-tool-results, ma-realtime-handoff-limits, proj-avw-risks, proj-avw-voice-runners]
---
# GPT-Live : délégation et outils (3 modes)

GPT-Live (`gpt-live-1.1`, et `gpt-live-1` jusqu'à son arrêt : [[rt-gpt-live-overview]]) gère la conversation parlée en full duplex mais n'appelle pas les outils lui-même : il **délègue** lookups, outils et tâches à un backend. `delegation.type` est fixé à la création ; en changer impose une nouvelle session. Omis ou `null` → `client`. Toujours le fixer explicitement.

| | `"responses"` | `"client"` | `"decisions"` |
|---|---|---|---|
| Backend | Modèle Responses géré par OpenAI | Votre agent / orchestrateur | API Decisions ([[rt-gpt-live-decisions]]) |
| Événement entrant | `session.delegation.created` (`target: "responses"`, `response_id`) puis `response.event` | `session.delegation.created` (`delegation.id`, `target: "client"`, `offset_ms`) **sans les mots de l'utilisateur** | `session.delegation.created` puis `decision.event` |

Relu le 2026-12-04 : le guide de délégation ne décrit que `client` et `responses` ; `decisions` a son propre guide. SDK Go : types de délégation renommés en v4 ([[ma-openai-go-v4-migration]]).

- **Quand le modèle délègue** : selon les `instructions` de session. Pour `gpt-live-1.1`, le guide Live prompting demande une section `Delegation policy` en langage clair (« Backend tools: », « Delegate to the backend when: », « Do not delegate when: ») ; pour `gpt-live-1`, la consigne s'écrit `Generate <|SpawnThinking|>`. Essai d'octobre sur `gpt-live-1` : sans consigne, il répond seul ([[rt-gpt-live-delegation-latency]]).
- **Frontend non fiable :** `session.client.data_channel` (`allowed_client_events` / `allowed_server_events`) restreint ce que le client WebRTC envoie ou reçoit (SDK v4.2.0 : « Trusted sideband connections are unaffected » ; absent des guides relus, non testé). Sans cela, le client reçoit aussi sur `oai-events` les événements de délégation.

## Mode `responses`
`delegation.responses` : `model` (requis), `instructions`, `tools`, `tool_choice` (`auto` | `required` | `none` | fonction nommée), `parallel_tool_calls`, `max_output_tokens` (≥ 16), `service_tier` (`auto`, `default`, `flex`, `priority`, selon modèle et projet), `reasoning`, `text`. Seule partie modifiable par `session.update`.
- Outils hébergés et appels MCP : exécutés côté OpenAI. **function, custom, computer, shell local, apply_patch** : exécutés par l'app. MCP : seulement `mcp_approval_request` → `mcp_approval_response` (relevé d'octobre, non vérifié le 2026-12-04).
- Modèles vus par une clé (`GET /v1/models`, 2026-10-29) : `gpt-live-1`, `gpt-5.6-luna|sol|terra`, `gpt-6-astra|luna|sol`, `gpt-6.1-sol`… La liste dépend du compte. Exemples des guides au 2026-12-04 : `gpt-6-luna`, `gpt-5.6-terra`.
- Événements dans une enveloppe `response.event` (`delegation_id` + `event` imbriqué : `response.created`, `response.output_item.done`, `response.completed`…).
```json
{"type":"response.item.create","item":{"type":"function_call_output","call_id":"call_123","output":"{...}"}}
{"type":"response.create"}
```
Sans `response.create`, le backend ne reprend pas. Résultat manquant → `tool_outputs_required` (ou `function_call_outputs_required`). Validation : `responses_validation_failed`. Doublons et types incohérents rejetés (relevé d'octobre, non vérifié le 2026-12-04).

## Mode `client` (orchestrateur maison)
- Contexte de la demande à reconstruire depuis `session.input_transcript.delta` / `session.output_transcript.delta`.
- Retour : `event_id`, `delegation_id`, `content` (chaîne, **≤ 500 tokens**) :
  - `session.commentary.append` : à dire (le modèle paraphrase) ;
  - `session.thinking.append` : contexte pour les réponses suivantes, non dit ;
  - `session.instructions.append` : consignes de la conversation (ex. arrêter de parler).
- `delegation_id` : celui de la délégation pour une tâche, ou `null` pour un contexte de session. Un id non nul doit correspondre à une délégation `client` connue ; il est refusé en mode `responses`, et `commentary.append` est rejeté tant qu'une fixture audio (`session.output_audio.fixture.play`) joue (SDK v4.2.0). Qu'un commentaire à `delegation_id` nul fasse parler le modèle hors délégation : non observé.
- Accusés `session.{thinking,commentary,instructions}.appended` avec `client_event_id` : ils confirment l'injection, pas la diction. Refus → `error` portant `client_event_id` ; un délai sans accusé ne prouve pas la non-réception : ne pas renvoyer.
- `delegation.acknowledgement_delay_ms` : délai avant l'accusé vocal automatique ; **0 par défaut** (400 en session Decisions ; SDK v4.2.0). Tout `thinking.append` ou `commentary.append` annule **tous** les accusés en attente ([[ma-filler-acknowledgements]]).
- Observé le 2026-10-29/30 sur `gpt-live-1` (un essai) : `offset_ms` sur la timeline des transcripts ; commentaire dit presque mot pour mot ; second énoncé pendant l'accusé → seconde délégation. Non refait sur 1.1 (non vérifié le 2026-12-04).

## ⚠️ Pièges
- **Interrompre la parole n'annule pas le travail backend.** L'app bloque ou annule, confirme l'annulation, puis seulement l'annonce. Une promesse orale (« je regarde ») ne prouve pas que le travail a commencé (guide Live prompting).
- Une réponse backend terminée ne signifie pas que l'utilisateur l'a entendue.
- `model`, voix, `instructions`, `audio`, `store` et mode de délégation sont fixés au démarrage ([[rt-gpt-live-session-config]]).
- Protocole distinct de l'API Realtime (`/v1/live/sessions`) : le runner `gpt-realtime-1.5` de [[proj-avw-voice-runners]] n'est pas réutilisable tel quel.
- Ne pas renvoyer de faux résultats `{"status":"ok"}` ([[proj-avw-risks]], [[ma-real-tool-results]]).
