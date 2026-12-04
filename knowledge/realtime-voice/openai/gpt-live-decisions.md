---
id: rt-gpt-live-decisions
title: GPT-Live — Decisions natif (délégation decisions et déclencheurs)
tags: [openai, gpt-live, decisions, delegation, triggers, events]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/decisions-voice, https://developers.openai.com/api/docs/changelog, https://pkg.go.dev/github.com/openai/openai-go/v4@v4.2.0/live]
links: [rt-gpt-live-delegation, rt-gpt-live-session-config, rt-gpt-live-lifecycle, ma-openai-go-v4-migration]
---
# GPT-Live : Decisions

Depuis le 2026-10-15, GPT-Live peut appeler l'API **Decisions** (questions à réponse fermée posées à un modèle texte) de deux façons : en **délégation native** (`delegation.type: "decisions"`) ou par **déclencheurs** sur les transcripts. Relevé le 2026-12-04 sur le guide « Decisions voice » ; non essayé en réel.

## Délégation `decisions`
```json
{"model": "gpt-live-1",
 "delegation": {"type": "decisions",
   "decisions": {"model": "gpt-6-luna",
     "questions": [{"type": "choice", "name": "needs_response",
       "instructions": "Choose yes if the request goes beyond cabin controls.",
       "choices": [{"value": "yes"}, {"value": "no"}]}]}}}
```
- Les `instructions` de session disent **quand** déléguer ; celles de chaque question disent **quoi** répondre. Live envoie le transcript à Decisions lui-même.
- Type fixé pour la session. Garder `delegation.id` de `session.delegation.created`.
- Accusé vocal automatique : `acknowledgement_delay_ms` vaut **400 par défaut en session Decisions** (0 ailleurs ; commentaire du SDK v4.2.0).
- Types de questions dans le SDK : Choice, Predicate, Score ([[ma-openai-go-v4-migration]]) ; le guide ne montre que `choice`.

## Déclencheurs (`session.triggers`)
- Entrées `{type: "decisions", event_type: "session.input_transcript.delta" | "session.output_transcript.delta", decisions: {questions: […]}}`. Au plus un par type d'événement (SDK).
- Ils tournent **indépendamment** de la délégation : réagir pendant que l'utilisateur parle, ou à ce que Live dit.
- En `session.update` : omettre `triggers` garde la configuration, une liste la remplace, une liste vide les désactive (SDK).

## Événements et ordre
- `decision.event` : `delegation_id`, `trigger_id`, `source_event_type`, `source_event_id`, `event` ; réponses dans `event.decision.answers` quand `event.type` vaut `decision.completed` (`type`, `name`, `choice`).
- Client → `decision.item.create` (ajoute du contexte), accusé `decision.item.created` ; attendre cet accusé avant `session.commentary.append` vers Live.
- Après un `session.update`, attendre `session.updated` avant d'ajouter un item.
- Les résultats peuvent arriver **dans le désordre** : rapprocher `source_event_id` du delta de transcript, garder le plus récent par sens. Une réponse `none` ne déclenche rien.

## ⚠️ Pièges
- Permissions : `api.decisions.write` (et `api.responses.write` pour les appels Responses du serveur). Pas d'en-tête alpha.
- Data channel filtré : laisser passer `session.delegation.created`, `decision.event` et le transcript de chaque déclencheur, sinon rien n'arrive.
- Le guide ne montre que `gpt-live-1` et ne couvre pas le sideband : Decisions avec `gpt-live-1.1` ou par le sideband : non vérifié le 2026-12-04.
