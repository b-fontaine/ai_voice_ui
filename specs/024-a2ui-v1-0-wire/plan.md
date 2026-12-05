# 024 — Plan technique

Notes : [genui-a2ui-v09-to-v10], [genui-a2ui-v1-rc], [genui-catalog-ids], [genui-a2ui-messages], [ma-openai-responses-structured-request]. Décisions : pdr-0092, pdr-0096 (à remplacer pour D1), pdr-0055, pdr-0053, pdr-0066, pdr-0036, pdr-0023/0060.

## Constats de Définir (vérifiés dans le code et les sources, 2026-12-05)
- **Notre fil est minimal.** Une seule liaison (`data: {"path": "/<surface>"}`), aucun `checks`, `call`, `accessibility`, `theme`, template ni `FunctionCall`. Réécriture v0.9 → v1.0 de nos messages : `version` `"v0.9"` → `"1.0"` ; `data: {"path": P}` → `data: {"@path": P}` ; `updateDataModel.path` **inchangé** (il garde sa forme, [genui-a2ui-v09-to-v10]) ; `value` toujours présente (déjà le cas) ; `deleteSurface` inchangé hors version. `createSurface` garde `sendDataModel` (champ v1.0, `a2ui_core` 0.10.0 `messages.dart`).
- **Risque principal de la spec (règle 4) écarté par construction.** Le compositeur LLM produit un **plan structuré interne** (`llmcompose/plan.go`) ; le kit Go écrit l'A2UI. `examples.json` et le schéma de sortie ne contiennent aucune clé A2UI (`grep path` : 0). Aucune clé `@…` ne passe par le mode strict ; aucun essai payant n'est nécessaire (le critère « essai du compositeur » devient sans objet).
- **Moteur Dart** : `a2ui_core` 0.10.0 lit les deux versions avec un seul `MessageProcessor`, mais il faut **un catalogue par version** (un catalogue sans `protocolVersion` refuse un `createSurface` `"1.0"`, et inversement) ; en v1.0 une liaison est reconnue par `@path` (`CommonSchemasV1.dataBinding`, `component_graph.dart` `_isDataBinding`).
- **Rejeu** : le rejeu de l'acte 4 rejoue le journal **en mémoire** de la session (pdr-0066 D1), donc des messages reçus en direct, v1.0 après la bascule. Les seuls « journaux enregistrés » en v0.9 sont les **scénarios embarqués** `apps/genesis_canvas/assets/replays/*.jsonl` (mode capture, `app-smoke.sh`), dérivés du contrat par `testing/backend_fakes/tool/gen_replay.dart`.
- Extension A2A annoncée par les agents : `https://a2ui.org/a2a-extension/a2ui/v0.9` (`kit/server.go:26`) → `…/v1.0` ([genui-a2ui-v09-to-v10] § Transport).

## Choix de Définir (contraints ; repris dans la PDR de clôture)
- **C1 — Identifiant du catalogue v1.0** : `https://genesis-canvas.example/a2ui/catalogs/genesis/v2` (pdr-0055 : « une évolution incompatible crée `…/v2` »). Contrat `contracts/a2ui/genesis/v2/` ; `v1/` reste tel quel (journaux v0.9).
- **C2 — Pas de variable `A2UI_PROTOCOL_VERSION`** (amende la règle 1 de la spec). La bascule se fait dans la branche, Go et Flutter ensemble, et rien n'est publié avant la fin ; la spec retire de toute façon l'émission v0.9 à la fin. Une variable à valeur unique serait du bruit de configuration (AGENTS.md vise modèles, voix, régions). La version émise est une **constante unique** du kit Go (`kit.A2UIVersion = "1.0"`), réutilisée par l'orchestrateur (registre de compensation) et ses tests ; l'orchestrateur la porte dans son propre paquet `a2ui` (pas d'import croisé de modules).
- **C3 — Politique de version côté client** (amendée par P2) : la politique **suit la source** et vit autant que le gate ; elle ne dépend pas du passage direct/rejeu.
  - `live` (`replay == null`, flux vivant et son rejeu de l'acte 4) : exactement `"1.0"`, catalogue v2 ;
  - `recorded` (scénario embarqué, mode capture, **et** son rejeu de l'acte 4 / `GENESIS_REPLAY_AT`) : la version est verrouillée par le premier message dont la `version` est admise (`"1.0"` → catalogue v2, `"v0.9"` → catalogue v1), quel que soit son verdict ; `reset()` déverrouille, donc le rejeu reverrouille à l'identique (pdr-0066 D1/D2 : mêmes verdicts) ; un message d'une autre version dans le même journal est refusé `bad_version`.
  Type scellé `A2uiWirePolicy` (exporté par le barrel `feature_canvas`) construit sur des valeurs `GenesisWire` (`entity_catalog` : `version`, `catalogId`, clé de liaison) ; injecté par constructeur dans `A2uiGate` depuis la page racine (pdr-0057) ; le validateur est construit depuis la `GenesisWire` ; les compensations `deleteSurface` du gate portent la version verrouillée. `GenesisContract.legacyCatalogId` (v1) est une constante, non configurable.
- **C4 — Scénarios embarqués** : `act1`, `act2`, `act3`, `crashlist-replay.jsonl` sont **régénérés en v1.0** depuis le contrat v2 (le panneau du protocole montre du v1.0, y compris en capture). Un scénario **`act1-replay-v09.jsonl`** est ajouté, dérivé du contrat v1 par le même script : il prouve la règle 2 (capture identique à celle de `act1-replay`).
- **C5 — Scénarios E-01 et E-02 de 022** : E-01 (« `1.0` refusé ») devient faux par construction ; il est **réécrit** (« `v0.9` en direct refusé »), pour ne retirer aucun scénario (critère de la spec). E-02 est porté en v1.0 (texte « createSurface v1.0 avec le champ inconnu »). Les scénarios des quatre actes ne changent pas de texte.

## Où
| Pile | Paquet / module | Couche ou slice | Fichiers créés ou modifiés |
|---|---|---|---|
| Contrat | `contracts/a2ui/genesis/v2/` | contrat exécutable | `catalog.json` (`version: "v2"`, `protocolVersion: "1.0"`, liaison `{"@path": …}`), `examples/*.jsonl` et `invalid/*.jsonl` portés en v1.0, `README.md` ; `invalid/` gagne `bad_version_v09.jsonl` (un `"v0.9"` refusé `bad_version`) |
| Go | `backend/agents/internal/kit` | construction A2UI | `a2ui.go` (`A2UIVersion`, `@path`), `composer.go`, `server.go` (extension `v1.0`, description) ; tests |
| Go | `backend/agents/internal/delivery` | agent Livraison | `composer.go:102` (`updateDataModel` de décision) |
| Go | `backend/agents/doc.go`, `acceptance/` | doc, acceptation | mentions v0.9 ; contrat `v2` |
| Go | `backend/orchestrator/internal/app/a2ui` | validation, registre | `validator.go` (version `"1.0"`, `validBinding` sur `@path` seul ; un `{"path"}` sans `@` = littéral → refusé `bad_property_literal_binding`), `registry.go` (3 `deleteSurface`) ; tests de fixtures pointés sur `v2` |
| Go | `backend/orchestrator/internal/domain` | domaine | commentaires `message.go` |
| Go | `backend/check-compose.sh`, `docker-compose.yaml` | configuration (session principale) | `A2UI_CATALOG_ID` défaut `…/genesis/v2` ; `check-compose.sh` lit `contracts/a2ui/genesis/v2/catalog.json` et vérifie que ce défaut finit par `/` + `version` du catalogue (P6) |
| Flutter | `packages/entities/catalog` | entité (Dart pur) | `GenesisContract` (`defaultCatalogId` v2, `legacyCatalogId` v1, source `v2/catalog.json`) ; `GenesisMessageValidator` (version et liaison selon la version attendue) |
| Flutter | `packages/shared/core` | a2ui, replay | `A2uiDecoder` (version(s) admise(s) en paramètre, défaut `"1.0"`), `A2uiReplaySource` (versions admises par constructeur, fichier mixte → `A2uiReplayFormatException`, P3) |
| Flutter | `packages/features/canvas` | catalog, engine, model | `bound_item.dart` et les 6 items (fabriques par version), `genesis_catalog.dart` (`genesisCatalog()` v1.0 + `genesisCatalogV09()`), `engine/genesis_engine.dart` (liste de catalogues), `a2ui_gate.dart` (`A2uiWirePolicy`, C3), `canvas_event.dart` (docs) |
| Flutter | `apps/genesis_canvas` | composition | `genesis_canvas_app.dart` (deux catalogues dans le moteur), `genesis_canvas_page.dart` (reçoit catalogues et politique ; `catalogId` du validateur pris de la `GenesisWire`, plus de `catalog.id`), `genesis_config.dart` (défaut v2), `scenario_player.dart` (versions admises), `tools/demo/run.sh:19` (repli v2), `assets/replays/*` (C4) |
| Flutter | `testing/backend_fakes` | faux backend | `fake_backend.dart:672`, `fixtures/session_act1.jsonl`, `contract_fixtures.dart` (v2, v1 pour le rejeu v0.9), `tool/gen_replay.dart` (version et contrat en argument) |
| Flutter | `apps/genesis_widgetbook` | stories | `assets/examples/*` depuis v2, `genesis_surface_host.dart`, `pubspec.yaml` (assets) |
| Docs | `specs/_templates/plan.md`, `product/`, `knowledge/` | session principale | gabarit « A2UI v1.0 » ; PDR de clôture ; pages d'architecture |

## Contrats
- **Fil agent → app (v1.0)**, quatre opérations, exemples :
  `{"version":"1.0","createSurface":{"surfaceId":"kpi","catalogId":"${CATALOG_ID}","sendDataModel":false}}`
  `{"version":"1.0","updateComponents":{"surfaceId":"kpi","components":[{"id":"root","component":"KeyIndicator","data":{"@path":"/kpi"}}]}}`
  `{"version":"1.0","updateDataModel":{"surfaceId":"kpi","path":"/kpi","value":{…}}}`
  `{"version":"1.0","deleteSurface":{"surfaceId":"kpi"}}`
- **Codes de refus** inchangés (ensemble fermé, `validator.go:32-54`) : `bad_version` pour toute autre version en direct ; `bad_catalog` pour un `catalogId` autre que v2, ou absent (facultatif en v1.0, obligatoire chez nous) ; une liaison `{"path": …}` sans `@` est un littéral → `bad_property` (P5).
- **Clés du corps fermées** (P1, règles sans état, Go et Dart) : `createSurface` ⊆ {`surfaceId`, `catalogId`, `sendDataModel`} (v1.0 y admet `components`, `dataModel`, `metadata` : refusés, sinon contournement de la liste blanche, des plafonds, de pdr-0065 et du registre) ; `updateComponents` ⊆ {`surfaceId`, `components`} ; `updateDataModel` ⊆ {`surfaceId`, `path`, `value`} avec `value` présente ; toute autre opération (`callRendererFunction`…) → `bad_operation` ; `@catalogId`/`@accessibility`/`@checks`/`@metadata` sur un composant → `bad_property`.
- **Canal app ↔ backend** : l'enveloppe (`v`, `type`, `data`…) ne cite pas la version A2UI ; `app-channel-contract.md` est relu, modifié seulement s'il cite `v0.9` dans un exemple.
- **Moteur** : `GenesisEngine({required List<CatalogImplementation> catalogs})` → `MessageProcessor(catalogs: [genesisCatalog() (protocolVersion v1_0, id v2), genesisCatalogV09() (id v1)])`, `ValidationConfig.strict` (pdr-0096 D6) ; une surface `"1.0"` ne voit que les catalogues compatibles (`processor.dart:1146`, `semver.dart:128-150`) et ne résout `@path` que si le schéma de l'item le déclare (`generic_binder.dart:662`) : les 6 items deviennent des **fabriques par version**, `boundCatalogItem` s'appuie sur `CommonSchemasV1.dataBinding` / `CommonSchemas.dataBinding`. Les capacités annoncées (si utilisées) ne listent que `"1.0"`.
- **Extension A2A** (P8, choix contraint, lien interne) : URI `https://a2ui.org/a2a-extension/a2ui/v1.0` et description de la carte ; le format des parts reste le nôtre (un message par `DataPart` objet, sans MIME) ; le binding de l'extension (tableau, `application/a2ui+json`) est listé parmi les capacités non adoptées.
- **Sources uniques de version** (P7) : `kit.A2UIVersion` (agents), `a2ui.Version` (orchestrateur), `A2uiDecoder.version` (Dart) ; un test par pile les compare au `protocolVersion` de `contracts/a2ui/genesis/v2/catalog.json`. Chemin du contrat dans les tests Go : un utilitaire par module (`internal/contracttest.Dir()`).

## Références
- `product/architecture/agents-protocols.md`, `app-channel-contract.md`, `replay.md`, `security.md`, `backend.md`, `llm-composer.md` ; `product/functional/catalog.md` ; `product/roadmap/beyond.md` (piste « Passage à A2UI v1.0 »).
- Notes : [genui-a2ui-v09-to-v10], [genui-a2ui-v1-rc], [genui-catalog-ids], [genui-migration-to-a2ui-packages].

## Risques
- Rechercher/remplacer global `"path"` → `"@path"` qui casserait `updateDataModel.path` → interdit ; le contrat v2 est **généré** depuis v1 par un script jetable de la session principale qui ne touche que `version` et la valeur de `data`, puis relu ; les tests de parité Go/Dart prouvent la forme.
- Le moteur Dart refuse un catalogue sans `protocolVersion` sur une surface `"1.0"` (`A2uiCatalogError`) → test moteur : chaque exemple v2 rendu sous `strict`, chaque scénario v0.9 rendu par le catalogue v1.
- Le validateur Dart et le validateur Go divergent → fixtures `invalid/` v2 partagées et test de parité existant pointé sur v2.
- Rejeu de l'acte 4 qui changerait de verdict → politique « direct » pour l'acte 4 (C3), test : un journal en mémoire rejoué redonne les mêmes verdicts.
- Captures différentes de 022 → `app-smoke.sh act1-replay` et `act2-replay` comparées aux captures de 023 (identiques à 022) ; `act1-replay-v09` comparée à `act1-replay`.
- Captures : le panneau du protocole est replié au départ (`protocolExpandedAtStart = false`), fixé explicitement pour la comparaison.
- Builds Widgetbook périmés (`apps/genesis_widgetbook/build/`) : non versionnés, ignorés.

## Revue du plan (2026-12-05) : À AMENDER, P1 à P8 intégrés
P1 clés du corps fermées (§ Contrats) ; P2 politique `A2uiWirePolicy` qui suit la source (C3) ; P3 source de rejeu à versions admises ; P4 moteur à plusieurs catalogues, items par version, Widgetbook ; P5 code `bad_property` ; P6 contrôle `check-compose.sh` et couplage avec A5e ; P7 spec amendée (C2), constantes reliées au contrat, utilitaire de chemin du contrat, messages de test partagés ; P8 extension A2A, PDR qui remplace pdr-0096 D1 et D6, reconfirmations pdr-0053 et pdr-0096, `docs/`. Verdict complet : `status.md`.
