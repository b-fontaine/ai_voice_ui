---
id: rt-gpt-live-overview
title: GPT-Live (gpt-live-1.1) — fiche modèle
tags: [openai, gpt-live, voice-to-voice, pricing, models, deprecation, migration]
status: verified
updated: 2026-12-06
sources: [https://developers.openai.com/api/docs/models/gpt-live-1.1, https://developers.openai.com/api/docs/models/gpt-live-1, https://developers.openai.com/api/docs/deprecations, https://developers.openai.com/api/docs/changelog, https://developers.openai.com/api/docs/guides/live, https://developers.openai.com/api/docs/guides/live-prompting]
links: [rt-gpt-live-webrtc-session, rt-gpt-live-delegation, rt-openai-realtime-vs-live, rt-gpt-live-session-config, rt-gpt-live-standby, rt-gpt-live-decisions, rt-gpt-live-delegation-latency, rt-gpt-live-output-level, ma-openai-go-v4-migration]
---
# GPT-Live (`gpt-live-1.1`)

`gpt-live-1.1` est un modèle voix **full-duplex** (il écoute pendant qu'il parle). Le raisonnement et les outils sont **délégués** à un backend : un modèle Responses, Decisions, ou votre propre agent ([[rt-gpt-live-delegation]]).

Relevé le 2026-12-04 (page modèle, changelog, guides) :
- **Publié le 2026-11-19.** Snapshot unique `gpt-live-1.1`. C'est le modèle des guides GPT-Live et WebRTC.
- **Apport annoncé :** meilleure prononciation, accent et voix plus constants d'une langue à l'autre, transcription plus juste en conversation multilingue.
- **Modalités :** audio et texte en entrée comme en sortie. Pas d'image ni de vidéo.
- **Endpoint :** uniquement Live, `v1/live/sessions`. Pas de Realtime, Chat Completions ni Responses.
- **Fonctionnalités :** streaming et function calling. Pas de structured outputs.
- **Prix :** 0,05 $/min active ; **0,02 $/min en standby** (WebRTC, inférence en pause : [[rt-gpt-live-standby]]). Facturé à la durée réelle. Backend (modèle et outils) facturé à part.
- **Sessions concurrentes :** limite **distincte** de celle de `gpt-live-1` ; chiffres par palier non publiés sur la page (renvoi vers les limites de l'organisation).
- Knowledge cutoff et fenêtre propre à 1.1 : non vérifié le 2026-12-04 (absents de la page ; fenêtre de session de 128k : [[rt-gpt-live-lifecycle]]).

**Transports :** WebRTC (recommandé pour navigateur, mobile et serveur), WebSocket, SIP, sideband serveur ; partenaires LiveKit, Twilio, Telnyx, Bandwidth, Daily/Pipecat.

## Passer de `gpt-live-1` à `gpt-live-1.1`
- Le changelog : 1.1 s'utilise « in an existing Live session configuration » : même endpoint, mêmes champs de session ; seul `model` change (immuable : nouvelle session).
- **Prompt :** le guide Live prompting part d'un gabarit pour 1.1 (sections `Backchannel policy`, `Interruption policy`, `Delegation policy`, délégation décrite en langage clair). Relu le 2026-12-05 : aucun titre markdown, des lignes en texte brut « libellé: » précédées d'un bloc d'identité sans libellé et suivies de deux lignes de clôture ; garder les libellés, personnaliser le texte ; écrire le prompt « in the language you want the assistant to speak ». Pour `gpt-live-1`, il faut écrire `Generate <|SpawnThinking|>` / `Do not generate <|SpawnThinking|>` à la place de « Delegate / Do not delegate ». Un prompt écrit pour 1 doit donc être relu.
- Voix : le guide n'en distingue pas par modèle ([[rt-gpt-live-session-config]]). Standby : annoncé pour les deux modèles en WebRTC ([[rt-gpt-live-standby]]).
- SDK Go : constantes `gpt-live-1` et `gpt-live-1.1` dans `openai-go` v4 ([[ma-openai-go-v4-migration]]).
- Latence de délégation, niveaux audio et comportement au barge-in de 1.1 : non vérifié le 2026-12-04 ; les mesures existantes portent sur `gpt-live-1` ([[rt-gpt-live-delegation-latency]], [[rt-gpt-live-output-level]]).
- **Essai réel du 2026-12-06** (`gpt-live-1.1`, WebRTC créé par un backend avec sideband, un client Go jetable, 28 s facturées, une question parlée) : session `active` 1,6 s après la création ; le modèle délègue sur une demande de préparation de release avec des instructions au gabarit ci-dessus (écrites en français) ; l'audio du modèle arrive ; son commentaire reprend fidèlement les chiffres reçus du backend ; fermeture `close_requested` ; une trame `session.started` est la seule sans traitement dans l'adaptateur. Non essayé : barge-in, niveaux audio, délégation d'une demande hors sujet, client Flutter.

## Historique : `gpt-live-1`
- Relevé le 2026-10-26 : seul modèle GPT-Live ; 0,05 $/min ; sessions concurrentes 50 (Build), 300 (Launch), 500 (Grow), pas de free tier ; knowledge cutoff 2025-07-31.
- **Déprécié le 2026-12-01, arrêt le 2027-06-01**, remplaçant `gpt-live-1.1` (page des dépréciations). Il reste servi d'ici là, standby compris.

## ⚠️ Pièges
- GPT-Live **n'est pas** un modèle Realtime : `wss://…/v1/realtime?model=gpt-live-1.1` ne fonctionne pas ([[rt-openai-realtime-vs-live]]).
- Durée maximale d'une session : non chiffrée dans la doc ; mesurée le 2026-10-29 sur `gpt-live-1` : `expires_at` à +7199 s, soit **2 h** ([[rt-gpt-live-lifecycle]]).
- WebRTC : 15 s facturées à l'initialisation, puis créditées sur la durée réelle ([[rt-gpt-live-webrtc-session]]).
- Garder le nom du modèle en configuration : l'arrêt de `gpt-live-1` impose un changement de valeur, pas de code.
