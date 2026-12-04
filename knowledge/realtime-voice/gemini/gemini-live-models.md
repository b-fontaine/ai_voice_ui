---
id: rt-gemini-live-models
title: Gemini Live — modèles et disponibilité (déc. 2026)
tags: [gemini, live-api, models, firebase-ai-logic, vertex, deprecation]
status: verified
updated: 2026-12-04
sources: [https://aistudio.google.com/docs/models, https://aistudio.google.com/docs/models/gemini-4-live, https://aistudio.google.com/docs/models/gemini-3.8-live, https://aistudio.google.com/docs/deprecations, https://firebase.google.com/docs/ai-logic/models, https://firebase.google.com/docs/ai-logic/live-api]
links: [rt-gemini-38-migration, rt-gemini-firebase-ai-dart, rt-gemini-ephemeral-tokens, rt-gemini-function-calling, proj-avw-voice-runners]
---
# Modèles Gemini Live : ce qui est disponible, et par quelle voie

Relu le 2026-12-04. La doc Gemini API a déménagé : `ai.google.dev/gemini-api/docs/*` redirige (301) vers `aistudio.google.com/docs/*`.

**Gemini Developer API** (pages models et deprecations) :

| Modèle | Statut | Sortie | Arrêt | Remplaçant |
|---|---|---|---|---|
| `gemini-4-live` | Stable | 2026-12-02 | non annoncé | — |
| `gemini-4-live-translate` | — | 2026-12-02 | non annoncé | — |
| `gemini-3.8-live`, `gemini-3.8-live-extended-thinking` | Stable, génération précédente | 2026-09-15 | non annoncé | `gemini-4-live` |
| `gemini-3.1-flash-live-preview` | Preview | 2026-03-11 | non annoncé | `gemini-4-live` |
| `gemini-2.5-flash-native-audio-preview-12-2025` | Preview | 2025-12-12 | **2027-03-31** | `gemini-4-live` |
| `gemini-live-2.5-flash-preview`, `gemini-2.0-flash-live-001` | arrêtés | — | 2025-12-09 | `gemini-4-live` |

- La page models écrit « We recommend updating to Gemini 4 Live » sur 3.8 Live et 3.1 Flash Live ; aucun modèle 3.x n'est encore marqué déprécié.
- `gemini-4-live` : 131 072 tokens en entrée, 65 536 en sortie (comme 3.8 Live) ; capacités et migration : [[rt-gemini-38-migration]].

**Firebase AI Logic** (pages models et live-api) :

| Modèle | Fournisseur Firebase | Statut |
|---|---|---|
| `gemini-3.1-flash-live-preview` | Gemini Developer API seulement | Preview |
| `gemini-2.5-flash-native-audio-preview-12-2025` / `-09-2025` | Gemini Developer API seulement | Preview |
| `gemini-live-2.5-flash-native-audio` | Agent Platform (ex-Vertex) seulement | Stable (sortie 2025-12-12), aucune date d'arrêt affichée |
| `gemini-live-2.5-flash-preview-native-audio-09-2025` | Agent Platform seulement | Preview |

- **Ni `gemini-4-live` ni `gemini-3.8-live`** ne sont listés dans Firebase AI Logic ; l'Agent Platform n'a toujours aucun modèle Live 3.x, et ses modèles 2.5 ne sont pas disponibles en `global`.
- L'intégration Live de Firebase AI Logic est en **Preview** (pas de SLA, changements incompatibles possibles).

**Conséquences :**
- Pour 4 Live ou 3.8 Live, passer par l'API Gemini directe, hors Firebase : jetons éphémères ([[rt-gemini-ephemeral-tokens]]) ou relais serveur.
- ai_voice_widget utilisait `gemini-live-2.5-flash-native-audio` via `FirebaseAI.vertexAI` ; en `firebase_ai` 5.x la fabrique s'appelle `agentPlatform()` ([[rt-gemini-firebase-ai-dart]]).

## ⚠️ Pièges
- Ces données changent vite : revérifier les pages models et deprecations avant de figer un nom de modèle, toujours injecté par configuration.
- Essayer `gemini-4-live` via `FirebaseAI.googleAI()` n'est pas documenté : non vérifié le 2026-12-04.
- La date d'arrêt « au plus tôt le 2026-12-12 » relevée en octobre pour `gemini-live-2.5-flash-native-audio` n'apparaît plus sur la page Firebase.
