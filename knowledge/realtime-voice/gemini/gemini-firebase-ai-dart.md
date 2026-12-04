---
id: rt-gemini-firebase-ai-dart
title: firebase_ai (Dart) — API Live
tags: [gemini, firebase-ai-logic, dart, flutter, websocket, packages]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/firebase_ai/versions/5.2.0, https://pub.dev/packages/firebase_ai/changelog, https://firebase.google.com/docs/ai-logic/live-api, https://firebase.google.com/docs/ai-logic/app-check]
links: [rt-gemini-live-models, rt-gemini-function-calling, rt-gemini-session-limits, rt-gemini-audio-vad, ma-package-versions]
---
# `firebase_ai` : Live API en Dart

**Version :** `firebase_ai` 5.2.0 (pub.dev, 2026-11-16, dernière au 2026-12-04) ; Flutter ≥ 3.44.0, Dart ^3.12. CHANGELOG et code de l'archive relus le 2026-12-04.
**Plateformes :** Android, iOS, macOS, web. **Pas de Windows ni de Linux.** Live API de Firebase AI Logic en **Preview** (pas de SLA).
**Transport :** WebSocket avec état (pas de WebRTC).
**Fabriques :** `FirebaseAI.googleAI()` (Developer API) et `FirebaseAI.agentPlatform()` (ex-`vertexAI`, renommée en 3.15.0 ; le renommage en « Gemini Enterprise » de 5.0.0 a été annulé dans la même version).

```dart
final model = FirebaseAI.googleAI().liveGenerativeModel(
  model: 'gemini-3.1-flash-live-preview',     // injecté par configuration
  liveGenerationConfig: LiveGenerationConfig(
    responseModalities: [ResponseModalities.audio],
    speechConfig: SpeechConfig(voiceName: 'Kore', languageCode: 'fr-FR'),
    inputAudioTranscription: AudioTranscriptionConfig(),
    outputAudioTranscription: AudioTranscriptionConfig(),
    contextWindowCompression: ContextWindowCompressionConfig(/* slidingWindow */),
  ),
  tools: [...],            // fixés à la création du modèle
);
final session = await model.connect(/* sessionResumption: SessionResumptionConfig(...) */);
unawaited(_listen(session.receive()));   // boucle de réception EN PARALLÈLE
await session.sendAudioRealtime(InlineDataPart('audio/pcm', chunk));
```

**`LiveSession` :** `sendAudioRealtime`, `sendVideoRealtime`, `sendTextRealtime` ; VAD manuel `sendStartActivityRealtime`, `sendStopActivityRealtime` ; `send(input:, turnComplete:)`, `sendToolResponse(List<FunctionResponse>)` ; `receive()`, `resumeSession(sessionResumption:)`, `close()`.

**Messages reçus** (`LiveServerMessage` est `sealed`, avec une variante privée pour les messages inconnus) :
- `LiveServerContent` : `modelTurn`, `turnComplete`, `interrupted`, `inputTranscription`, `outputTranscription`
- `LiveServerToolCall`, `LiveServerToolCallCancellation`
- `GoingAwayNotice`, `SessionResumptionUpdate`
- `LiveServerVoiceActivity` (`type`, `audioOffset`), ajouté en 5.2.0 ([[rt-gemini-audio-vad]])

**Changements notables depuis 5.0 :** 5.0.0 garde `receive()` ouvert sur un message serveur inconnu (cassant) ; 5.1.0 rafraîchit App Check et Auth à chaque `resumeSession` ; 5.2.0 expose l'activité vocale.

## ⚠️ Pièges
- Un `switch` sur `LiveServerMessage` doit avoir un cas par défaut, à cause de la variante privée.
- L'exemple officiel enchaîne deux `await for` : la réception ne démarre qu'à la fin de l'enregistrement. Lancer `receive()` en parallèle.
- La 5.2.0 n'expose ni `behavior: NON_BLOCKING` sur `FunctionDeclaration`, ni `scheduling` sur `FunctionResponse`, ni `generationComplete` ([[rt-gemini-function-calling]]).
- Pas de `UsageMetadata` côté Firebase pour le Live, et pas de Count Tokens.
- App Check est appliqué automatiquement à Firebase AI Logic dans tous les projets depuis le 2026-11-02 : prévoir le fournisseur de debug en local.
- Le micro et le haut-parleur sont hors du SDK : `record` + lecteur PCM, avec un AEC à gérer soi-même ([[rt-echo-cancellation]]).
