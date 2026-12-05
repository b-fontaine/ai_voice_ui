---
id: pdr-0098-a2ui-v1-0-wire-genesis-v2
title: "PDR-0098 — Fil A2UI v1.0, catalogue genesis v2 aux clés fermées, rejeu des journaux v0.9 conservé"
area: decisions
status: validated
updated: 2026-12-05
sources: [knowledge:genui-a2ui-v09-to-v10, knowledge:genui-a2ui-v1-rc, knowledge:genui-catalog-ids, knowledge:genui-migration-to-a2ui-packages, knowledge:ma-openai-responses-structured-request, specs/024-a2ui-v1-0-wire/spec.md, specs/024-a2ui-v1-0-wire/plan.md, specs/024-a2ui-v1-0-wire/status.md]
links: [pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0092-post-talk-update-scope-and-order, pdr-0055-genesis-catalog-id-versioned-uri, pdr-0053-client-side-a2ui-validation-from-007, pdr-0057-getit-composition-root-exception, pdr-0062-standing-rule-sheet-wins-assistant-decides-ui-details, pdr-0065-009-act3-interact-details-assistant-decided, pdr-0066-010-act4-replay-details-assistant-decided, pdr-0036-real-a2a-agents-produce-a2ui, p-fn-feature-a2ui-v1-wire-024, p-fn-feature-a2ui-engine-022, p-ar-agents-protocols, p-ar-replay, p-ar-security, p-ar-backend, p-rm-beyond, genui-a2ui-v09-to-v10, genui-a2ui-v1-rc, genui-catalog-ids]
tags: [pdr, decision, a2ui, v1.0, catalogue, protocole, rejeu, decision-contrainte, apres-talk, "024"]
decision_status: acceptée
decided_on: 2026-12-05
decided_by: "Assistant (décision contrainte), sur délégation du porteur du 2026-10-29 ; D7 : Assistant (délégation du porteur, pdr-0062)"
constraint_basis: [pdr-0092-post-talk-update-scope-and-order, pdr-0055-genesis-catalog-id-versioned-uri, pdr-0053-client-side-a2ui-validation-from-007, pdr-0065-009-act3-interact-details-assistant-decided, pdr-0066-010-act4-replay-details-assistant-decided, pdr-0057-getit-composition-root-exception, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, genui-a2ui-v09-to-v10, genui-a2ui-v1-rc, genui-catalog-ids]
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0098 — Fil A2UI v1.0, catalogue `genesis` v2 aux clés fermées, rejeu v0.9 conservé

> **En bref.** Les agents émettent et l'orchestrateur valide de l'A2UI **v1.0** (`"version": "1.0"`, liaison `{"@path": …}`) contre le catalogue `…/genesis/v2`. L'app n'accepte que v1.0 en direct ; un scénario enregistré en v0.9 se rejoue encore. Remplace **D1 et D6** de [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) ; D2 à D5 restent en vigueur. Mise en œuvre par 024.

Part de l'assistant : décision contrainte (pdr-0092 fixe le passage à v1.0 et son ordre ; le reste découle de la spécification v1.0 et des décisions citées). D7 est un détail d'interface tranché au titre de pdr-0062. Le porteur peut contester chaque point.

## Contexte
pdr-0092 (décision 1, second temps) prévoit le passage du fil à v1.0, version courante d'A2UI ([genui-a2ui-v1-rc]). Le fil Genesis est minimal : une seule liaison `data`, aucun `checks`, `call`, `theme` ni template ([genui-a2ui-v09-to-v10]). `a2ui_core` 0.10.0 lit les deux versions, mais exige un catalogue par version ([genui-catalog-ids]).

## Décision
| Id | Décision |
|---|---|
| **D1** (remplace pdr-0096 D1) | Fil agent → app en A2UI v1.0 : quatre opérations, `"version": "1.0"` exactement, liaison `data = {"@path": "/<surface>"}` ; `updateDataModel.path` garde sa forme. Une constante par pile (`kit.A2UIVersion`, `a2ui.Version`, `A2uiDecoder.version`), reliée par un test au `protocolVersion` du contrat. **Pas de variable `A2UI_PROTOCOL_VERSION`** (amende la règle 1 de la spec 024) : la version est une propriété du format, pas un réglage de déploiement. |
| **D2** | Catalogue `https://genesis-canvas.example/a2ui/catalogs/genesis/v2` (pdr-0055 : évolution incompatible → `/v2`), contrat `contracts/a2ui/genesis/v2/` (`protocolVersion: "1.0"`). `v1/` reste inchangé pour les journaux v0.9 ; `legacyCatalogId` est une constante, non configurable. |
| **D3** | **Clés fermées** dans les deux validateurs (Go et Dart, même ordre de codes, fixtures partagées) : `createSurface` ⊆ {`surfaceId`, `catalogId` obligatoire, `sendDataModel`} ; `updateComponents` ⊆ {`surfaceId`, `components`} ; `updateDataModel` ⊆ {`surfaceId`, `path`, `value` obligatoire} ; toute autre opération → `bad_operation` ; `@…` sur un composant ou liaison v0.9 → `bad_property` ; `catalogId` absent → `bad_catalog`. Sans cela, `createSurface` v1.0 en ligne contournerait la liste blanche, les plafonds, pdr-0065 et le registre. |
| **D4** | Politique de version du client, qui suit la source : `live` (flux vivant et son rejeu de l'acte 4) = `"1.0"` seul ; `recorded` (scénario embarqué et son rejeu) = version verrouillée par le premier message admis (`"1.0"` ou `"v0.9"`), `reset()` déverrouille (mêmes verdicts, pdr-0066). Injectée depuis la page racine (pdr-0057) ; les catalogues du moteur en sont déduits. |
| **D5** | Scénarios embarqués régénérés en v1.0 depuis le contrat v2 ; `act1-replay-v09.jsonl` (dérivé du contrat v1) prouve le rejeu v0.9. |
| **D6** (remplace pdr-0096 D6) | Moteur en `ValidationConfig.strict` avec **deux** catalogues (`genesis` v2 en v1.0, `genesis` v1 en v0.9) ; reconfirmé : aucun exemple ni scénario refusé en `strict`. |
| **D7** (pdr-0062) | Le panneau du protocole n'affiche pas la clé `version` (inchangé) : la spec exclut tout changement visuel ; le v1.0 s'y reconnaît au `catalogId` `…/genesis/v2` et à `@path` (W-01). |
| **D8** | Extension A2A annoncée `https://a2ui.org/a2a-extension/a2ui/v1.0` ; le format des parts ne change pas (un message par `DataPart` objet, sans type MIME), lien interne. |

## Raisons
- La spécification v1.0 et pdr-0055 imposent version, liaison et nouvel identifiant ; pdr-0053 impose la validation des deux côtés avec les mêmes refus.
- La règle 4 de la spec (clés `@` en mode strict des sorties structurées) est sans objet : le compositeur produit un plan interne et le kit Go écrit l'A2UI ([ma-openai-responses-structured-request]).

## Options écartées
- Double émission ou variable de version (spec, règle 1 d'origine) : rien n'est publié avant la bascule complète.
- Garder les scénarios embarqués en v0.9 : le panneau du protocole montrerait du v0.9 en capture.

## Conséquences
- Capacités v1.0 **non adoptées** (à décider par le porteur si besoin) : RPC `callRendererFunction` / `callAgentFunction`, catalogues mélangés dans une surface, `createSurface` en ligne (`components`, `dataModel`, `metadata`), `Action.event.userMessage`, binding A2A en tableau avec `application/a2ui+json`.
- [p-fn-feature-a2ui-v1-wire-024](../functional/features/a2ui-v1-wire-024.feature) ; E-01 et E-02 de [p-fn-feature-a2ui-engine-022](../functional/features/a2ui-engine-022.feature) réécrits.

## Réexaminer si
- Le porteur veut une des capacités non adoptées, ou voir la version au panneau du protocole (changement visuel : nouvelle `Q-xx`).
- Une version d'A2UI au-delà de 1.0 devient courante, ou `a2ui_core` cesse de lire v0.9.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-05 | PDR écrite à la clôture de 024 (T80), après revue du plan (P1 à P8), revue de code (R1 à R8) et vérification (captures identiques à 023 ; rejeu v0.9 identique) | Assistant |

Pas d'archive brute.
