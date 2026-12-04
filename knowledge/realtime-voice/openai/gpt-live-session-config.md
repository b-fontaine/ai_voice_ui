---
id: rt-gpt-live-session-config
title: GPT-Live — configuration de session et voix
tags: [openai, gpt-live, voices, config, french, standby]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/live-conversations, https://developers.openai.com/api/docs/changelog, https://pkg.go.dev/github.com/openai/openai-go/v4@v4.2.0/live]
links: [rt-gpt-live-overview, rt-gpt-live-delegation, rt-gpt-live-standby, rt-gpt-live-decisions, ma-openai-go-v4-migration]
---
# GPT-Live : configuration de session

Les champs de `session` sont fixés à la création. Sauf `delegation.responses` (et `triggers`, selon le SDK), ils sont **immuables** : pour les changer, ouvrir une nouvelle session. Relu le 2026-12-04 (guide « Live conversations », SDK `openai-go` v4.2.0).

| Champ | Détail |
|---|---|
| `model` | `gpt-live-1.1` (courant) ou `gpt-live-1` (déprécié, arrêt le 2027-06-01 : [[rt-gpt-live-overview]]). Requis, dans la config, jamais en paramètre d'URL. |
| `instructions` | ≤ 16 384 tokens ; vide → défauts serveur. Compléter avec `session.instructions.append`. |
| `input` | Historique texte : ≤ 128 messages et 8 192 tokens. Rôles `developer`, `user`, `assistant`. |
| `audio.output.voice` | Nom de voix intégrée ou objet de voix personnalisée (son id). `marin` par défaut. |
| `audio.format` | WebSocket uniquement. À omettre en WebRTC et SIP. |
| `delegation` | `client` (omis ou `null`), `responses` ou `decisions` ([[rt-gpt-live-delegation]]). |
| `store` | `false` par défaut. `true` permet le fork et le téléchargement de l'enregistrement. Incompatible avec ZDR. |
| `wake_policy`, `idle_timeout_s` | Standby, WebRTC ([[rt-gpt-live-standby]]). |
| `client.data_channel` | Permissions d'événements du frontend WebRTC non fiable (`allowed_client_events`, `allowed_server_events`) ; sans effet sur le sideband (SDK ; absent du guide). |
| `triggers` | Déclencheurs Decisions sur les transcripts ([[rt-gpt-live-decisions]]). |
| `safety_identifier` | Identifiant stable de l'utilisateur final, pour la détection d'abus (SDK). |

**Voix (guide, 2026-12-04)** ; le guide ne les distingue pas par modèle :
- FR : `brise`, `sillage` (`brise` acceptée en essai réel le 2026-10-29, sur `gpt-live-1`)
- EN : pearl, quartz, ripple, halo, vesper, willow, stone, gleam, meridian, beacon, delta, cinder
- ES : calandria, compas, hornero, luciernaga, destello
- PT : bossa, tempo · DE : nuri, juni, flitz · HI : nira · JA : harema, shida · KO : noeul
- **Voix personnalisée** créée depuis une description texte (API ou Playground, depuis le 2026-10-16) : création gratuite, parole facturée comme une session ; réutilisable dans les sessions GPT-Live.

**Reprise de conversation :** deux voies documentées.
- **Fork** d'une session stockée (`store: true`, enregistrement finalisé, conservé 30 jours, stockage activé pour le projet, indisponible en ZDR) : `POST /v1/live/sessions/{source_session_id}/fork` (WebRTC, nouvelle offre SDP) ou `wss://…/fork` (WebSocket). Nouveau `session.id`. Hérite du modèle, des instructions et de l'historique ; on peut redéfinir `store`, les réglages Responses et les permissions du client.
- Sinon, nouvelle session avec l'historique texte dans `input`.

## ⚠️ Pièges
- Changer de voix en cours de session est impossible. Prévoir le choix de voix **avant** la connexion, dans la config de l'agent vocal.
- `session.update` hors `delegation.responses` est rejeté (`immutable_field_update`), et seulement si la session délègue déjà en `responses`. N'envoyer que les réglages à changer.
- L'énumération `BuiltInVoice` du SDK Go v4.2.0 ne contient pas `brise` ni `sillage` : passer la voix par `OfString` ([[ma-openai-go-v4-migration]]).
