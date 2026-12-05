---
id: genui-a2ui-security
title: Sécurité A2UI — le catalogue comme liste blanche et frontière de sécurité
tags: [a2ui, security, catalog, prompt-injection, multi-agent, a2ui_core]
status: verified
updated: 2026-12-05
sources: [https://github.com/a2ui-project/a2ui/blob/main/docs/site/src/content/docs/concepts/catalogs.mdx, https://a2ui.org/specification/v1.0-evolution-guide/, https://github.com/a2ui-project/a2ui/blob/main/specification/v1_0/extensions/a2a/docs/a2ui_extension_specification.md, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0]
links: [genui-catalog-ids, genui-custom-catalog-item, genui-a2ui-overview, genui-a2ui-transports, genui-a2ui-v09-to-v10, genui-migration-to-a2ui-packages, genui-migration-from-0-7, ma-prompt-injection-tools, ma-guardrails, ma-target-architecture, proto-a2ui-pointer, proj-avw-genui-bridge, proj-avw-risks]
---
# A2UI transporte des données déclaratives : l'agent ne peut demander que des composants du catalogue du renderer

Doc A2UI (concept « Catalogs », relue le 2026-12-04) : l'agent n'envoie que des types et propriétés de composants que le renderer sait construire, « never raw HTML, CSS, or executable scripts ». Garantie **revendiquée par le projet** ; aucun audit indépendant trouvé (relevé du 2026-10-26).

**Mécanisme :** un catalogue est un schéma JSON (composants, fonctions) ; tout JSON A2UI de l'agent est validé contre lui. Le renderer annonce `supportedCatalogIds` dans **chaque** message ; l'agent choisit à `createSurface`, aucun catalogue compatible → pas d'UI ([genui-catalog-ids]). v1.0 : catalogues mélangeables dans une surface, mais seulement parmi ceux annoncés ; un composant sans catalogue résolu n'est pas rendu, sans repli. En A2A, un tour sans capacités pour la version = pas d'A2UI.

## Garde-fous ajoutés par v1.0 (guide d'évolution)
- Fonctions : `allowedCallers` (`rendererOnly` par défaut) ; un appel distant vers une fonction non autorisée ou inconnue → `INVALID_FUNCTION_CALL`. `requiresUserActivation` réserve une fonction à un geste de l'utilisateur ; `openUrl` du catalogue de base l'exige.
- Un `$ref` de catalogue ne vise que le catalogue ou `common_types.json` ; jamais de chargement réseau.
- `regex` : dialecte défini et contrôle statique ; motif dangereux → `EXPRESSION_ERROR`. Clé `@` inconnue dans un objet dynamique → rejet.

## Décodage strict d'`a2ui_core` 0.10.0 (code relu le 2026-12-04)
- `AgentToRendererMessage.fromJson` refuse tout champ inconnu d'enveloppe ou de corps (`_readEnvelope`, `_checkKeys`, `lib/src/core/messages.dart`) et tout message hors de sa version (`theme` en v1.0, `callRendererFunction` en v0.9).
- Il accepte **trois versions** (`"v0.9"`, `"v0.9.1"`, `"1.0"`, `lib/src/primitives/protocol_version.dart`) : une app qui n'accepte qu'une version vérifie `version` **avant** `fromJson` / `processMessages` ([genui-migration-to-a2ui-packages]).
- Un catalogue d'une autre version que la surface lève `A2uiCatalogError` (`lib/src/core/surface_model.dart`).
- `a2ui_flutter` 0.6.0 : `openUrl` n'agit que si l'app passe `basicCatalog(openUrl:)` ; en v1.0 seulement sur activation utilisateur, en v0.9 dès qu'une propriété liée se résout (doc de `basicCatalog`, `lib/src/catalog/basic/`).

## Règles internes (opinion)
- Liste blanche : n'enregistrer que des composants de confiance ; pas de script ni de webview libre. Valider les propriétés contre le schéma ; assainir le texte de l'agent. (Recommandations du guide « Defining your own catalog » au 2026-10-26, non retrouvées dans `defining-a-catalog` le 2026-12-04.)
- Un catalogue **métier** restreint en prod (pas le catalogue de base complet), versionné par URI.
- Valider **deux fois** : côté agent ou orchestrateur avant envoi (rejet + nouvelle génération), puis dans le renderer.
- **Validateur maison devant le moteur, en v1.0 : fermer les clés du corps de chaque opération.** `createSurface` v1.0 admet `components`, `dataModel` et `metadata` en ligne (`_createSurfaceV1Keys`, `messages.dart` ; appliqués par `processor.dart`) : un validateur qui ne contrôle que `updateComponents` / `updateDataModel` laisse passer composants et données hors liste blanche. Même chose pour les clés `@…` de composant (`@catalogId` ouvre un autre catalogue) et les nouvelles opérations (`callRendererFunction`). Deux validateurs (serveur, client) : mêmes codes **et même ordre de contrôle**, sinon un message à deux défauts reçoit deux codes ; prouver la parité par des fixtures négatives partagées (constat du 2026-12-05).
- `openUrl` : filtrer schémas (`https` seulement) et domaines dans le callback `openUrl`, ou ne pas le fournir.
- `Image`/`Video` chargent des URL du LLM : restreindre aux domaines connus. Markdown : désactiver ou confirmer les liens.
- Les actions utilisateur sont des **événements typés** renvoyés à l'agent, jamais exécutées directement. Toute action sensible est confirmée hors UI générée : l'injection de prompt en amont reste possible (faux formulaire, [ma-prompt-injection-tools]).
- Pas de secret dans le data model : avec `sendDataModel`, il repart vers l'agent.

## ⚠️ Pièges
- `genui` 0.10.4 (historique) : le README montrait `CoreCatalogItems.asCatalog()`, absent du code (`BasicCatalogItems`) ; les API de [proj-avw-genui-bridge] (`GenUiConversation`, `A2uiMessageProcessor`) sont plus anciennes encore ([genui-migration-from-0-7]).
