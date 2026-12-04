---
id: rt-gemini-function-calling
title: Gemini Live — function calling sync vs NON_BLOCKING
tags: [gemini, live-api, tools, function-calling, async, orchestrator, latency, multi-agent]
status: verified
updated: 2026-12-04
sources: [https://aistudio.google.com/docs/live-api/tools, https://aistudio.google.com/docs/live-api/capabilities, https://aistudio.google.com/docs/models/gemini-4-live, https://aistudio.google.com/docs/models/gemini-3.8-live, https://pub.dev/packages/firebase_ai/versions/5.2.0]
links: [rt-gemini-38-migration, rt-gemini-firebase-ai-dart, rt-tool-calling-voice, ma-filler-acknowledgements, ma-real-tool-results, ma-target-architecture, proj-avw-voice-runners]
---
# Function calling dans Gemini Live

Le Live API **n'exécute pas** les outils et ne gère pas les réponses automatiquement. Le client reçoit un `toolCall` (`functionCalls`, chacun avec `id` et `name`), exécute la fonction, puis renvoie `sendToolResponse` avec des `FunctionResponse {id, name, response}`.

**Bloquant ou non** (champ `behavior` de la déclaration, relu le 2026-12-04) :
- **`BLOCKING` :** le modèle se met en pause jusqu'à la réponse.
- **`NON_BLOCKING` :** le modèle continue de parler. Défaut sur `gemini-4-live` et `gemini-3.8-live`.

| Modèle | Appels de fonction |
|---|---|
| Gemini 4 Live | sync et async en mode rapide (`MINIMAL`) ; async seul en `LOW`/`MEDIUM`/`HIGH`, sans scheduling |
| Gemini 3.8 Live | sync et async |
| 3.8 Live Extended Thinking | async seul, sans scheduling |
| 3.1 Flash Live Preview | **sync seul** |
| 2.5 Flash Live Preview | sync et async |

**`scheduling` dans la `FunctionResponse`** (fonctions `NON_BLOCKING` seulement) :
- `INTERRUPT` : interrompre et annoncer le résultat tout de suite ;
- `WHEN_IDLE` : attendre la fin de l'activité en cours ;
- `SILENT` : absorber le résultat pour plus tard.

La page tools précise « `INTERRUPT`, pas `INTERRUPTED` » ; la page du modèle 3.8 écrit encore `INTERRUPTED`. Utiliser l'enum du SDK plutôt qu'une chaîne.

**Interruption :** quand l'utilisateur coupe la parole, le serveur abandonne les appels en attente et envoie la liste de leurs ids (`toolCallCancellation` ; Dart : `LiveServerToolCallCancellation.functionIds`) : abandonner le travail correspondant.

**Dart (`firebase_ai` 5.2.0, code de l'archive relu le 2026-12-04) :**
- `FunctionDeclaration(name, description, parameters:, optionalParameters:)` : pas de `behavior`.
- `FunctionResponse(name, response, {id, isThought})` : pas de `scheduling`.
- → Le mode asynchrone n'est **pas exposé** : il exige un autre client (WebSocket direct, ou SDK `google-genai` / `@google/genai` côté serveur). Firebase AI Logic annonce encore sa doc des outils Live « coming soon ».

**Usage recommandé** (opinion) : déclarer `delegate` en `NON_BLOCKING` quand modèle et SDK le permettent, puis `WHEN_IDLE` pour un résultat à annoncer, `SILENT` quand l'UI suffit, `INTERRUPT` pour les erreurs bloquantes. Avec 4 Live en mode réflexion, pas de scheduling : rester en mode rapide si on en dépend.

## ⚠️ Pièges
- Toujours renseigner `id` dans `FunctionResponse` pour lier la réponse à son appel. Réponse jamais envoyée en mode synchrone = modèle muet.
- Outil lent + modèle synchrone = silence. Prévoir un accusé **avant** l'appel (instruction système), répondre vite avec un statut « en cours » puis pousser le résultat via `send` (opinion).
