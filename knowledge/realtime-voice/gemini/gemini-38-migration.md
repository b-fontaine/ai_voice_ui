---
id: rt-gemini-38-migration
title: Gemini Live 4 et 3.8 — capacités et migration depuis 3.1 Flash Live
tags: [gemini, live-api, migration, function-calling, proactive-audio, thinking]
status: verified
updated: 2026-12-04
sources: [https://aistudio.google.com/docs/models/gemini-4-live, https://aistudio.google.com/docs/models/gemini-3.8-live, https://aistudio.google.com/docs/live-api/capabilities, https://aistudio.google.com/docs/live-api/tools]
links: [rt-gemini-live-models, rt-gemini-function-calling, rt-gemini-audio-vad]
---
# Gemini 4 Live, 3.8 Live et 3.1 Flash Live

Relu le 2026-12-04. `gemini-4-live` (Stable, 2026-12-02) succède à `gemini-3.8-live`, qui avait remplacé 3.1 Flash Live. Différence clé avec 3.1 : **function calling asynchrone par défaut** ([[rt-gemini-live-models]]).

| Capacité | 3.1 Flash Live preview | 3.8 Live | 4 Live |
|---|---|---|---|
| Function calling | synchrone seulement | `NON_BLOCKING` par défaut, `BLOCKING` en option | idem en mode rapide ; `NON_BLOCKING` seul en mode réflexion |
| Scheduling des réponses | — | `SILENT`, `WHEN_IDLE`, `INTERRUPT` | mode rapide seulement |
| Thinking | `thinkingLevel` (`minimal` par défaut) | aucune config | `thinkingLevel` : `MINIMAL` (défaut, mode rapide), `LOW`/`MEDIUM`/`HIGH` (réflexion) |
| Proactive audio | non supporté | toujours actif ; `proactive_audio: false` = erreur | idem ; Proactive Video en plus (désactivé par défaut) |
| Affective dialog | non supporté | supprimé de l'API | supprimé |
| Voix | 30 prédéfinies | 30 prédéfinies, `language_code` BCP-47 | plus de 2 000, voix répliquées (Tier 3), `language_code` |
| Search grounding | oui | oui | oui |
| Structured outputs, caching, code exec | non | non | non |

`gemini-3.8-live-extended-thinking` : appels asynchrones seulement, sans scheduling.

**Migration 3.1 → 3.8 :** changer le nom de modèle ; retirer `thinking_level` / `thinking_config` ; ajouter `BLOCKING` là où la réponse doit attendre le résultat ; retirer `enable_affective_dialog` ; activer la transcription de sortie si besoin du texte ; n'envoyer la vidéo qu'en cas de besoin (`TURN_INCLUDES_AUDIO_ACTIVITY_AND_ALL_VIDEO` par défaut).

**Migration 3.8 → 4 Live** (checklist officielle) :
1. Nom de modèle `gemini-4-live`.
2. `thinking_level` omis ou `MINIMAL` : même cycle `turnComplete` et mêmes appels de fonction qu'en 3.8.
3. En réflexion (`LOW`/`MEDIUM`/`HIGH`) : `behavior: NON_BLOCKING` partout et lire `server_content.interaction_status` (`IN_PROGRESS` / `IDLE`), pas `turnComplete` seul.
4. Retirer `thinking_budget` et `XHIGH` ; voix prédéfinies ou répliquées seulement (« designed voices » non supportées).
5. Option : `send_context_update` (instructions et outils modifiés en cours de session), Proactive Video.

Tarif par token inchangé ; la page annonce un temps jusqu'au premier son divisé par plus de 3 en mode rapide.

## ⚠️ Pièges
- Avec 3.1, un outil lent **bloque la voix**. En asynchrone, le modèle continue de parler et peut annoncer un résultat avant de l'avoir reçu : à cadrer dans le prompt.
- La page du modèle 3.8 écrit `INTERRUPTED` ; la page tools précise `INTERRUPT` ([[rt-gemini-function-calling]]).
- `send_client_content` avec `turn_complete=true` interrompt la génération en cours (relevé d'octobre, non vérifié le 2026-12-04).
