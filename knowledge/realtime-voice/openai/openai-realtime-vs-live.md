---
id: rt-openai-realtime-vs-live
title: OpenAI — API Realtime vs GPT-Live
tags: [openai, realtime-api, gpt-live, comparison, gpt-realtime]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/voice-webrtc?api=realtime, https://developers.openai.com/api/docs/guides/voice-webrtc?api=live, https://developers.openai.com/api/docs/guides/realtime-conversations, https://developers.openai.com/api/docs/guides/voice-sip?api=live, https://developers.openai.com/api/docs/deprecations]
links: [rt-gpt-live-overview, rt-gpt-live-delegation, rt-ephemeral-keys, rt-barge-in, proj-avw-voice-runners, proto-rtc-transport-choice, rt-provider-abstraction]
---
# Realtime (`gpt-realtime-*`) vs GPT-Live (`gpt-live-1.1`)

Ce sont **deux API distinctes**. Le code `openai_realtime.dart` d'ai_voice_widget (`/v1/realtime/calls`, `gpt-realtime-1.5`) n'est **pas** réutilisable tel quel pour GPT-Live. Relu le 2026-12-04.

| | Realtime | GPT-Live |
|---|---|---|
| Modèle (exemples doc) | `gpt-realtime-2.1` | `gpt-live-1.1` (`gpt-live-1` déprécié : [[rt-gpt-live-overview]]) |
| WebRTC | `POST /v1/realtime/calls` (multipart `sdp` + `session`) | `POST /v1/live/sessions` (JSON `session` + `transport`) |
| WebSocket | `wss://…/v1/realtime?model=…` | `wss://…/v1/live/sessions` (modèle passé dans `session.start`) |
| Auth client | Relais SDP **ou** clé éphémère `POST /v1/realtime/client_secrets` (champ `value`) | Relais SDP backend uniquement |
| Outils | Le modèle émet un `function_call` ; on répond par `conversation.item.create` + `response.create` | Délégation `client`, `responses` ou `decisions` ([[rt-gpt-live-delegation]]) |
| Tour de parole | `turn_detection` (`semantic_vad`…, `null` = sans VAD), `interrupt_response`, `create_response` | Géré par le modèle ; seul le réveil du standby a un seuil (`wake_policy.vad_threshold`) |
| Voix | `audio.output.voice` (`marin` ou `cedar` recommandées) | `audio.output.voice`, `marin` par défaut (voix FR : `brise`, `sillage`) |
| Session max | 60 min | Non chiffrée (`expired`) ; 2 h mesurées ; SIP : appel connecté limité à 2 h |

Dépréciations du 2026-12-01 (arrêt le 2027-06-01) : `gpt-realtime-2` → `gpt-realtime-2.1`, `gpt-live-1` → `gpt-live-1.1`.

Événements Realtime utiles pour l'interruption :
- `input_audio_buffer.speech_started`
- `response.cancel` ; la réponse annulée se termine par `response.done` avec `response.status: "cancelled"` (pas d'événement `response.cancelled`)
- `conversation.item.truncate`
- `output_audio_buffer.clear` (WebRTC/SIP, push-to-talk)

En WebRTC, le serveur tronque lui-même l'audio non joué (relevé du 2026-10-26, non vérifié le 2026-12-04).

## ⚠️ Pièges
- Ne pas mélanger les noms d'événements. Realtime : `response.output_audio_transcript.delta`. GPT-Live : `session.output_transcript.delta`.
- Pour garder les deux fournisseurs OpenAI, prévoir deux runners derrière la même interface (voir [[rt-provider-abstraction]]).
