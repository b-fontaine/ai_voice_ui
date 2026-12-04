---
id: genui-voice-bridge
title: Piloter l'UI générative A2UI depuis un agent vocal temps réel (patron)
tags: [genui, a2ui, realtime-voice, multi-agent, orchestration, architecture]
status: opinion
updated: 2026-12-04
sources: [https://developers.openai.com/api/docs/deprecations, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_agent/versions/0.6.0]
links: [proj-avw-genui-bridge, genui-custom-llm-adapter, genui-prompt-builder, genui-user-actions, genui-multiple-surfaces, genui-architecture, genui-a2ui-transports, ma-target-architecture, rt-tool-calling-voice, rt-gpt-live-overview, bloc-no-non-serializable-state]
---
# L'agent vocal délègue l'UI à un agent GenUI texte, par un outil

Recommandation interne, issue de l'analyse de `ai_voice_widget` (proj-avw-genui-bridge) et des contraintes du rendu A2UI.

Les modèles voice-to-voice (`gpt-live-1.1`, qui remplace `gpt-live-1`, déprécié le 2026-12-01 et arrêté le 2027-06-01 selon la page des dépréciations OpenAI relue le 2026-12-04 ; Gemini Live) ne sont pas faits pour écrire de longs messages A2UI. Le prompt A2UI généré depuis un catalogue mesure 20 000 à 44 000 caractères ([genui-prompt-builder]) : il alourdirait chaque session temps réel. On sépare donc les rôles :

1. **Agent vocal :** dispose d'un outil court, par exemple `show_ui(intent: string, data?: object)`. Il répond tout de suite à l'utilisateur.
2. **Orchestrateur :** reçoit l'appel d'outil et lance un tour de l'agent GenUI **sans bloquer** la réponse de l'outil vocal (renvoyer « affichage en cours »).
3. **Agent GenUI :** LLM texte rapide, avec le prompt A2UI et le catalogue métier ; côté app ([genui-custom-llm-adapter]) ou côté serveur, le JSON A2UI arrivant alors par un transport séparé ([genui-a2ui-transports]).
4. **Retour des actions :** `processor.model.onAction` → `ActionMessage` vers l'agent GenUI ([genui-user-actions]). Un **résumé textuel** de l'action est injecté dans la session vocale (événement de conversation ou réponse d'outil), pour que la voix sache ce que l'utilisateur a cliqué.

## Règles
- Garder `MessageProcessor`, `SurfaceModel` et `DataModel` **hors du Bloc**. Le Bloc ne connaît que les ids de surface et l'état « attente / erreur ».
- Une surface principale nommée (`main`) : soit remplacée par `deleteSurface` puis `createSurface` (un second `createSurface` sur une surface vivante est refusé, [genui-multiple-surfaces]), soit mise à jour en mode canvas (`allowedMessages` avec `updateComponents` et `updateDataModel`, `RendererState` gardé entre les tours).
- Pour des données déjà structurées (résultat d'API), envoyer directement `updateDataModel` par `processMessages`, sans passer par un LLM.
- Plafonner les tours de correction d'erreur et les annuler si l'utilisateur change de sujet à la voix.

⚠️ Pièges
- Latence : un aller-retour LLM complet par écran. Il faut un modèle texte rapide et un catalogue de widgets métier compacts.
- Désynchronisation voix / écran : la voix ne doit pas décrire une UI pas encore rendue. `onSurfaceCreated` ne suffit pas : une surface ne rend rien avant l'arrivée de son `root` ([genui-architecture]).
- Le canal de données de la session vocale ne transporte pas l'A2UI.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- Étape 2 : `conversation.sendRequest(ChatMessage.user(intent))` ; retour des actions par `controller.onSubmit` / `UiInteractionPart`.
- Synchronisation sur `ConversationSurfaceAdded` ; mise à jour en place par `PromptBuilder.custom(allowedOperations: SurfaceOperations.all(dataModel: true))`.
