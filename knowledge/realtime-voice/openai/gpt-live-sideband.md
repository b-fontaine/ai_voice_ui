---
id: rt-gpt-live-sideband
title: GPT-Live — contrôle serveur (sideband attach)
tags: [openai, gpt-live, backend, websocket, tools, security, multi-agent]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/voice-server-controls?api=live, https://developers.openai.com/api/docs/guides/voice-sip?api=live, https://developers.openai.com/api/docs/guides/live-conversations, https://developers.openai.com/api/docs/guides/live]
links: [ma-backend-sdk-go, ma-openai-go-v4-migration, rt-gpt-live-webrtc-session, rt-gpt-live-delegation, rt-gpt-live-standby, rt-gpt-live-output-level, rt-ephemeral-keys, ma-target-architecture, ma-where-to-run-agents]
---
# GPT-Live : le client porte l'audio, le serveur porte la logique

Un serveur peut s'attacher à une session déjà créée (WebRTC par relais SDP backend : [[rt-gpt-live-webrtc-session]], ou SIP) via :
`wss://api.openai.com/v1/live/sessions/{session_id}/attach`

Relu le 2026-12-04 (guide « Server controls », mode Live) :
- **Authentification :** `Authorization: Bearer <clé>` depuis le serveur, avec le **même projet** que celui qui a créé ou accepté la session, et les mêmes en-têtes de connexion qu'à la création.
- **`session_id` :** `session.id` de la réponse de `POST /v1/live/sessions` (WebRTC, SIP sortant) ou `data.session_id` du webhook (SIP entrant), tel quel, préfixe compris.
- **Démarrage :** ne pas envoyer `session.start`.
- **Rejeu à l'attache :** les événements des **3 dernières secondes** sont rejoués. Dédoublonner par `event_id` ; l'audio reflété n'en a pas.

**Ce que le serveur peut envoyer :**
- `session.update` (seulement les réglages permis par le mode de délégation en cours) et les `session.*.append` (`delegation_id: null` pour un contexte de session)
- `response.item.create` puis `response.create`, pour renvoyer les résultats d'outils (délégation `responses`)
- `session.input_audio.mute` / `unmute` (ne coupe pas la sortie)
- `session.close`

**Ce que le serveur reçoit :**
- les transcripts, les événements de délégation et les événements Responses imbriqués
- une copie de l'audio : `session.input_audio.append` (`audio`) et `session.output_audio.delta` (`delta`, `start_ms`, `end_ms`), en PCM16LE mono 24 kHz base64 quel que soit le transport principal ([[rt-gpt-live-output-level]])
- `session.paused` / `session.resumed` si le standby est configuré (guide « Live conversations » : [[rt-gpt-live-standby]])
- les accusés `*.appended` et `session.closed`

**Dans une architecture « agent vocal + orchestrateur backend »** (opinion) : l'orchestrateur attache le sideband et traite la délégation `client` ([[rt-gpt-live-delegation]]). Outils, autorisations, règles métier et credentials restent côté serveur ; le client (ex. Flutter) ne gère que l'audio et le rendu A2UI ([[ma-target-architecture]]).

**SDK Go :** connexion, raccrochage et types de délégation dans `openai-go` v4 : [[ma-openai-go-v4-migration]] (v4 exige HTTPS, y compris pour un faux serveur de test en `127.0.0.1`).

## ⚠️ Pièges
- Pour terminer : `session.close`, attendre `session.closed`, puis fermer le WebSocket. Il existe aussi `POST /v1/live/sessions/{session_id}/hangup` (sans corps, `200 OK` à corps vide ; documenté dans le guide SIP).
- **Moment de l'attache (vérifié le 2026-10-29, un essai, `openai-go` v3) :** l'attache a réussi dès la 1ʳᵉ tentative, ~0,6 s après `Live.New`, **avant** que le client ait reçu l'answer SDP : elle ne demande pas un WebRTC établi. Garder une attache en arrière-plan avec tentatives bornées (5 × 500 ms dans le spike), pour ne pas retarder l'answer.
- Une session créée dont le sideband n'a pas pu s'attacher reste facturée tant qu'elle n'est pas raccrochée : appeler `Hangup` aussi quand le sideband se coupe sans `session.closed` ([[ma-backend-sdk-go]]).
- Client et serveur peuvent tous deux répondre à un appel d'outil ou injecter du contexte : désigner **un seul** propriétaire par appel et par mise à jour, sinon doublons rejetés ou action exécutée deux fois.
- Après une reconnexion, le rejeu de 3 s peut redélivrer une délégation déjà traitée : idempotence par `event_id` / `delegation.id`.
- `wss://…/v1/realtime?call_id=…` est le sideband de l'**ancienne** API Realtime, pas celui de GPT-Live.
