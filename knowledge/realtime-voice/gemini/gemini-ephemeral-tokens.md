---
id: rt-gemini-ephemeral-tokens
title: Gemini Live — jetons éphémères
tags: [gemini, live-api, security, ephemeral-token, auth]
status: verified
updated: 2026-12-04
sources: [https://aistudio.google.com/docs/live-api/ephemeral-tokens, https://firebase.google.com/docs/ai-logic/app-check, https://pub.dev/packages/firebase_ai/versions/5.2.0]
links: [rt-ephemeral-keys, rt-gemini-session-limits, rt-gemini-live-models]
---
# Jetons éphémères Gemini (API directe, hors Firebase)

Relu le 2026-12-04. Les jetons éphémères sont des jetons courts. Ils permettent au client de se connecter en WebSocket au Live API **sans clé API**. Ils ne fonctionnent **qu'avec le Live API**, en `v1beta`.

**Création côté backend :**
- REST `POST https://generativelanguage.googleapis.com/v1beta/auth_tokens`, ou SDK `client.auth_tokens.create` / `client.authTokens.create` (version `v1beta` via `http_options`).
- `uses` : par exemple 1 (une seule session). Le jeton reste réutilisable pour les reconnexions avec `sessionResumption` (environ toutes les 10 min) tant que `expireTime` court.
- `expireTime` : validité du jeton, **30 min** par défaut.
- `newSessionExpireTime` : délai pour ouvrir une session, **1 min** par défaut.
- Verrouillage de la config : `liveConnectConstraints` (`model`, `config`) dans le SDK, `bidiGenerateContentSetup` en REST ; `lock_additional_fields` côté SDK. L'instruction système reste ainsi côté serveur.

**Utilisation côté client :**
- Avec le SDK : la valeur du jeton (`token.name`) passée comme `apiKey`, en `v1beta`.
- Sans SDK : paramètre `access_token`, ou header `Authorization: Token <jeton>`.

**Pour Flutter** (opinion) :
- `firebase_ai` ne gère pas ces jetons (aucune classe d'auth token dans l'archive 5.2.0).
- Utiliser `gemini-4-live` ou `gemini-3.8-live` en direct impose donc un client WebSocket Dart maison (protocole `BidiGenerateContent`), ou un relais serveur.
- Avec Firebase, la protection passe par **App Check**, appliqué automatiquement à Firebase AI Logic dans tous les projets depuis le 2026-11-02.

## ⚠️ Pièges
- Un jeton n'est sûr que si le backend qui l'émet l'est : auth de l'utilisateur et quotas.
- Ne pas utiliser de jetons éphémères pour une connexion backend→Gemini : utiliser la clé.
