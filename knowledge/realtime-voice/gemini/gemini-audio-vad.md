---
id: rt-gemini-audio-vad
title: Gemini Live — formats audio, VAD, interruption, transcription, voix
tags: [gemini, live-api, audio, vad, barge-in, transcription, voices]
status: verified
updated: 2026-12-04
sources: [https://aistudio.google.com/docs/live-api/capabilities, https://aistudio.google.com/api-reference/live, https://pub.dev/packages/firebase_ai/versions/5.2.0]
links: [rt-barge-in, rt-transcription, rt-gemini-firebase-ai-dart, rt-echo-cancellation, rt-gemini-38-migration]
---
# Gemini Live : audio et tour de parole

Relu le 2026-12-04 (guide capabilities, référence WebSocket, archive `firebase_ai` 5.2.0).

**Formats audio :** PCM 16 bits little-endian brut. Entrée nativement 16 kHz (`audio/pcm;rate=16000`), rééchantillonnée si besoin ; sortie **toujours 24 kHz**.

**VAD automatique** (`realtimeInputConfig.automaticActivityDetection`, actif par défaut)
- `disabled`, `startOfSpeechSensitivity` / `endOfSpeechSensitivity`, `prefixPaddingMs` (0 peut couper les débuts de mots).
- `silenceDurationMs` : environ 800 ms par défaut ; recommandé **500 à 800 ms**. 100 à 200 ms fragmentent les phrases, 2 000 ms ou plus ajoutent de la latence (l'exemple de code de la page utilise pourtant 100).
- Envoyer `audioStreamEnd` si le flux micro s'interrompt plus d'une seconde (vide l'audio en cache).
- **Hybride :** VAD client qui envoie `audioStreamEnd` en fin de parole, VAD serveur en filet de sécurité.

**VAD manuel** (`disabled: true`)
- Le client envoie `activityStart` / `activityEnd` ; le serveur n'ajoute ni tampon avant la parole ni tolérance au silence : seuil de fin de parole côté client d'au moins 500 ms.
- Dart : `sendStartActivityRealtime()` / `sendStopActivityRealtime()`. Adapté au push-to-talk.
- Dart 5.2.0 : `LiveGenerationConfig.realtimeInputConfig` → `RealtimeInputConfig(automaticActivityDetection: ActivityDetectionConfig(disabled, startSensitivity, endSensitivity, prefixPaddingMS, silenceDurationMS), activityHandling, turnCoverage)`.

**Signaux serveur**
- `serverContent.interrupted` (Dart : `LiveServerContent.interrupted`) : génération annulée ; le client doit **arrêter la lecture et vider sa file audio**. Les appels de fonction en attente sont abandonnés ([[rt-gemini-function-calling]]).
- `voiceActivity` (`type` : `ACTIVITY_START` / `ACTIVITY_END`, `audioOffset` depuis le début du flux) : VAD serveur détecté, sans champ de setup documenté. Dart 5.2.0 : `LiveServerVoiceActivity(type, audioOffset)`, `VoiceActivityType`.

**Transcription**
- Activer `inputAudioTranscription: {}` et `outputAudioTranscription: {}` ; lire `inputTranscription.text` et `outputTranscription.text`.
- Entrée : `customVocabulary` jusqu'à 1 000 termes (meilleurs résultats vers 100).

**Voix et langue**
- Voix prédéfinie via `speechConfig.voiceConfig.prebuiltVoiceConfig.voiceName` (exemple : `Kore`). 30 voix sur 3.8, 3.1 et 2.5 ; plus de 2 000 sur 4 Live ([[rt-gemini-38-migration]]). 99 langues.
- `speechConfig.languageCode` (BCP-47) sur 4 Live et 3.8 Live ; sans lui, les voix prédéfinies passent en `en-US`. Les modèles 2.5 native audio choisissent la langue seuls : contraindre par l'instruction système (« Réponds toujours en français »).

## ⚠️ Pièges
- Le Live API ne documente aucun AEC : avec un pipeline PCM maison, le haut-parleur peut réentrer dans le micro et déclencher de fausses interruptions (opinion). Voir [[rt-echo-cancellation]].
- Fenêtre de contexte : 128k tokens pour les modèles à sortie audio native, 32k pour les autres modèles Live.
