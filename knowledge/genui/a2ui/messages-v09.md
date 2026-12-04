---
id: genui-a2ui-messages
title: A2UI v0.9 — les 4 messages agent → client
tags: [a2ui, protocol, messages, json]
status: verified
updated: 2026-12-04
sources: [https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/json/server_to_client.json, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://github.com/a2ui-project/a2ui/blob/main/specification/v0_9/docs/a2ui_extension_specification.md, https://a2ui.org/specification/v0.9-a2ui/, https://a2ui.org/specification/versions.json, https://pub.dev/packages/a2ui_core/versions/0.10.0]
links: [genui-a2ui-overview, genui-a2ui-v09-to-v10, genui-a2ui-v1-rc, genui-data-model, genui-multiple-surfaces, genui-catalog-ids, genui-a2ui-client-messages]
---
# Chaque message contient `version` et exactement une clé : createSurface, updateComponents, updateDataModel ou deleteSurface

Référence du fil **v0.9** (statut `previous` depuis que v1.0 est `current`, relu le 2026-12-04), en usage tant qu'un agent n'est pas migré. Passage à v1.0 : [genui-a2ui-v09-to-v10].

```jsonl
{"version":"v0.9","createSurface":{"surfaceId":"main","catalogId":"https://a2ui.org/specification/v0_9/catalogs/basic/catalog.json","sendDataModel":true}}
{"version":"v0.9","updateComponents":{"surfaceId":"main","components":[
  {"id":"root","component":"Column","children":["title","name"]},
  {"id":"title","component":"Text","text":"# Profil","variant":"h2"},
  {"id":"name","component":"TextField","label":"Nom","value":{"path":"/user/name"}}]}}
{"version":"v0.9","updateDataModel":{"surfaceId":"main","path":"/user/name","value":"Alice"}}
{"version":"v0.9","deleteSurface":{"surfaceId":"main"}}
```

- **createSurface** `{surfaceId, catalogId, theme?, sendDataModel?}` : `surfaceId` et `catalogId` sont requis et figés. Un composant doit avoir l'id `root`.
- **updateComponents** `{surfaceId, components[]}` : liste plate, au moins un composant (`minItems: 1`). Les enfants sont référencés par id (`child`, `children`) et peuvent arriver plus tard (rendu progressif).
- **updateDataModel** `{surfaceId, path?, value?}` : remplace la valeur au chemin JSON Pointer. Sans `value`, la clé est supprimée (en v1.0 : `value: null` explicite).
- **deleteSurface** `{surfaceId}`.
- Format de composant v0.9 : discriminant plat `"component": "Text"` (et non plus `{"Text": {...}}` comme en v0.8).
- MIME de l'extension A2A (v0.9 et v0.9.1) : `application/a2ui+json`.

⚠️ Pièges
- Le transport doit garantir l'**ordre** des messages : un update avant le create corrompt l'état. `a2ui_core` 0.10.0 rejette un update de surface inconnue (`INTEGRITY_ERROR`, sans tampon) ; `genui` 0.10.x le mettait en tampon pendant `pendingUpdateTimeout` (historique, [genui-multiple-surfaces]).
- `createSurface` sur un id actif est une erreur : il faut d'abord `deleteSurface`.
- Les exemples de la spec v0.9.1 portent `"version": "v0.9.1"` : `a2ui_core` 0.10.0 l'accepte, `genui` 0.10.x (via `a2ui_core` 0.1.x) le refusait et exigeait `"v0.9"`.
- La doc Flutter « components » citait encore les noms v0.8 (`surfaceUpdate`, `dataModelUpdate`), relevé du 2026-10-26. Seuls ceux ci-dessus sont valides en v0.9.
