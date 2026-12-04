---
id: genui-error-reporting
title: Erreurs du moteur A2UI — onError, codes, renvoi à l'agent
tags: [genui, a2ui, a2ui_core, validation, errors]
status: verified
updated: 2026-12-04
sources: [https://github.com/google/A2UI/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-user-actions, genui-a2ui-client-messages, genui-architecture, genui-migration-to-a2ui-packages, proj-avw-genui-bridge, ux-genui-errors-validation]
---
# Toutes les erreurs du moteur arrivent sur `processor.model.onError` ; l'app décide de les renvoyer à l'agent

A2UI décrit une boucle prompt → génération → validation : quand un message est invalide, le client renvoie un `error` standard et l'agent corrige au tour suivant.

```json
{"version": "v0.9", "error": {"code": "VALIDATION_FAILED", "surfaceId": "main",
  "path": "/components/0/text", "message": "Expected stringOrPath, got integer"}}
```

Dans `a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0 :
- `processor.model.onError` émet des `A2uiRendererError` (`code`, `surfaceId`, `message`, `path`) : erreurs des messages refusés par `processMessages` **et** erreurs que chaque surface signale au rendu (chaque `surface.onError` y est relayé).
- Rien ne part seul : l'app construit `ErrorMessage(version:, error:)` et l'envoie. Écouter ce seul canal ; un second écouteur sur `surface.onError` envoie chaque erreur deux fois.
- Codes de message refusé : `VALIDATION_FAILED` (avec chemin), `SCHEMA_VALIDATION_FAILED`, `CATALOG_NOT_FOUND`, `INTEGRITY_ERROR`, `RECURSION_LIMIT_EXCEEDED`, `STATE_ERROR`, `DATA_ERROR`. Codes de rendu : `UNKNOWN_COMPONENT_TYPE`, `CYCLIC_REFERENCE`, `INVALID_ACTION`, `EXECUTION_ERROR`, `EXPRESSION_ERROR`.
- La validation du schéma est **synchrone et préalable** : un composant invalide fait rejeter tout le message, la surface ne change pas.
- Un composant absent, de type inconnu ou cyclique **ne rend rien** et ne prend pas de place (`NodeView` rend `SizedBox.shrink()` hors état `resolved`) ; type inconnu et cycle sont signalés sur `surface.onError` (`lib/src/resolution/node_resolver.dart`).
- `AgentToRendererMessage.fromJson` lève `A2uiValidationError` sur une version non prise en charge, un champ inconnu ou un champ requis absent.

⚠️ Pièges
- Sans `reportErrorsOnly: true`, `processMessages` lève aussi l'erreur : un `catch` qui la renvoie l'envoie deux fois.
- Une exception levée dans un `builder` n'est **pas** attrapée (erreur de build Flutter, l'agent n'est pas prévenu) : attraper dans le builder et signaler par `A2uiSurface.of(context).dispatchError(...)` (guide de migration).
- Les exceptions des écouteurs sont journalisées (`a2ui.EventNotifier`, niveau `severe`) puis avalées : surveiller le journal (`Logger.root.onRecord`).
- Une app sans agent à prévenir journalise quand même `code` et `message` : sinon un message refusé laisse une surface vide sans trace.
- Risque de boucle : agent invalide, erreur, agent invalide. Plafonner les tours de correction à 2 ou 3 (opinion ; ai_voice_widget allait jusqu'à 20, cf. proj-avw-genui-bridge).
- Pour un agent vocal, filtrer ces erreurs avant tout retour au canal voix (opinion).

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `SurfaceController.reportError` émettait l'`error` sur `onSubmit` dans un `ChatMessage`, que `Conversation` renvoyait seul au LLM ; codes `VALIDATION_FAILED`, `FUNCTION_EXECUTION_FAILED`, `INTERNAL_ERROR`.
- `handleMessage` n'échouait jamais ; validation asynchrone après application ; un type inconnu affichait `FallbackWidget`.
- Mesuré le 2026-10-29 : `updateComponents`/`updateDataModel`/`deleteSurface` sur surface inexistante étaient silencieux (mis en tampon).
