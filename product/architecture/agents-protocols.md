---
id: p-ar-agents-protocols
title: Agents, protocoles et séquences des actes
area: architecture
status: draft
updated: 2026-12-06
sources: [specs/024-a2ui-v1-0-wire/plan.md, specs/022-genui-to-a2ui-packages/status.md, specs/012-llm-composer-crashlist/plan.md, specs/012-llm-composer-crashlist/status.md, specs/011-voice-interaction/plan.md, specs/011-voice-interaction/status.md, specs/009-j5-act3-interact/plan.md, specs/009-j5-act3-interact/status.md, specs/008-j4-act2-transform/plan.md, specs/008-j4-act2-transform/status.md, specs/007-j3-act1-frontend/plan.md, specs/007-j3-act1-frontend/status.md, specs/006-j3-act1-backend/plan.md, specs/006-j3-act1-backend/status.md, product/sources/product-description.pdf#p2, product/sources/product-description.pdf#p4, product/sources/product-description.pdf#p5, product/sources/design-example.pdf, knowledge:proto-protocol-map, knowledge:rt-gpt-live-delegation, knowledge:rt-barge-in, knowledge:genui-a2ui-messages, knowledge:genui-a2a-connector, specs/003-j2-voice-relay-backend/plan.md, specs/004-j2-orchestrator-quality-agent/plan.md]
links: [pdr-0101-026-validators-refuse-update-without-root, pdr-0102-026-missing-root-code-and-condition, p-fn-feature-a2ui-validator-root-026, pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0097-voice-model-gpt-live-1-1-default, ma-openai-go-v4-migration, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, p-ar-llm-composer, pdr-0074-012-llm-composer-gateway-crashlist-details, p-ar-voice-interruption, pdr-0073-011-voice-interaction-details-assistant-decided, pdr-0069-voice-interruption-hybrid-stop-011, pdr-0071-act2-focus-memory-act-indicator-click-feedback, pdr-0065-009-act3-interact-details-assistant-decided, pdr-0064-008-act2-transform-details-assistant-decided, p-fn-dataset-acts, p-ar-app-channel-contract, p-ar-frontend-screen, pdr-0053-client-side-a2ui-validation-from-007, pdr-0056-failed-agent-partial-surfaces-removed, pdr-0058-backend-canvas-registry-survives-voice-sessions, p-ar-security, p-ar-quality, proto-a2a-agent-card, pdr-0045-app-backend-channel-wss-recommended, pdr-0051-orb-level-from-sideband-rms-recommended, pdr-0052-one-gpt-live-session-per-act-recommended, rt-gpt-live-output-level, rt-graceful-close, proto-a2a-bindings, proto-a2a-dart-sdk, ma-backend-sdk-go, p-ar-overview, p-ar-backend, p-ar-frontend, p-ar-replay, p-fn-requirements, p-fn-mockups, p-fn-catalog, p-fn-personas-journey, p-rm-open-questions, p-rm-spikes, pdr-0004-mvp-three-acts, pdr-0012-voice-provider-openai, proto-protocol-map, proto-a2a-overview, proto-a2a-task-lifecycle, proto-a2a-streaming-push, rt-gpt-live-webrtc-session, rt-gpt-live-sideband, rt-gpt-live-delegation, rt-gpt-live-lifecycle, rt-barge-in, rt-transcription, genui-a2ui-messages, genui-a2ui-overview, genui-a2ui-transports, genui-user-actions, genui-a2a-connector, ma-real-tool-results, ma-filler-acknowledgements, ma-backend-stack-recommendation, ma-target-architecture, rt-ephemeral-keys, pdr-0013-orchestrator-visible-agent-selection, pdr-0014-six-component-catalog, pdr-0015-app-held-canvas-layout, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0017-source-hierarchy-sheet-over-mockups, pdr-0026-desktop-only-target, pdr-0035-no-third-party-agent, pdr-0036-real-a2a-agents-produce-a2ui]
tags: [protocoles, a2a, a2ui, webrtc, sideband, sequence, barge-in, actes]
---
# Agents, protocoles et séquences des actes

**En bref.** La voix circule en WebRTC entre l'app et GPT-Live ; le backend écoute la même session en sideband et reçoit la délégation ; il délègue aux agents en A2A ; l'UI revient à l'app en messages A2UI sur un canal séparé (WSS maison, Q-39 tranchée par [pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md) ; `genui_a2a`, arrêté depuis, hors stack de l'app), et les clics repartent par le même canal. Ce document donne les séquences des 3 actes ([pdr-0004](../decisions/pdr-0004-mvp-three-acts.md)), de l'interruption et de « Stop ».

> Statut : **draft**. Le contrat app-channel / API v1 est **implémenté** (fonctionnalités 003, 004, 006 et 007, [p-ar-app-channel-contract](app-channel-contract.md)). Les séquences sont la proposition de l'assistant, construites sur les faits de la base `knowledge/`. Version A2UI : **v1.0** depuis 024 ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md)), v0.9 auparavant ([pdr-0018](../decisions/pdr-0018-a2ui-v09-genui-0-10-4.md), [pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)). Producteur de l'A2UI : chaque agent A2A, l'orchestrateur valide et relaie ([pdr-0036](../decisions/pdr-0036-real-a2a-agents-produce-a2ui.md), Q-37). Canal app ↔ backend : WSS maison (Q-39 tranchée).

## Qui parle à qui, avec quoi

| De → vers | Protocole | Contenu | Source |
|---|---|---|---|
| App ↔ GPT-Live | **WebRTC** (média + DataChannel `oai-events`) | voix du speaker, voix de l'IA | [rt-gpt-live-webrtc-session] |
| App → backend | **HTTPS** `POST /voice/sessions` ; `POST /canvas/reset` (007) ; `POST /canvas/actions` (009) | offre SDP → answer SDP ; remise à vide du canevas (`{}` en JSON, 204) ; clic sur un composant (`{action, surface}`, 202) | [rt-ephemeral-keys], [genui-user-actions] |
| Backend ↔ GPT-Live | **REST** + **sideband WSS** `/live/sessions/{id}/attach` | transcripts, `delegation.created`, `commentary/thinking.append`, `close` | [rt-gpt-live-sideband] |
| Orchestrateur ↔ agents | **A2A v1.0** (JSON-RPC + SSE) | tâches, statut, Artifacts ; cartes avec `skills[].tags` et `examples` (006) ; clé de metadata `genesis/activeSurfaces` (surfaces actives de l'agent) ; extension annoncée `https://a2ui.org/a2a-extension/a2ui/v1.0`, un message A2UI par `DataPart` objet, sans type MIME (pdr-0098 D8) | [proto-a2a-task-lifecycle], [proto-a2a-streaming-push], [proto-a2a-agent-card] |
| Agent Qualité → orchestrateur (passerelle LLM, 012) | **HTTP** `POST /v1/complete` sur le réseau `agents` (IP fixe, hors des routes de l'app) | `{instructions, input, schema_name, schema}` → plan JSON sans enveloppe ; statuts fermés (403, 404, 405, 413, 415, 421, 429, 503 `disabled`, 504, 502) ; l'appel n'est jamais exposé à l'app | [p-ar-llm-composer](llm-composer.md), [p-ar-security](security.md) |
| Backend → app | **WSS app-channel** maison ([pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md)) | messages **A2UI** v1.0 ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md)), activité des agents, transcript, état orbe | [ma-backend-stack-recommendation] |

Règles : l'A2UI ne passe **jamais** par le canal de la session voix ([genui-a2ui-transports]) ; le JSON A2UI n'est jamais lu à voix haute ([ma-target-architecture]). Le canal est un **WSS maison** ; `genui_a2a` (A2A + SSE) n'entre pas dans la stack de l'app ([pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md), acceptée, Q-39) ; le panneau protocole (FR-05) lit les messages bruts de l'app-channel. Le canal WSS reste **descendant** : les clics repartent en HTTP (`POST /canvas/actions`, accusé synchrone), pas par une écoute montante ([pdr-0065](../decisions/pdr-0065-009-act3-interact-details-assistant-decided.md) D1). Pour mémoire, compatibilité vérifiée en SP-03 (2026-10-29) : `genui_a2a` appelle `message/stream` (A2A v0.3) ; `a2a-go` v2 doit monter le handler `a2acompat/a2av0` (le handler natif v1.0 répond `-32009`) ([proto-a2a-go-v03-compat], [genui-a2a-connector]).

## Acte 1 — Créer (FR-01 à FR-06)

```mermaid
sequenceDiagram
  actor S as Speaker
  participant App as App Flutter
  participant L as GPT-Live
  participant O as Orchestrateur
  participant Ag as Agents A2A
  S->>L: « Prépare la release 3.4 » (WebRTC)
  L-->>O: input_transcript.delta (sideband) → transcript à l'app (FR-02)
  L-->>O: session.delegation.created
  O-->>App: delegation {id, offset_ms}
  O-->>App: plan {delegation, selected[], idle[]} (cartes lues une fois, tags des skills ; avant toute activité)
  O->>L: commentary.append générique « je lance l'analyse… » (NFR-01, RG-04)
  par en parallèle, un agent par agent retenu (E1)
    O->>Ag: SendStreamingMessage (Qualité, Voix du client, Livraison) + metadata genesis/activeSurfaces
  end
  Ag-->>O: submitted → agent.activity working (rail, FR-03)
  Ag-->>O: message A2UI : createSurface + squelette (NFR-02 < 1,5 s)
  O-->>App: a2ui validé puis relayé tel quel (FR-04, FR-05, FR-06)
  Ag-->>O: updateComponents, updateDataModel, résumé, completed
  O-->>App: a2ui relayés puis agent.activity completed
  O->>L: commentary.append (vrai résumé de l'agent)
  Note over App: 4 surfaces complètes < 8 s (NFR-03)
```

**Implémenté (006)** : « Prépare la release 3.4 » retient les trois agents et produit 4 surfaces en trois temps ; une demande précise (« les avis ») ne retient que l'agent concerné (`idle` sans `agent.activity`) ; hors catalogue : aucun agent, phrase `out_of_catalog` (RG-08). Deux niveaux de refus distincts : le **choix de l'orchestrateur** (agent non retenu, aucun message) et le **refus défensif de l'agent retenu** (autre version que la 3.4, deux plateformes, comparaison sans Android : motifs fermés, 008) → `agent.activity rejected`. Cartes avec `skills[].tags` et `examples` ([proto-a2a-agent-card]) ; surfaces actives dans la metadata `genesis/activeSurfaces`. Essai réel du 2026-10-30 (`gpt-live-1`) : vérifié, mesures et réserves dans [p-ar-quality](quality.md). Le squelette et les données viennent **de l'agent** ([pdr-0036](../decisions/pdr-0036-real-a2a-agents-produce-a2ui.md)) : l'orchestrateur valide et relaie sans recomposer, et n'émet lui-même que des `deleteSurface` de compensation. **Conséquence** : NFR-02 (1er squelette < 1,5 s) dépend de la latence du premier message de l'agent (avec un LLM de composition : Q-17).

## Acte 2 — Transformer (FR-07, FR-17 premier temps) — livré par 008

```mermaid
sequenceDiagram
  actor S as Speaker
  participant L as GPT-Live
  participant O as Orchestrateur
  participant Ag as Agents A2A
  participant App as App Flutter
  S->>L: « Concentre-toi sur Android et compare avec la 3.3 »
  L-->>O: transcript + delegation.created
  O-->>App: delegation, plan (3 agents retenus : tags communs android, compare, 3.3)
  O->>Ag: tâche + metadata genesis/activeSurfaces [kpi, trend, reviews, checklist]
  Ag->>Ag: ParseIntent → Android + 3.3 (sinon rejected)
  Ag-->>O: un updateDataModel du chemin entier par surface, aucun createSurface ni updateComponents (D1)
  O-->>App: a2ui validé puis relayé : les 4 surfaces mutent sur place (RG-06)
```

Le résumé réel est ensuite dit par `commentary.append`. Correction : « Non, plutôt iOS » suit la même chaîne (`ParseIntent` → iOS, vue iOS sans comparaison). La demande des agents est la **transcription d'entrée du speaker depuis la délégation précédente**. **Mémoire de focus (011, [pdr-0071](../decisions/pdr-0071-act2-focus-memory-act-indicator-click-feedback.md), Q-74 tranchée)** : l'orchestrateur transmet `genesis/focus` ; une comparaison sans plateforme (« Compare avec la 3.3 » dit en second tour) hérite de la plateforme affichée, sans focus le refus `compare_without_platform` reste ([p-ar-voice-interruption](voice-interruption.md)). La mutation passe par `updateDataModel` seul ; l'annulation « Stop » en vol est livrée par 011 ; la **révision n+1 du plan sans mot d'arrêt** (FR-14 en vol, FR-17 second temps, S-07 : « l'IA se tait ») reste à J7 ([pdr-0064](../decisions/pdr-0064-008-act2-transform-details-assistant-decided.md) D4). Valeurs : [p-fn-dataset-acts](../functional/dataset-acts.md).

## Acte 3 — Interagir (FR-08) — livré par 009

```mermaid
sequenceDiagram
  actor S as Speaker
  participant App as App Flutter
  participant O as Orchestrateur
  participant Liv as Agent Livraison
  participant L as GPT-Live
  S->>App: clic « Bloquer la release »
  App->>O: POST /canvas/actions {action, surface}
  O-->>App: 202 (validation synchrone), puis plan (Livraison seul, delegation = act-n) et agent.activity working
  O->>Liv: message A2A (genesis/action {name}, activeSurfaces, texte = nom)
  Liv-->>O: updateDataModel /checklist/decisionStatus = « Bloquée »
  O-->>App: a2ui validé puis relayé, agent.activity completed
  O->>L: Announce (après completed)
  L-->>S: confirmation vocale (hypothèse Q-75)
```

- **Route, refus et orchestrateur** : route `POST /canvas/actions` (gardes de `/canvas/reset`, corps strict à deux clés, 202 sans corps, 422, 409 `no_session` / `busy`, 500 opaque ; détail : [p-ar-app-channel-contract](app-channel-contract.md) § Action ; aucune donnée du client n'est relayée à l'agent) ; `Manager.Act` atomique sous `Canvas.mu`, session cible = ouverture la plus récente, identifiant d'opération `act-<n>` (jamais passé au fournisseur, aucun message `delegation` publié) ; routage par tag de carte `action:<nom>` (Livraison : `action:block_release`, `action:validate_release`), jamais par un nom d'agent codé en dur (RG-29) ; `TagPlanner` ne retient jamais un agent par ce tag ([pdr-0065](../decisions/pdr-0065-009-act3-interact-details-assistant-decided.md) D4). L'agent Livraison, sans état, n'émet pour l'action qu'un `updateDataModel` du sous-chemin inscriptible `/checklist/decisionStatus` ; à l'acte 2 il crée aussi la surface `actions` (après la mutation de la checklist, si elle manque).
- **Voix hors délégation** (D5 amendé) : le port `VoiceReply.Announce(ctx, Announcement{Text, Outcome})` essaie (1) `session.commentary.append` avec `delegation_id` nul (documenté « nullable » par le SDK openai-go v3.90.0, toujours en v4.2.0 : « Required, nullable » ; trame identique sous les deux versions, test de caractérisation de 023 ; [pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md), [pdr-0097](../decisions/pdr-0097-voice-model-gpt-live-1-1-default.md)) ; (2) **seulement sur refus du fournisseur** (`ErrVoiceRefused`), le commentaire rattaché à la dernière délégation si elle existe ; (3) sinon une consigne fixe de l'orchestrateur `session.instructions.append` (`announce_instruction_done` ou `_failed`, sans donnée d'agent : canal de confiance). **Jamais de second envoi** sur silence ni sur délai d'acquittement (`ErrVoiceNoAck`) ; le transcript sortant est observé de façon asynchrone et journalisé (`VOICE_ANNOUNCE_TIMEOUT`, 4 s). Un refus de l'agent est dit comme un échec ; en cas d'échec, jamais de « Bloquée » annoncé. ⚠️ **Hypothèse non confirmée (Q-75)** : GPT-Live dit effectivement un texte hors délégation ; l'essai réel unique n'a pas observé la voix après un clic (409 `busy` dû au client d'essai), à observer en répétition avec le porteur (l'essai réel de 023 du 2026-12-06, `gpt-live-1.1`, a seulement observé le commentaire vocal après délégation, fidèle aux vrais chiffres ; Q-75 inchangée). La confirmation n'est dite qu'**après** le résultat réel ([ma-real-tool-results]) ; limite connue : Q-76.

## Interruption (barge-in, FR-13, FR-15, FR-19) et « Stop » (FR-16) — livrés par 011

```mermaid
sequenceDiagram
  actor S as Speaker
  participant L as GPT-Live
  participant O as Orchestrateur
  participant Ag as Agents A2A
  participant App as App Flutter
  S->>L: « Stop » (voix)
  L-->>O: input_transcript.delta (sideband)
  O->>O: StopDetector confirme le mot d'arrêt (premier mot significatif)
  O-->>App: voice.interrupted {at_ms}
  O->>Ag: Interrupt : époque, contexte annulé, CancelTask
  O-->>App: agent.activity canceled ; deleteSurface des seules surfaces inachevées
  O->>L: commentary.append (phrase « stopped »)
  App->>App: piste distante coupée, orbe « Interrompue » puis « Écoute », réplique tronquée
```

GPT-Live n'expose **aucun événement d'interruption** ([rt-barge-in], [rt-gpt-live-lifecycle]) : l'événement est donc **produit par l'orchestrateur** à partir de la transcription d'entrée, sur mot d'arrêt seulement ([pdr-0069](../decisions/pdr-0069-voice-interruption-hybrid-stop-011.md), Q-40 et Q-42 tranchées). Interrompre la parole **n'annule pas** le travail backend : l'orchestrateur annule explicitement, confirme, puis annonce ([rt-gpt-live-delegation]) ; les surfaces complètes restent (RG-14, FR-15), les actions `act-<n>` ne sont pas annulées. Détail (détecteur, époque, complétude de surface, réglages) : [p-ar-voice-interruption](voice-interruption.md).

- **Délai d'arrêt (Q-67 tranchée)** : la voix de l'IA continue ~0,6 à 1,0 s après le premier son de l'interruption (SP-02, horloge du relais) ; la coupure locale de la piste distante par l'app supprime le tampon de lecture ([pdr-0069](../decisions/pdr-0069-voice-interruption-hybrid-stop-011.md)).
- ⚠️ **Hypothèses non confirmées** : `track.enabled = false` coupe la lecture sous `flutter_webrtc` Linux (Q-79) ; GPT-Live crée une délégation pour « Stop » (Q-78) ; couper la parole **sans** « Stop » est livré par 015 (S-05 complet, Q-77 → pdr-0077) ; faux positifs d'écho, latence et fenêtre de parole à observer (Q-80).

## Composition par modèle et vue indisponible (012)

Livré par 012 ([pdr-0074](../decisions/pdr-0074-012-llm-composer-gateway-crashlist-details.md) ; détail : [p-ar-llm-composer](llm-composer.md)). Le flux A2A ne change pas : seule la composition interne de l'agent Qualité varie.

- **Plan structuré** : le modèle répond `{"surfaces":[{component, params}]}` ou `{"refusal":{"reason":"view_unavailable"}}` ; `ParseIntent` s'exécute avant l'appel et reste seul juge de la version, de la plateforme, de la comparaison, du focus et des refus.
- **Squelette puis données** : les `createSurface` et `updateComponents` des surfaces du plan déterministe partent **avant** l'appel au modèle (NFR-02), puis les `updateDataModel` ; un plan à surfaces différentes est refusé (`invalid_plan`, repli sans second appel) et l'agent n'émet jamais de `deleteSurface`.
- **Vue nommée sans focus** : « Affiche la liste des crashs » crée la surface `crashes` (`CrashList`, `/crashes`) sans déplacer le focus de l'acte 2 ni en hériter ; `Intent.View` est hors de la metadata `genesis/intent` (qui garde exactement deux clés).
- **Refus `view_unavailable`** : l'agent passe à `rejected` avec `genesis/scopeReason` = `view_unavailable` ; l'orchestrateur l'ajoute à `scopeReasons` du client A2A, la voix dit la phrase propre `failure_rejected_view` (une alternative est proposée, RG-08), jamais le résumé d'une autre vue ; le rail affiche « hors périmètre » ([p-ar-app-channel-contract](app-channel-contract.md)).
- **Compensation** : après un refus survenu **après** le squelette, c'est l'**orchestrateur** qui publie les `deleteSurface` de la tâche rejetée ; le speaker voit brièvement les cadres avant leur retrait ([Q-82](../roadmap/open-questions.md)).

## Contrat v1 implémenté (003, 004, 006, 007), validation côté client, remise à vide
- Contrat réellement livré et vérifié en réel les 2026-10-29 et 2026-10-30 : [p-ar-app-channel-contract](app-channel-contract.md) (routes dont `POST /canvas/reset` et, depuis 009, `POST /canvas/actions` avec sous-chemins inscriptibles (`writableSubPaths`, `path_not_allowed`), enveloppe, types `a2ui` / `agent.activity` / `plan` / `delegation`, surfaces actives, catalogue `genesis`, rétention du hub, politique d'échec, validateur A2UI Go). Ancrage : [pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md), [pdr-0051](../decisions/pdr-0051-orb-level-from-sideband-rms-recommended.md), [pdr-0052](../decisions/pdr-0052-one-gpt-live-session-per-act-recommended.md) ; FR-02, FR-03, FR-04, FR-13, FR-19, NFR-01, NFR-02.
- **Livré par 026 le 2026-12-06** ([pdr-0101](../decisions/pdr-0101-026-validators-refuse-update-without-root.md), décidée par le porteur le 2026-12-05 ; détails : [pdr-0102](../decisions/pdr-0102-026-missing-root-code-and-condition.md)) : les validateurs du client et du Go refusent un `updateComponents` sans composant `root` avec le code fermé commun `missing_root` ; le panneau affiche « refusé » et le code (cas réel T14 de 022 : avant, le message passait le validateur, seul le moteur `strict` le refusait, panneau « accepté », [pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) D5). Fixtures `contracts/a2ui/genesis/{v1,v2}/invalid/update_without_root.jsonl`, scénarios RT-01 et RT-02 ([p-fn-feature-a2ui-validator-root-026](../functional/features/a2ui-validator-root-026.feature)).
- **Validation côté client (007, [pdr-0053](../decisions/pdr-0053-client-side-a2ui-validation-from-007.md))** : après le décodeur et **avant** le moteur, le client valide **tout** message A2UI, en direct comme en rejeu, avec une instance à état par page (surfaces actives, plafond 6). Codes fermés **communs avec le validateur Go** (`bad_version`, `bad_operation`, `too_large`, `too_deep`, `bad_surface_id`, `bad_catalog`, `bad_component_count`, `duplicate_component_id`, `bad_component`, `component_not_allowed`, `bad_children`, `bad_pointer`, `bad_property`, `surface_exists`, `surface_limit`, `unknown_surface`, `component_cap`, `path_not_allowed` depuis 009 ; `missing_root` depuis 026, [pdr-0102](../decisions/pdr-0102-026-missing-root-code-and-condition.md)), partagés par les fixtures négatives `contracts/a2ui/genesis/v2/invalid/` (parité Go/Dart ; `v1/invalid/` pour le rejeu v0.9). **Règle 026 :** chaque `updateComponents` doit porter un composant `root` (graphe complet à chaque message, pdr-0096 D6), même si `root` existe déjà ; contrôle **sans état**, exécuté après les autres refus de composants et **avant** les codes à état (donc avant `unknown_surface` et `component_cap` côté Dart, avant `Registry.Apply` côté Go) ; `incomplete_surface` reste le contrôle de fin de tâche du registre Go (surface créée sans `updateComponents`, références non résolues). Verdicts : `accepted`, `rejected(code)`, `ignored` (`deleteSurface` d'une surface absente : compté, non affiché au panneau). Refus visant une surface active : **compensation locale** (`deleteSurface` local, surface bloquée jusqu'à un nouveau `createSurface`, [pdr-0056](../decisions/pdr-0056-failed-agent-partial-surfaces-removed.md)), sauf `surface_exists`. Non portées côté client : `foreign_surface`, `message_cap`, `incomplete_surface`. Le moteur n'est pas la validation du produit (genui, avant 022, mettait en attente 1 min les messages d'une surface absente et acceptait un `catalogId` inconnu). **Depuis 022** ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) : `a2ui_core` 0.10.0 décode d'abord (champ inconnu refusé → `bad_operation` avec compensation), puis le validateur, puis le moteur en `strict`. **Depuis 024** ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md) D3, D4, D6) : en direct, version `"1.0"` exacte ; un scénario enregistré se rejoue dans la version de son premier message (`"1.0"` ou `"v0.9"`) ; clés du corps fermées (`createSurface` en ligne refusé) ; moteur à deux catalogues (`genesis` v2 et v1) ; un refus du moteur seul (ex. composant orphelin, non atteignable depuis `root`, « Component 'orphelin' is not reachable from 'root' ») ne compense pas et se consigne ; depuis 026, l'absence de `root` n'est plus de ce cas : le validateur la refuse en amont (`missing_root`, avec compensation). Détail : [p-ar-frontend-screen](frontend-screen.md), [p-ar-security](security.md).
- **Remise à vide (FR-11, 007)** : (1) l'app remet à zéro le validateur puis tous ses Blocs (écran vide aussitôt) ; (2) `POST /canvas/reset` ; (3) le backend refuse (409) tant qu'une délégation est en file ou en cours (toutes sessions), et l'app réessaie ; sinon il publie un `deleteSurface` par surface active (agent `orchestrateur`, triés) dans chaque session ouverte et répond 204 ; (4) ces `deleteSurface` reviennent à l'app, où le validateur les marque `ignored` (surface déjà absente) : le panneau reste vide. Depuis 008, une seule passe sous le verrou du canevas partagé, publiée dans chaque session ouverte ([pdr-0058](../decisions/pdr-0058-backend-canvas-registry-survives-voice-sessions.md), Q-73 résolue) ; l'app la demande aussi au démarrage en mode vivant (D6).

## Écarts entre sources (laissés ouverts)

Effets techniques des écarts de [p-fn-mockups](../functional/mockups.md) (E1 à E22), sans arbitrage :
- **E3 · Q-03** version A2UI — **tranchée** par [pdr-0018](../decisions/pdr-0018-a2ui-v09-genui-0-10-4.md) (décision contrainte) : v0.9 (`createSurface`, `updateComponents`, `updateDataModel`, `deleteSurface`, `"version": "v0.9"`), genui 0.10.4 ([genui-a2ui-messages], [genui-a2ui-overview]) ; fil v0.9 conservé et paquets `a2ui_core` 0.10.0 + `a2ui_flutter` 0.6.0 depuis 022 ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) ; fil **v1.0** (`"version": "1.0"`, liaison `{"@path": …}`, catalogue `…/genesis/v2`) depuis 024 ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md)). La mention v0.8 de l'illustration est sans portée ([pdr-0017](../decisions/pdr-0017-source-hierarchy-sheet-over-mockups.md)).
- **E1 · Q-01 tranché** ([pdr-0013](../decisions/pdr-0013-orchestrator-visible-agent-selection.md)) : l'orchestrateur sélectionne un sous-ensemble d'agents par demande et le rail montre actifs / en veille ; nombre d'Agent Cards libre, noms métier. **E9 · Q-22** actes vs étapes : marqueurs du journal. **E11 · Q-29 tranché** ([pdr-0015](../decisions/pdr-0015-app-held-canvas-layout.md)) : N surfaces `s-*`, mises en page par l'app, pas de racine `Grid`. **E2 · Q-02 tranché** ([pdr-0014](../decisions/pdr-0014-six-component-catalog.md)) : 6 composants ; l'acte 2 procède par mutation des surfaces existantes (`updateDataModel` seul, 008), sans Comparatif de versions ni Timeline. **E22 · Q-64 tranché** ([pdr-0026](../decisions/pdr-0026-desktop-only-target.md)) : desktop seul ([pdr-0002](../decisions/pdr-0002-desktop-platform.md)) ; les ADR hérités orientés web ne changent pas la cible ; effets sur le DS et l'a11y dans [p-ar-frontend](frontend.md). **E7 / E8 · Q-20, Q-21** transformation : mutations seules, aucune suppression (Q-21 → pdr-0059, fiche § 4, RG-06) ; la Barre d'actions arrive avec la recommandation NO-GO Android à la fin de l'acte 2 (Q-20 → pdr-0061).

## Points ouverts (registre : [p-rm-open-questions](../roadmap/open-questions.md))

- **Interruption et « Stop »** : Q-40, Q-42 et Q-67 tranchées (pdr-0069, 011) ; bruits courts (FR-18) conformes (Q-41) ; déclencheur sur prise de parole : Q-77 → pdr-0077, livré par 015 ; hypothèses d'observation → Q-78 à Q-80. **Agents A2A réels**, processus séparés : tranché ([pdr-0036](../decisions/pdr-0036-real-a2a-agents-produce-a2ui.md), Q-16) ; pas d'agent d'un autre éditeur ([pdr-0035](../decisions/pdr-0035-no-third-party-agent.md), Q-10).
- **Après l'essai au micro** : interruption vocale hybride (pdr-0069) et mémoire de focus par canevas (pdr-0071, Q-74), livrées par 011.
