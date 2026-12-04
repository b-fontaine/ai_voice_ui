---
id: rt-gemini-session-limits
title: Gemini Live — durée, reprise de session, compression
tags: [gemini, live-api, session-resumption, context-compression, goaway]
status: verified
updated: 2026-12-04
sources: [https://aistudio.google.com/docs/live-api/session-management, https://aistudio.google.com/api-reference/live, https://pub.dev/packages/firebase_ai/versions/5.2.0]
links: [rt-gemini-firebase-ai-dart, rt-gemini-ephemeral-tokens, rt-graceful-close, rt-gemini-38-migration]
---
# Gemini Live : limites de session et reprise

Relu le 2026-12-04, sans différence par modèle indiquée. Sans compression, une session est limitée à **15 min en audio seul** et **2 min en audio + vidéo** ; au-delà, session et connexion sont fermées. Une **connexion** WebSocket dure **environ 10 min**. Une session longue exige donc la compression et la reprise de session.

**Compression de contexte**
- Champ `contextWindowCompression: { slidingWindow: {} }`, avec un seuil de déclenchement en tokens (`triggerTokens` dans le SDK Dart).
- Elle permet des sessions de durée illimitée.

**Reprise de session**
- Champ `sessionResumption` (`SessionResumptionConfig`) dans le setup.
- Le serveur envoie des `SessionResumptionUpdate` : garder le dernier handle.
- À la reconnexion, passer ce handle dans `SessionResumptionConfig.handle`.
- Le handle reste valable **2 h** après la fin de la dernière session.

**GoAway**
- Le message `GoAway` (`GoingAwayNotice` en Dart) contient `timeLeft`.
- Il annonce la coupure de la connexion, qui se termine en statut ABORTED : c'est le signal pour se reconnecter avec le handle.

**Fin de génération**
- `serverContent.generationComplete` : le modèle a fini de générer. Un tour interrompu n'en reçoit pas (`interrupted` puis `turnComplete`) ; en lecture temps réel, `turnComplete` arrive plus tard, après la fin de la lecture.
- `serverContent.interactionStatus` (`IN_PROGRESS` / `IDLE`, envoyé avec `turnComplete`) : à lire avec 4 Live en mode réflexion ([[rt-gemini-38-migration]]).
- `firebase_ai` 5.2.0 n'expose ni `generationComplete` ni `interactionStatus` dans `LiveServerContent`.

**Mise à jour en cours de session :** `gemini-4-live` accepte de nouvelles instructions système et de nouveaux outils sans reconnexion (`send_context_update`).

En Dart : `model.connect(sessionResumption: …)` ou `session.resumeSession(sessionResumption: …)` ; depuis 5.1.0, `resumeSession` rafraîchit les en-têtes App Check et Auth.

## ⚠️ Pièges
- La reconnexion doit être transparente pour l'UI : ne pas remettre l'état BLoC à zéro et garder le transcript.
- L'audio capté pendant la reconnexion est perdu, sauf s'il est mis en tampon (opinion).
