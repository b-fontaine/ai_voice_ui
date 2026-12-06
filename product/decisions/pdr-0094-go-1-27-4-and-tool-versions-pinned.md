---
id: pdr-0094-go-1-27-4-and-tool-versions-pinned
title: "PDR-0094 — Versions hors Flutter : Go 1.27.4, a2a-go v2.9.0 (exception #532), Style Dictionary 5.7.1, genui 0.10.4 jusqu'à 022"
area: decisions
status: validated
updated: 2026-12-05
sources: [specs/021-flutter-3-50-dependency-bump/spec.md, specs/021-flutter-3-50-dependency-bump/plan.md, specs/021-flutter-3-50-dependency-bump/research.md, specs/021-flutter-3-50-dependency-bump/status.md, backend/orchestrator/go.mod, backend/agents/go.mod, knowledge:ma-backend-sdk-go, knowledge:proto-a2a-go-v2-9-changes, knowledge:proto-a2a-go-v03-compat]
links: [pdr-0097-voice-model-gpt-live-1-1-default, ma-openai-go-v4-migration, p-ar-security, pdr-0047-go-and-tool-versions-pinned, pdr-0092-post-talk-update-scope-and-order, pdr-0093-flutter-3-50-1-pinned, pdr-0010-pinned-experimental-versions, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0029-local-docker-compose-hosting, pdr-0035-no-third-party-agent, pdr-0036-real-a2a-agents-produce-a2ui, pdr-0041-backend-in-this-repo-local-no-auth, pdr-0075-013-design-ergonomics-details-assistant-decided, pdr-0079-013-tokens-exception-to-adr-0005, p-ar-stack, p-ar-backend, p-rm-open-questions, adr-0003-backend-go, adr-0005-ds-tokens-style-dictionary, ma-backend-sdk-go, proto-a2a-go-v2-9-changes, proto-a2a-go-v03-compat, proto-a2a-task-lifecycle]
tags: [pdr, decision, versions, go, a2a, style-dictionary, genui, reproducibility, 021]
decision_status: acceptée
decided_on: 2026-12-04
decided_by: "Benoît FONTAINE (porteur), conversation avec l'assistant du 2026-12-04 (pdr-0092, décisions 2 et 6) ; parties contraintes (exception de comportement a2a-go 2.9.0 #532) : Assistant (décision contrainte), sur délégation du porteur du 2026-10-29"
constraint_basis: [pdr-0092-post-talk-update-scope-and-order, proto-a2a-go-v2-9-changes, pdr-0035-no-third-party-agent, pdr-0036-real-a2a-agents-produce-a2ui, ma-backend-sdk-go]
scope: technique
supersedes: [pdr-0047-go-and-tool-versions-pinned]
superseded_by: null
---
# PDR-0094 — Versions hors Flutter : Go 1.27.4, a2a-go v2.9.0

> **En bref.** Le porteur a demandé les montées mineures de Go avec celle de Flutter ([pdr-0092](pdr-0092-post-talk-update-scope-and-order.md), décision 2). La fonctionnalité 021 a livré **Go 1.27.4** et **`a2a-go/v2` v2.9.0** le 2026-12-04. Remplace [pdr-0047](pdr-0047-go-and-tool-versions-pinned.md) et en reprend les autres points (Style Dictionary, `genui`). Une **exception de comportement** est acceptée par décision contrainte : sous a2a-go 2.9.0 (#532), un événement de flux de type inconnu est ignoré par le client.

Part de l'assistant : exécution par la boucle (021), relevés, mise en forme. Le choix de monter est du porteur ; l'exception #532 est une décision contrainte de la boucle, contestable par le porteur.

## Contexte
- pdr-0092, décision 2 : « Flutter 3.50.1 (Dart 3.14.0), dans une fonctionnalité dédiée placée avant la migration A2UI (021), avec les montées mineures des paquets et de Go. » Décision 6 : 021 remplace pdr-0090 ([pdr-0093](pdr-0093-flutter-3-50-1-pinned.md)) et pdr-0047.
- [pdr-0047](pdr-0047-go-and-tool-versions-pinned.md) figeait Go 1.27.3 et `a2a-go/v2` v2.7.0, Style Dictionary à son introduction, `genui` 0.10.4.
- Relevés du 2026-12-04 (`specs/021-…/research.md` § 3) : Go 1.27.4 (correctifs de sécurité et de stabilité) ; a2a-go 2.8.0 et 2.9.0, dont les « Behavior Changes » côté client (#595, #532) touchent l'adaptateur `a2aclient` de l'orchestrateur ([proto-a2a-go-v2-9-changes]).

## Hypothèses
- ✅ Contrat A2A orchestrateur ↔ agents inchangé : acceptation Go verte (orchestrateur 1365, agents 547), images construites et 4 services `healthy` sous `docker compose` (`specs/021-…/status.md`, T20 à T23).
- ✅ #595 (erreur HTTP sans corps JSON-RPC typée `*a2a.Error`) : sans effet observable, figé par `TestSendHTTPStatusWithoutJSONRPCBody` (500, 401, 403).

## Options
1. **Monter Go et a2a-go en 2.9.0 en acceptant #532** (retenue)
2. Rétablir le mode strict en réanalysant le flux SSE dans un `RoundTripper`
3. Rester en a2a-go 2.8.0

## Décision
- **Go 1.27.4** dans le `go.mod` de `backend/orchestrator` et de `backend/agents` ; image de build **`golang:1.27.4@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5`** (digest d'index multi-architecture, relevé le 2026-12-04) dans les deux `Dockerfile`, changée dans le même commit que les `go.mod` ; CI et Taskfile lisent `go.mod`. Plancher documenté inchangé (≥ 1.26.10, [adr-0003-backend-go]).
- **`github.com/a2aproject/a2a-go/v2` v2.9.0** dans les deux modules.
- **`golang.org/x`** : `mod` v0.43.0 et `sync` v0.25.0, explicites et identiques dans les deux modules ; `net` v0.63.0 dans l'orchestrateur seulement (chaîne de test d'`openai-go`) ; les autres restent au niveau choisi par MVS. `openai-go/v3` non touché (v3.90.0, 023). `go.sum` committés.
- **Exception #532 (partie contrainte)** : avec a2a-go 2.9.0, le client ignore un événement de flux de **type inconnu** ; la tâche se termine selon les événements connus (succès si un `completed` suit), là où v2.7.0 la faisait échouer. Un événement inconnu **à la place** du `completed` fait toujours échouer la tâche (`AgentProtocol`, « flux terminé sans état final ») : pas de succès silencieux. Figé par `TestSendUnknownStreamEventIsSkipped` et `TestSendUnknownStreamEventReplacingCompletedFails`.
  - `constraint_basis` : pdr-0092 vise 2.9.0 ; aucune option du client ne rétablit le mode strict (paquet interne) et la seule parade, réanalyser le SSE dans un `RoundTripper`, est disproportionnée ; nos agents n'émettent jamais de type inconnu ([pdr-0035](pdr-0035-no-third-party-agent.md) : pas d'agent tiers ; [pdr-0036](pdr-0036-real-a2a-agents-produce-a2ui.md) : agents du dépôt), donc aucun effet sur la démo.
- **Style Dictionary** (repris de pdr-0047) : figé en **5.7.1 exacte** à son introduction par 013 (`packages/shared/design_system/tool/package.json` et `package-lock.json`), outil de développement hors porte ; les tokens sont des constantes contrôlées par empreinte ([pdr-0075](pdr-0075-013-design-ergonomics-details-assistant-decided.md) D4, [pdr-0079](pdr-0079-013-tokens-exception-to-adr-0005.md)). Non touché par 021.
- **`genui`** (repris de pdr-0047) : reste **0.10.4** jusqu'à la fonctionnalité 022, qui le remplace par `a2ui_core` + `a2ui_flutter` et crée la PDR qui remplace [pdr-0018](pdr-0018-a2ui-v09-genui-0-10-4.md) (pdr-0092, décision 6).

## Raisons
- Choix du porteur (pdr-0092) ; Go 1.27.4 apporte des correctifs de sécurité ; l'épinglage par digest protège d'une reconstruction du tag (constatée sur 1.27.3).
- #532 : seule réponse compatible avec la version visée et sans effet sur la démo (agents maîtrisés).

## Options écartées
- **`RoundTripper` qui réanalyse le SSE** : réimplémente une partie du client pour un cas qui ne se produit pas dans la démo.
- **Rester en 2.8.0** : contraire à la version visée par pdr-0092 ; n'apporte rien au produit. Le porteur peut néanmoins la demander (contestation de la partie contrainte).

## Conséquences
- [p-ar-stack](../architecture/stack.md) et [p-ar-backend](../architecture/backend.md) : Go 1.27.4, a2a-go v2.9.0.
- [p-rm-open-questions](../roadmap/open-questions.md) : Q-46 renvoie à cette PDR.
- Les relevés datés qui citent Go 1.27.3 ou a2a-go v2.7.0 (SP-03, notes `knowledge/`, PDR antérieures) restent tels quels.

## Réexaminer si
- un agent tiers entre dans la démo (#532 : un type d'événement inconnu deviendrait possible) ;
- une dépendance Go exige une toolchain plus récente que 1.27.4 ;
- le porteur demande a2a-go 2.8.0.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-04 | Choix du porteur (conversation avec l'assistant, 2026-12-04, consigné dans pdr-0092) : à la question « Flutter », option retenue « Monter à 3.50.1 » ; pdr-0092 décision 2 : « Flutter 3.50.1 (Dart 3.14.0), dans une fonctionnalité dédiée placée avant la migration A2UI (021), avec les montées mineures des paquets et de Go. » ; décision 6 : « Chaque fonctionnalité crée la PDR qui remplace celle dont elle change la version (021 → pdr-0090 et pdr-0047 […]) » | Benoît FONTAINE (porteur), conversation |
| 2026-12-04 | Exception #532 prise par la boucle (T21) puis jugée recevable par la revue du code (R1) | Assistant (décision contrainte, contestable) |
| 2026-12-04 | Acceptée et consignée à la clôture de 021 ; remplace pdr-0047 | Assistant (mise en forme) |
| 2026-12-05 | Reconfirmée, complétée par 023 (commit 55b38ca) : `openai-go` passe de `/v3` v3.90.0 à **`github.com/openai/openai-go/v4` v4.2.0** dans `backend/orchestrator` ; seul l'adaptateur `openailive` l'importe, aucun port changé, corps et trames envoyés à OpenAI identiques (tests de caractérisation, T10). `go mod tidy` : indirectes `tidwall/gjson` 1.19.0 → 1.20.6 et `tidwall/pretty` 1.2.1 → 1.3.0 ; `golang.org/x` inchangés ; `go.sum` 34 → 62 lignes (empreintes aws/smithy du paquet `bedrock` du SDK, non liées au binaire) ; `openai-go/v3` absent du module. La v4 exige HTTPS pour toute requête authentifiée ([ma-openai-go-v4-migration], [p-ar-security](../architecture/security.md)). Le compositeur `openaitext` (HTTP brut) n'est pas concerné. Go, a2a-go, Style Dictionary et l'exception #532 : inchangés. Modèle voix : [pdr-0097](pdr-0097-voice-model-gpt-live-1-1-default.md) | Assistant (constat de 023) |
| 2026-12-05 | **Exception a2a-go 2.9.0 (#532) confirmée par le porteur** (elle n'est plus seulement une décision contrainte contestable). Parole du porteur, conversation avec l'assistant de sa session principale, en réponse à onze points recommandés (« pdr-0094 : l'exception a2a-go 2.9.0 (#532) est confirmée par le porteur. Ligne d'historique, pas de nouvelle PDR. ») : « ok pour toutes tes recommandations, enregistre et relance la boucle ». Condition de réexamen inchangée (agent tiers dans la démo) | Benoît FONTAINE (porteur), conversation |

Pas d'archive brute (relevés : `specs/021-flutter-3-50-dependency-bump/research.md`).
