---
id: rt-gpt-live-webrtc-session
title: GPT-Live — créer une session WebRTC (relais SDP backend)
tags: [openai, gpt-live, webrtc, sdp, backend, security]
status: verified
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/guides/voice-webrtc?api=live, https://developers.openai.com/api/docs/guides/live]
links: [rt-gpt-live-output-level, rt-gpt-live-lifecycle, rt-gpt-live-standby, rt-gpt-live-session-config, ma-backend-sdk-go, ma-openai-go-v4-migration, rt-ephemeral-keys, rt-flutter-webrtc-gpt-live-connect, rt-gpt-live-sideband, proto-rtc-transport-choice]
---
# GPT-Live : session WebRTC via relais SDP

Le client n'appelle **jamais** OpenAI directement :
1. Il génère une offre SDP.
2. Il l'envoie à **son propre** backend (celui de l'application).
3. Le backend appelle `POST https://api.openai.com/v1/live/sessions` avec la clé projet, puis renvoie la réponse SDP au client.

La doc GPT-Live (relue le 2026-12-04) **ne décrit aucun jeton éphémère / client secret** : « Keep the key and session configuration on your trusted server. » Les jetons éphémères n'existent que côté API Realtime.

```jsonc
// Corps JSON envoyé par le backend (exemple du guide au 2026-12-04)
{
  "session": {
    "model": "gpt-live-1.1",
    "instructions": "...",
    "delegation": {
      "type": "responses",
      "responses": {
        "model": "gpt-5.6-terra",
        "tools": [{"type": "web_search"}],
        "tool_choice": "auto"
      }
    }
  },
  "transport": {"type": "webrtc", "sdp": "<offre SDP du client>"}
}
// Réponse 201 : { "session": {"id": "live_..."}, "transport": {"type": "webrtc", "sdp": "<answer>"} }
```
Champs facultatifs utiles en WebRTC : standby (`wake_policy`, `idle_timeout_s` : [[rt-gpt-live-standby]]) et permissions du data channel (`client.data_channel` : [[rt-gpt-live-session-config]]).

Côté client (ordre de l'exemple officiel) :
1. Ajouter la piste micro.
2. Créer le data channel `oai-events` et ses écouteurs **avant** `createOffer()`.
3. `setLocalDescription`, puis **attendre la fin de la collecte ICE** (timeout 10 s dans l'exemple) avant d'envoyer l'offre.
4. Appliquer `transport.sdp` comme `remoteDescription` (type `answer`), puis attendre `session.started` sur le data channel.

**Vérifié le 2026-10-29 (essais réels, `gpt-live-1`, `openai-go` v3) :**
- Le **SDK suffit**, sans POST brut : `client.Live.New` avec `Session` et `Transport` ; la réponse porte `Session.ID` et `Transport.Sdp`. Inchangé en v4 ([[ma-openai-go-v4-migration]]).
- Création en **0,6 à 1,05 s**. Un client **sans aucune clé** (client pion, ou page web servie en 127.0.0.1) ouvre une session via le relais.
- `session.started` porte `session.expires_at` à **+7199 s : une session dure au plus 2 h** ([[rt-gpt-live-lifecycle]]).
- Non refait sur `gpt-live-1.1` (non vérifié le 2026-12-04).

**Facturation :** 15 s sont facturées à l'initialisation, puis créditées sur la durée réelle (pas 15 s de plus). **Bonus du relais :** le backend garde `session.id` et peut s'attacher en sideband ([[rt-gpt-live-sideband]]).

## ⚠️ Pièges
- Ne pas mettre `audio.format` : il est négocié par SDP.
- Ne pas envoyer `session.start` sur le data channel : la requête HTTP démarre déjà la session.
- Protéger la route relais : auth utilisateur, vérification d'origine, quotas, taille du corps. Exemples OpenAI : 403 si l'origine est inattendue, 400 si le SDP manque, 413 si le corps est trop gros (Go), 502 si la création échoue sans statut amont.
- `session.id` est un identifiant opaque : ne pas le parser.
