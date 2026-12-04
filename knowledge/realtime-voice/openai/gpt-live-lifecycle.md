---
id: rt-gpt-live-lifecycle
title: GPT-Live — cycle de vie et événements
tags: [openai, gpt-live, events, lifecycle, data-channel, standby]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/live-conversations, https://developers.openai.com/api/docs/guides/voice-webrtc?api=live, https://developers.openai.com/api/docs/guides/live-delegation]
links: [rt-gpt-live-webrtc-session, rt-gpt-live-overview, rt-gpt-live-standby, rt-graceful-close, rt-transcription, rt-barge-in, rt-gpt-live-output-level, rt-gpt-live-delegation-latency, rt-gpt-live-decisions]
---
# GPT-Live : cycle de vie

Relu le 2026-12-04 (guide « Live conversations », même protocole pour `gpt-live-1` et `gpt-live-1.1`) :
1. Création : requête HTTP en WebRTC (la réponse porte l'id de session), `session.start` en WebSocket.
2. Le serveur envoie `session.started` (`session.id`).
3. Commandes et conversation ; avec le standby, alternance `session.resumed` / `session.paused` ([[rt-gpt-live-standby]]).
4. Le client installe l'écoute de `session.closed`, envoie `session.close`, cesse d'envoyer du travail, et **garde le transport ouvert**.
5. Le serveur envoie `session.closed`, qui confirme la finalisation. Si le transport se ferme avant, noter la finalisation comme non confirmée.

En WebRTC, attendre `session.started` sur le data channel avant toute commande applicative.

## Événements client
Chacun porte un `event_id`, renvoyé en `client_event_id` dans l'accusé ou l'erreur.
- `session.instructions.append` : consignes de confiance de l'application. Elles peuvent interrompre la parole en cours.
- `session.thinking.append` : contexte factuel, non prononcé immédiatement.
- `session.commentary.append` : contenu que le modèle peut dire, éventuellement en paraphrasant.
- `session.input_audio.mute` / `unmute` : coupe ou rétablit le micro côté serveur, sans fermer la session (accusés `session.input_audio.muted` / `unmuted`). Ne coupe pas la sortie du modèle.
- `session.input_audio.append` : audio d'entrée, WebSocket seulement.
- `session.update` : uniquement pour les réglages `delegation.responses`.
- `session.close`.

## Événements serveur
- `session.started`, `session.updated`, et les accusés `session.{instructions,thinking,commentary}.appended`.
- `session.input_transcript.delta` (utilisateur) et `session.output_transcript.delta` (assistant) : `event_id`, `delta`, `start_ms`, `end_ms` (ms depuis le début de session).
- `session.usage.updated` : `usage.seconds` (cumul) et `context_window.usage_ratio`. Fréquence non documentée ; environ **toutes les 15 s** dans un essai du 2026-10-29.
- `session.paused` / `session.resumed` : standby.
- `session.closed` : `usage.seconds` final, `reason` et un snapshot.
- `response.event` (délégation `responses`), `decision.event` (Decisions : [[rt-gpt-live-decisions]]).
- `error` : `type`, `code` (peut être `null`), `message`, `param` et `client_event_id`.

**Raisons de clôture :** `close_requested`, `expired` (limite de durée atteinte), `content` (filtre de sécurité), `remote_hangup`, `connection_lost`.

## ⚠️ Pièges
- La doc ne mentionne **aucun** événement « tour terminé », « fin d'audio » ou « interruption ». Les deltas de transcript n'ont pas d'item ID : c'est à l'app de les regrouper.
- Les accusés `*.appended` confirment l'injection du contexte, **pas** que la phrase a été prononcée.
- La modération peut couper l'audio de l'assistant jusqu'à la fin de sa phrase en cours (événement `error`) sans fermer la session ; d'autres cas ferment la session.
- Durée : non chiffrée dans la doc ; `session.expires_at` à **+7199 s (2 h)** dans un essai du 2026-10-29 sur `gpt-live-1` (champ absent du guide relu ; non vérifié le 2026-12-04 sur `gpt-live-1.1`).
- Fenêtre de contexte de 128k tokens (instructions, texte et tokens audio hors transcript). Au-delà de 90 %, un moteur de remplacement reprend dans la même session avec les instructions et ≤ 8 192 tokens d'historique (messages récents et résumé) : garder faits et état de tâche dans l'application.
- Mesure du 2026-10-29 (`gpt-live-1`) : `usage_ratio` monte d'environ 0,00035 par seconde de parole continue (essai de 60 s) ; extrapolation pessimiste ~94 % à 45 min. Surveiller `usage_ratio` et prévoir de clore ou relancer la session avant 90 %.
- Facturation : 0,05 $/min actif, 0,02 $/min en standby ([[rt-gpt-live-overview]]) ; WebRTC : 15 s facturées à l'initialisation puis créditées.
