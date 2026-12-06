---
id: pdr-0097-voice-model-gpt-live-1-1-default
title: "PDR-0097 — Modèle voix par défaut : gpt-live-1.1 (gpt-live-1 déprécié), fournisseur OpenAI inchangé"
area: decisions
status: validated
updated: 2026-12-05
sources: [specs/023-voice-gpt-live-1-1-openai-go-v4/spec.md, specs/023-voice-gpt-live-1-1-openai-go-v4/plan.md, specs/023-voice-gpt-live-1-1-openai-go-v4/status.md, docker-compose.yaml, https://developers.openai.com/api/docs/deprecations, knowledge:rt-gpt-live-overview, knowledge:ma-target-architecture, knowledge:ma-openai-go-v4-migration]
links: [pdr-0099-voice-instructions-gpt-live-1-1-template, pdr-0012-voice-provider-openai, pdr-0092-post-talk-update-scope-and-order, pdr-0094-go-1-27-4-and-tool-versions-pinned, pdr-0037-voice-brise-delegated-instructions, pdr-0050-gpt-live-client-delegation-recommended, p-ar-stack, p-ar-backend, p-ar-overview, p-ar-security, p-ar-agents-protocols, p-rm-open-questions, rt-gpt-live-overview, rt-gpt-live-standby, rt-gpt-live-decisions, rt-gpt-live-delegation, ma-target-architecture, ma-openai-go-v4-migration, adr-0003-backend-go]
tags: [pdr, decision, voice, openai, gpt-live, gpt-live-1.1, configuration, decision-contrainte, 023, apres-talk]
decision_status: acceptée
decided_on: 2026-12-05
decided_by: "Assistant (décision contrainte), sur délégation du porteur du 2026-10-29"
constraint_basis: [rt-gpt-live-overview, ma-target-architecture, pdr-0012-voice-provider-openai, pdr-0092-post-talk-update-scope-and-order, AGENTS.md#configuration]
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0097 — Modèle voix par défaut : `gpt-live-1.1`

> **En bref.** OpenAI a déprécié `gpt-live-1` le 2026-12-01 (arrêt le 2027-06-01) au profit de `gpt-live-1.1`. Le défaut de `VOICE_MODEL` passe donc à `gpt-live-1.1` (fonctionnalité 023). Le fournisseur reste OpenAI GPT-Live ([pdr-0012](pdr-0012-voice-provider-openai.md), qui reste acceptée). Le modèle reste injecté par configuration : `VOICE_MODEL=gpt-live-1` sert de repli. **Ce défaut n'est pas encore validé en réel** : l'essai payant attendait [Q-97](../roadmap/open-questions.md), tranchée le 2026-12-05 ([pdr-0099](pdr-0099-voice-instructions-gpt-live-1-1-template.md)) ; il suit la restructuration des instructions vocales.

Part de l'assistant : décision contrainte (product-decide § 0 bis), prise sur délégation du porteur du 2026-10-29 et contestable par lui. L'assistant n'a tranché ni le texte des instructions vocales (Q-97) ni l'adoption des nouveautés de l'API Live.

## Contexte
- [pdr-0012](pdr-0012-voice-provider-openai.md) a retenu OpenAI GPT-Live comme fournisseur voix (Q-11). À cette date, `gpt-live-1` était le seul snapshot [rt-gpt-live-overview].
- Page des dépréciations OpenAI (relevé du 2026-12-04) : `gpt-live-1` est **déprécié le 2026-12-01** et **arrêté le 2027-06-01** ; son remplaçant est `gpt-live-1.1`, publié le 2026-11-19, qui s'utilise avec une configuration de session Live existante (seul `model` change) [rt-gpt-live-overview], [ma-target-architecture].
- [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md), décision 4 : le porteur autorise un essai réel unique pour « valider `gpt-live-1.1` » (fonctionnalité 023). Le passage au nouveau modèle fait donc partie du périmètre qu'il a choisi.
- AGENTS.md § 2 : modèles, voix et régions sont injectés par configuration, jamais codés en dur.

## Hypothèses
- ✅ La forme de la session ne dépend pas du modèle : corps de `POST /live/sessions` comparés en entier pour `gpt-live-1` et `gpt-live-1.1` (test de caractérisation, `specs/023-…/status.md`, T10).
- ⚠️ Hypothèse non confirmée (reprise de [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md)) : `gpt-live-1.1` se comporte comme `gpt-live-1` pour la démo (délégation, « Stop », chevauchement). Seul l'essai réel le dira ; il attend [Q-97](../roadmap/open-questions.md).
- ⚠️ Hypothèse non confirmée : les seuils `VOICE_OVERLAP_*` et la fenêtre `VOICE_RECOVERY_WINDOW`, réglés en répétition sur `gpt-live-1`, conviennent à `gpt-live-1.1` (`specs/023-…/spec.md` § Questions ouvertes). Seule une répétition du porteur le dira ; la `Q-xx` non bloquante est créée à la clôture de 023 (T92).

## Options
1. **`gpt-live-1.1` par défaut, `gpt-live-1` en repli par configuration** (retenue).
2. Garder `gpt-live-1` par défaut jusqu'à l'essai réel.

## Décision
- `docker-compose.yaml` : `VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}` (023, T12). `.env.template` inchangé.
- `VOICE_MODEL` reste **obligatoire et injecté** ; aucun nom de modèle en dur dans le Go.
- **Repli** : `VOICE_MODEL=gpt-live-1` dans `.env`, tant qu'OpenAI le sert (jusqu'au 2027-06-01).
- **Défaut non validé en réel** tant que l'essai unique de 023 n'a pas eu lieu. Cet essai attend Q-97. S'il n'a pas eu lieu à la clôture de 023, il devient obligatoire avant la publication de 025. Jusque-là, `main` recevrait ce défaut sans validation réelle.
- Fournisseur, voix (`brise`, [pdr-0037](pdr-0037-voice-brise-delegated-instructions.md)) et mode de délégation `client` ([pdr-0050](pdr-0050-gpt-live-client-delegation-recommended.md)) : inchangés.
- **Nouveautés de l'API Live non adoptées** : mode standby [rt-gpt-live-standby], Decisions natif [rt-gpt-live-decisions], voix générée par prompt, SIP (hors périmètre de 023). Leur adoption reste au porteur.

## Raisons
- Un modèle déprécié dont l'arrêt est daté ne peut pas rester le défaut d'un dépôt maintenu ; pdr-0092 a déjà inscrit `gpt-live-1.1` au programme.
- Changer la valeur par défaut, sans toucher au code, est exactement ce que prévoit la règle de configuration d'AGENTS.md § 2 ; le repli ne coûte qu'une ligne de `.env`.

## Options écartées
- **Garder `gpt-live-1` jusqu'à l'essai** : contraire à pdr-0092, qui vise `gpt-live-1.1`. Le risque d'un défaut non validé est couvert par le repli et par l'essai obligatoire avant 025.

## Conséquences
- [p-ar-stack](../architecture/stack.md), [p-ar-backend](../architecture/backend.md) et [p-ar-overview](../architecture/overview.md) : modèle `gpt-live-1.1`, repli `gpt-live-1`.
- [p-ar-security](../architecture/security.md) et [pdr-0094](pdr-0094-go-1-27-4-and-tool-versions-pinned.md) : montée d'`openai-go` en v4.2.0, livrée dans la même fonctionnalité (HTTPS exigé, [ma-openai-go-v4-migration]).
- [pdr-0012](pdr-0012-voice-provider-openai.md) : reste acceptée pour le fournisseur ; son choix du modèle est précisé ici (ligne d'Historique).
- [p-rm-open-questions](../roadmap/open-questions.md) : Q-97 reste ouverte ; elle ne conditionne que l'essai réel, pas ce défaut.

## Réexaminer si
- l'essai réel montre une régression de `gpt-live-1.1` sur la démo (délégation, « Stop », chevauchement, voix) : repli `gpt-live-1` puis nouvelle décision du porteur avant le 2027-06-01 ;
- OpenAI publie un autre snapshot GPT-Live ou change la date d'arrêt de `gpt-live-1` ;
- le porteur choisit un autre fournisseur (pdr-0012 serait alors remplacée).

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-05 | Défaut `VOICE_MODEL` passé à `gpt-live-1.1` par 023 (T01 rouge puis vert avec T12) ; acceptée comme décision contrainte et signalée au porteur ; essai réel en attente de Q-97 | Assistant (décision contrainte), sur délégation du porteur du 2026-10-29 |
| 2026-12-05 | [Q-97](../roadmap/open-questions.md) tranchée par le porteur (option 2) → [pdr-0099](pdr-0099-voice-instructions-gpt-live-1-1-template.md) : instructions vocales restructurées selon le gabarit de `gpt-live-1.1` sans changer les règles, puis l'essai réel unique de 023, puis la publication de 025. **Essai réel débloqué** (après la restructuration). [Q-99](../roadmap/open-questions.md) reste ouverte : réglage par le porteur à sa prochaine répétition. Décision inchangée ; défaut toujours non validé en réel jusqu'à l'essai | Benoît FONTAINE (porteur), conversation ; mise en forme : Assistant |

Pas d'archive brute (relevés : `specs/020-post-talk-knowledge-refresh/research.md` § 3, `specs/023-voice-gpt-live-1-1-openai-go-v4/status.md`).
