# 020 — Base de connaissances et bonnes pratiques remises à jour après le talk

> **En bref.** Toutes les notes de `knowledge/` dont le sujet a bougé depuis fin octobre 2026 sont revérifiées sur la doc officielle et corrigées ; les bonnes pratiques du projet sont relues à la lumière de ces changements. Aucun code de l'app ni du backend ne change. Les fonctionnalités 021 à 025 s'appuient ensuite sur des notes à jour.

- **Jalon** : après le talk ([pdr-0092](../../product/decisions/pdr-0092-post-talk-update-scope-and-order.md))
- **Exigences visées** : aucune exigence fonctionnelle ; AGENTS.md § 1 (la doc officielle gagne, la note est corrigée) et § 5 (entretien de la base)
- **Décisions applicables** : pdr-0092, pdr-0010, adr-0001 à adr-0008
- **Type** : fonctionnalité **documentaire**, cycle réduit comme un spike (dev-loop § 2 bis) : Définir → Consigner → Vérification (`kb_lint`, `product_lint`, `gate.sh --full`) → Clôture. Ni Gherkin ni TDD : aucun comportement ne change.
- **Hors périmètre** : tout fichier sous `apps/`, `packages/`, `testing/`, `backend/` ; `product/` sauf les renvois cassés par un changement d'id ; les slides (025) ; `AGENTS.md`, `.claude/`, `tools/loop/` (interdits à la boucle)

## Point de départ
[`research.md`](research.md) : relevé daté du 2026-12-04, vérifié à la source ligne par ligne, avec la liste de ce qui n'a pas été vérifié (§ 8). C'est une piste, pas une source : **chaque fait est relu sur la page officielle avant d'entrer dans une note**, et la note cite cette page dans `sources`.

## Travail attendu

### A. Notes à corriger ou à créer (skill `kb-curate`)
| Domaine | Notes concernées (au minimum) | Ce qui a changé |
|---|---|---|
| `genui/` | `genui-overview`, `genui-architecture`, `genui-migration-0-10`, `genui-a2ui-v1-rc`, `genui-a2ui-overview`, `genui-a2ui-messages`, `genui-custom-catalog-item`, `genui-catalog-ids`, `genui-data-model`, `genui-user-actions`, `genui-error-reporting`, `genui-test-*`, `genui-a2a-connector`, `genui-firebase-ai`, `genui-custom-llm-adapter`, `genui-prompt-builder` | `genui` et `genui_a2a` arrêtés ; trois paquets `a2ui_core`, `a2ui_flutter`, `a2ui_agent` ; A2UI v1.0 courante. Nouvelle note de migration `genui` 0.10 → `a2ui_*` (correspondances de types, changements de comportement, pièges relevés par la PR #9). Nouvelle note « A2UI v0.9 → v1.0 ». |
| `multi-agent/` | `ma-package-versions`, `ma-backend-sdk-go`, `ma-backend-sdk-landscape`, `ma-backend-sdk-python`, `ma-backend-sdk-typescript`, `ma-backend-sdk-dart`, `ma-openai-responses-*` | versions ; `openai-go` v4 (guide de migration officiel) ; `a2a-go` 2.9.0 (changements de comportement) |
| `realtime-voice/` | `rt-gpt-live-overview`, `rt-openai-realtime-vs-live`, `rt-gpt-live-session-config`, `rt-gpt-live-delegation`, `rt-gpt-live-sideband`, `rt-gpt-live-lifecycle`, `rt-flutter-webrtc-overview`, `rt-gemini-live-models`, `rt-gemini-firebase-ai-dart` | `gpt-live-1` déprécié, `gpt-live-1.1`, mode *standby* ; `flutter_webrtc` 1.7.0 ; `firebase_ai` 5.2.0 ; modèles Gemini Live à relire |
| `agent-protocols/` | `proto-a2a-overview`, `proto-a2a-go-*`, `proto-a2a-dart-sdk`, `proto-mcp-overview`, `proto-mcp-deprecations`, `proto-mcp-dart-sdks`, `proto-agui-overview`, `proto-protocol-map` | révisions de spécification A2A et MCP ; SDK |
| `flutter-architecture/`, `performance/` | `arch-pub-workspaces`, `arch-analyzer-plugins`, `perf-*` qui citent « Flutter 3.47 » | Flutter 3.50 / Dart 3.14 : changements cassants, Material découplé (`material_ui`), desktop Linux |
| `flutter-di-state/`, `testing/` | `bloc-packages-versions`, `di-setup-versions`, `test-bloc-test`, `test-bdd-widget-test`, `test-very-good-analysis` | correctifs `bloc` ; `bdd_widget_test` 3.1.0 ; plafonds `build_runner` et `bloc_test` à réévaluer |
| `design-system/` | `ds-widgetbook-versions`, `ds-widgetbook-4-beta`, `ds-widgetbook-4-risks`, `ds-material-ui-decoupling` | Widgetbook 4.0.0-beta.15, toujours pas de 4.0 stable ; `material_ui` |

La liste est un minimum : balayer aussi toute note dont `updated` est antérieur au 2026-11-01 et dont le sujet est un modèle, un SDK, un paquet ou un protocole (`grep -l` sur les noms de paquets et de modèles).

### B. Bonnes pratiques
Relire les notes `status: opinion` et les règles de AGENTS.md § 2 contre l'état de l'art relevé en A, et consigner le résultat dans une note de synthèse datée (`knowledge/` domaine concerné) : ce qui tient, ce qui change, ce qui est à décider. Points à examiner au minimum :
- isoler le moteur A2UI derrière un adaptateur maison ([genui-migration-0-10], opinion) : toujours utile avec `MessageProcessor` ?
- validation A2UI côté client ([genui-a2ui-security]) face au décodage plus strict d'`a2ui_core` ;
- Bloc sans Cubit, `get_it` + `injectable` par constructeur, FSD : recommandations officielles inchangées ?
- patron voix → délégation unique → orchestrateur ([ma-target-architecture]) face aux nouveautés de l'API Live (délégation, Decisions, *standby*) ;
- épinglage exact des versions expérimentales (pdr-0010) une fois le talk passé.

Une pratique qui devrait changer n'est **pas** changée ici : elle devient une proposition (ADR `proposée` via `kb-curate`, ou `Q-xx` via `product-curate`) pour le porteur.

### C. Index
`index.yaml` de chaque domaine touché, `knowledge/index.yaml` (`tasks`, `entrypoints`, descriptions de domaine qui citent « genui 0.10.x » ou « Flutter 3.47 »), `knowledge/tags.yaml`.

## Critères d'acceptation
- [ ] Chaque note modifiée a `updated` ≥ 2026-12-04 et une source officielle relue à cette date
- [ ] Plus aucune note ne présente `genui`, `gpt-live-1`, A2UI v0.9 ou Flutter 3.47 comme l'état courant ; les relevés datés (spikes, ADR, notes de projet) restent tels quels
- [ ] Les § 8 et « non revérifié » de `research.md` sont traités : fait vérifié et noté, ou écrit « non vérifié » dans la note
- [ ] Note de synthèse des bonnes pratiques écrite ; propositions de changement remontées, aucune tranchée
- [ ] `python3 -I knowledge/_tools/kb_lint.py` et `python3 -I product/_tools/product_lint.py` : 0 erreur
- [ ] `tools/loop/gate.sh --full` vert
- [ ] `specs/progress.md` : liste des notes créées, corrigées, et des propositions pour le porteur

## Questions ouvertes
Aucune à ce stade. Toute pratique remise en cause par B devient une `Q-xx` non bloquante.
