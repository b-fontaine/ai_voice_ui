---
id: rt-gpt-live-standby
title: GPT-Live — mode standby (inférence en pause, réveil à la parole)
tags: [openai, gpt-live, standby, webrtc, config, pricing, lifecycle]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/live-conversations, https://developers.openai.com/api/docs/changelog, https://developers.openai.com/api/docs/models/gpt-live-1.1, https://developers.openai.com/api/docs/models/gpt-live-1, https://pkg.go.dev/github.com/openai/openai-go/v4@v4.2.0/live]
links: [rt-gpt-live-session-config, rt-gpt-live-lifecycle, rt-gpt-live-sideband, rt-gpt-live-webrtc-session, rt-gpt-live-overview, ma-openai-go-v4-migration]
---
# GPT-Live : standby

Le **standby** garde la connexion WebRTC ouverte pendant l'inactivité, met l'inférence en pause et la reprend quand quelqu'un parle. Annoncé le 2026-11-19 pour `gpt-live-1` et `gpt-live-1.1`, en WebRTC (relevé le 2026-12-04).

## Configuration (champs de `session`, à la création)
```jsonc
{
  "session": {
    "model": "gpt-live-1.1",
    "wake_policy": {"type": "speech", "vad_threshold": 0.5},
    "idle_timeout_s": 20
  },
  "transport": {"type": "webrtc", "sdp": "<offre SDP>"}
}
```
- `wake_policy.type` : `speech` (seule valeur) ; l'inférence attend de la parole pour démarrer.
- `wake_policy.vad_threshold` : 0 à 1, défaut 0,5 ; plus haut = parole plus franche exigée. S'applique au premier réveil et après chaque pause ; indépendant de la détection de tour active.
- `idle_timeout_s` : entier de 5 à 60. Après autant de secondes sans transcript d'entrée ni de sortie, retour en standby. **Omis** : après le premier réveil, l'inférence reste active jusqu'à la fin de la session.
- SDK Go v4.2.0 : `live.MediaSessionConfigParam.WakePolicy` / `IdleTimeoutS` ([[ma-openai-go-v4-migration]]).

## Événements
- `session.resumed` : inférence prête, **y compris au premier réveil**.
- `session.paused` : le délai d'inactivité a arrêté l'inférence ; connexion et sideband restent ouverts.
- À écouter sur le sideband ([[rt-gpt-live-sideband]]) ou sur le data channel, si ses permissions d'événements les laissent passer ([[rt-gpt-live-session-config]]).

## Comportement et coût
- Laisser la piste micro **active** pendant le standby. Connexion et `session.id` inchangés.
- La première réponse à un énoncé court après une pause peut être plus lente.
- Facturation : 0,02 $/min en standby contre 0,05 $/min actif ([[rt-gpt-live-overview]]).

## ⚠️ Pièges
- `idle_timeout_s` sans `wake_policy` : le guide les présente séparément, le commentaire du SDK v4.2.0 lie la pause à « a speech wake policy ». Les fixer ensemble.
- Salutation d'ouverture (message `developer` dans `session.input`) avec `wake_policy` : le guide ne dit pas comment elles interagissent ; à tester (non vérifié le 2026-12-04).
- SIP : le commentaire du SDK v4.2.0 cite « WebRTC or SIP », le guide SIP n'en parle pas : non vérifié le 2026-12-04.
- Sortie audio du sideband pendant le standby (flux continu ou non) : non vérifié le 2026-12-04 ([[rt-gpt-live-output-level]]).
- Le compteur d'inactivité se base sur les transcripts : un bruit de fond transcrit peut empêcher la pause (déduction ; non vérifié le 2026-12-04).
