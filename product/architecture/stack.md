---
id: p-ar-stack
title: Stack technologique et versions
area: architecture
status: draft
updated: 2026-12-06
sources: [specs/024-a2ui-v1-0-wire/plan.md, specs/023-voice-gpt-live-1-1-openai-go-v4/status.md, knowledge:ma-openai-go-v4-migration, specs/022-genui-to-a2ui-packages/status.md, knowledge:genui-migration-to-a2ui-packages, specs/021-flutter-3-50-dependency-bump/research.md, specs/021-flutter-3-50-dependency-bump/status.md, specs/013-design-ergonomie/status.md, product/sources/product-description.pdf#p1, product/sources/product-description.pdf#p7, knowledge:ma-package-versions, knowledge:genui-overview, knowledge:bloc-packages-versions, knowledge:di-setup-versions, knowledge:ds-widgetbook-versions, knowledge:ds-widgetbook-4-spike, knowledge:ma-backend-sdk-go, knowledge:adr-0003-backend-go]
links: [pdr-0099-voice-instructions-gpt-live-1-1-template, pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade, pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0097-voice-model-gpt-live-1-1-default, ma-openai-go-v4-migration, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, genui-migration-to-a2ui-packages, genui-custom-catalog-item, proto-a2a-go-v2-9-changes, pdr-0093-flutter-3-50-1-pinned, pdr-0094-go-1-27-4-and-tool-versions-pinned, pdr-0095-material-ui-migration-flutter-3-50, pdr-0092-post-talk-update-scope-and-order, ds-material-ui-decoupling, test-bloc-test, proto-rtc-flutter-packages, p-ar-design-system, pdr-0075-013-design-ergonomics-details-assistant-decided, p-ar-llm-composer, ma-openai-small-model-structured-latency, pdr-0045-app-backend-channel-wss-recommended, pdr-0090-flutter-3-47-9-pinned, pdr-0046-flutter-3-47-8-pinned, pdr-0047-go-and-tool-versions-pinned, pdr-0048-session-log-only-no-otel-signoz, proto-a2a-go-v03-compat, proto-a2a-bindings, proto-a2a-dart-sdk, p-ar-overview, p-ar-frontend, p-ar-backend, p-ar-quality, p-rm-open-questions, p-rm-spikes, pdr-0010-pinned-experimental-versions, pdr-0011-adopt-knowledge-adrs, pdr-0012-voice-provider-openai, pdr-0002-desktop-platform, ma-package-versions, genui-overview, genui-a2a-connector, genui-a2ui-overview, bloc-packages-versions, di-setup-versions, ds-widgetbook-versions, ds-widgetbook-4-spike, ma-backend-sdk-go, ma-backend-stack-recommendation, proj-sk-backend, rt-gpt-live-overview, proto-a2a-overview, test-bdd-widget-test, test-golden-alchemist, test-very-good-analysis, test-mocktail-essentials, test-coverage-ci, perf-desktop-specifics, rt-flutter-webrtc-overview, adr-0001-initial-constraints, adr-0003-backend-go, adr-0004-ds-visual-base-m3, adr-0005-ds-tokens-style-dictionary, adr-0006-ds-no-widgetbook-cloud, adr-0007-ds-design-tool-claude-design, adr-0008-ds-widgetbook-4-beta, rt-gpt-live-session-config, rt-provider-abstraction, ds-widgetbook-4-beta, ds-widgetbook-4-risks, ds-claude-design-overview, ds-claude-design-workflow, ds-tokens-figma-sources, ds-widgetbook-publish-web, ma-backend-stack-options, p-rm-backend-production-plan, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0028-linux-demo-machine]
tags: [stack, versions, flutter, a2ui_core, a2ui_flutter, genui, go, epinglage]
---
# Stack technologique et versions

**En bref.** Toutes les versions ci-dessous sont **reprises de la base `knowledge/`**, avec la date de relevé de la note. Aucune n'est inventée. Les briques expérimentales (Flutter, `a2ui_core`, `a2ui_flutter` ; `genui` jusqu'à 022) doivent être **figées exactement** avec `pubspec.lock` committé (NFR-10, [pdr-0010](../decisions/pdr-0010-pinned-experimental-versions.md)). Flutter est **figé** ([pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md), Q-25) ; Go et outils aussi ([pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md), Q-46). Depuis la fonctionnalité 021 (2026-12-04), les versions du dépôt sont celles des manifestes (`pubspec.yaml`, `pubspec.lock`, `go.mod`) ; la colonne « Relevé » donne la date de la dernière vérification.

> Statut : **draft**. Les versions sont des relevés datés ; les revérifier sur pub.dev / GitHub avant tout ajout ([ma-package-versions]).

Légende statut : **stable** · **bêta** (préversion assumée, cf. talk) · **expérimental** (alpha / pré-1.0 / package jeune).

## Client Flutter desktop

| Technologie | Version | Relevé | Statut | Source |
|---|---|---|---|---|
| Flutter / Dart | **3.50.1 / 3.14.0, figés** ([pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md), qui remplace pdr-0090 ; `pubspec.yaml` et `pubspec.lock` ; montée par `tools/flutter-upgrade.sh`) | 2026-12-04 | stable | [pdr-0092](../decisions/pdr-0092-post-talk-update-scope-and-order.md), [perf-desktop-specifics] |
| `a2ui_core` | **0.10.0**, exacte (`shared/core`, `features/canvas`, apps) ; décodage, `MessageProcessor` en `ValidationConfig.strict` ; lit `"v0.9.1"` et `"1.0"`, d'où la version stricte de `A2uiDecoder` ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) D2) ; depuis 024, un catalogue par version, deux catalogues `genesis` en `strict` ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md) D6) | 2026-12-04 | expérimental | [genui-overview], [genui-migration-to-a2ui-packages] |
| `a2ui_flutter` | **0.6.0**, exacte (`features/canvas`, apps) ; `A2uiSurface`, `ComponentImplementation`, `CatalogImplementation` ; n'exige pas `material_ui` ; une version qui l'exige est acceptée à la prochaine montée (Q-96 tranchée → [pdr-0100](../decisions/pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade.md)) | 2026-12-04 | expérimental | [genui-overview], [genui-custom-catalog-item] |
| ~~`genui`~~ | ~~0.10.4~~ (pdr-0018) : **retiré du dépôt par 022** le 2026-12-04 ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md), qui remplace pdr-0018 pour les paquets ; paquet arrêté) | 2026-12-04 | arrêté | [genui-overview] |
| `genui_a2a` | **hors de la stack de l'app** ([pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md), Q-39 : canal = WSS app-channel maison). Pour mémoire : 0.10.1, **arrêté sur pub.dev sans remplaçant** (relevé du 2026-12-04, [ma-package-versions]) ; appelait `message/stream` (A2A v0.3) ; compatible avec `a2a-go` v2.7.0 via `a2acompat/a2av0` (vérifié en SP-03 le 2026-10-29, [proto-a2a-go-v03-compat]) | 2026-12-04 | arrêté | [genui-a2a-connector], [proto-a2a-bindings], [proto-a2a-dart-sdk], [ma-backend-sdk-go] |
| `json_schema_builder` | 0.1.7, exacte (`features/canvas` : schémas des composants `genesis`) | 2026-12-04 | expérimental | [genui-custom-catalog-item] |
| Protocole A2UI | **v1.0** depuis 024, `"version": "1.0"` exactement, liaison `{"@path": …}`, catalogue `…/genesis/v2` ; constante par pile, sans variable de version ; journaux enregistrés en v0.9 encore rejouables ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md), qui remplace pdr-0096 D1 et D6) ; avant : v0.9 ([pdr-0018](../decisions/pdr-0018-a2ui-v09-genui-0-10-4.md), Q-03 ; [pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) | 2026-12-05 | 1.0 | [genui-a2ui-overview] |
| `flutter_webrtc` | **1.7.0** (`webrtc_interface` 1.6.0, `dart_webrtc` 1.9.0 ; libwebrtc m150), [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md) ; ⚠️ essai au micro avec l'app Flutter non fait : l'essai réel de 023 (2026-12-06) est passé par un client Go, à observer en répétition | 2026-12-04 | stable | [proto-rtc-flutter-packages], [rt-flutter-webrtc-overview] |
| `bloc` / `flutter_bloc` | **9.2.2 / 9.1.2** ([pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | stable | [bloc-packages-versions] |
| `bloc_concurrency` | **0.3.1** (`droppable` corrigé ; [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | pré-1.0 | [bloc-packages-versions] |
| `freezed` / `freezed_annotation` | 4.0.3 / 3.1.0 (exacte) | 2026-10-26 | stable | [bloc-packages-versions] |
| `get_it` / `injectable` / `injectable_generator` | 9.3.0 / 3.0.0 / 3.1.3 | 2026-10-26 | stable | [di-setup-versions] |
| `material_ui` | **1.12.0**, exacte ; seul import Material du dépôt depuis 021 (`package:flutter/material.dart` déprécié en Flutter 3.50, [pdr-0095](../decisions/pdr-0095-material-ui-migration-flutter-3-50.md)) ; `a2ui_flutter` 0.6.0 importe encore `flutter/material` dans son catalogue de base, non chargé ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) | 2026-12-04 | stable | [adr-0004-ds-visual-base-m3], [ds-material-ui-decoupling] |
| `widgetbook` | **4.0.0-beta.15**, exacte (`apps/genesis_widgetbook` ; beta.14 de 013 à 021 ; `resizable_widget 1.0.5` en transitif ; [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | bêta | [adr-0008-ds-widgetbook-4-beta], [ds-widgetbook-versions], [p-ar-design-system](design-system.md) |
| Style Dictionary (Node) | **5.7.1 exacte** (`packages/shared/design_system/tool/package.json` et `package-lock.json`, `npm ci --ignore-scripts` ; développement seulement, jamais dans la porte ; [pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md), qui reprend pdr-0047) | 2026-10-31 | stable | [adr-0005-ds-tokens-style-dictionary], [pdr-0075](../decisions/pdr-0075-013-design-ergonomics-details-assistant-decided.md) D4 |
| `crypto` (Dart) | **3.0.8**, exacte, `dev_dependency` de `shared_design_system` (hash sha256 des tokens) ; déjà au `pubspec.lock` | 2026-10-31 | stable | [pdr-0075](../decisions/pdr-0075-013-design-ergonomics-details-assistant-decided.md) D4 |

## Tests et qualité (client)

| Technologie | Version | Relevé | Statut | Source |
|---|---|---|---|---|
| `bdd_widget_test` | **3.0.5**, plafonnée (3.1.0 exige `build` 5 ; [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | stable | [test-bdd-widget-test] |
| `build_runner` | **2.16.1**, plafonnée (2.17.x exige `build` 5, bloqué par `injectable_generator` 3.1.3 et `widgetbook` ; [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | stable | [di-setup-versions], [ds-widgetbook-versions] |
| `test` | **1.32.0**, plafonnée par le `test_api` 0.7.14 du SDK 3.50.1 (`entities/catalog`, `entities/session` ; [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | stable | [test-bloc-test] |
| `bloc_test` / `bloc_lint` | **non utilisés** ; les Blocs sont testés par `statesAfter` (`testing/bloc_harness`). `bloc_test` 10.0.1 se résout sous Flutter 3.50.1 ; l'adopter relève du porteur ([pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) | 2026-12-04 | stable / pré-1.0 | [test-bloc-test], [bloc-packages-versions] |
| `mocktail` | 1.0.5 | — | stable | [test-mocktail-essentials] |
| `alchemist` (goldens) | 0.14.1 | 2026-10-08 | pré-1.0 | [test-golden-alchemist] |
| `very_good_analysis` | 11.0.0 | 2026-10-26 | stable | [test-very-good-analysis] |
| `very_good_cli` | 1.5.0 | — | stable | [test-coverage-ci] |

## Backend orchestrateur (Go)

| Technologie | Version | Relevé | Statut | Source |
|---|---|---|---|---|
| Go | **1.27.4**, figée dans le `go.mod` de `backend/orchestrator` et `backend/agents` ; image de build `golang:1.27.4@sha256:6c84d962…` ; plancher documenté ≥ 1.26.10 ([pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md), qui remplace pdr-0047) | 2026-12-04 | stable | [adr-0003-backend-go], [proto-a2a-go-v03-compat] |
| `openai-go/v4` (package `live`) | **v4.2.0**, figée dans le `go.mod` de `backend/orchestrator` (023 ; était `openai-go/v3` v3.90.0) ; importée par le seul adaptateur `openailive` ; HTTPS exigé pour toute requête authentifiée ([pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md), historique du 2026-12-05 ; [security.md](security.md)) | 2026-12-05 | expérimental (package jeune) | [ma-openai-go-v4-migration], [ma-backend-sdk-go] |
| `a2a-go/v2` | **v2.9.0** (spec A2A v1.0) ; exception #532 : un événement de flux de type inconnu est ignoré par le client ([pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md)) | 2026-12-04 | stable | [proto-a2a-go-v2-9-changes], [ma-backend-sdk-go], [proto-a2a-overview] |
| `golang.org/x/*` (indirects) | `mod` v0.43.0, `sync` v0.25.0 (les deux modules) ; `net` v0.63.0 (orchestrateur) ; autres au niveau MVS ([pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md)) | 2026-12-04 | stable | — |
| `google/jsonschema-go` | v0.4.3 (validation A2UI) | 2026-10-27 | pré-1.0 | [ma-backend-sdk-go] |
| OpenTelemetry Go | ≥ v1.47 — **non retenu pour la démo** (journal de session seul, [pdr-0048](../decisions/pdr-0048-session-log-only-no-otel-signoz.md)) | 2026-10-27 | stable (conventions `gen_ai.*` en Development) | [adr-0003-backend-go] |
| Godog / testcontainers-go | v0.13.0 / v0.37.0 (versions du kit) | 2026-10-27 | stable | [proj-sk-backend] |
| Temporal sdk-go | v1.50 — non requis pour le MVP (proposition) | 2026-10-27 | stable | [ma-backend-stack-recommendation] |
| MCP `go-sdk` | v1.8.0 — non requis pour le MVP (aucun outil MCP prévu) | 2026-10-27 | stable | [ma-backend-sdk-go] |
| `google.golang.org/genai` | v1.76.0 — seulement si Gemini est retenu | 2026-10-22 | expérimental (jetons) | [ma-backend-sdk-go] |

## Services externes

| Service | Version / modèle | Statut | Source |
|---|---|---|---|
| OpenAI GPT-Live | **`gpt-live-1.1`** par défaut (`VOICE_MODEL`, injecté) ; repli `gpt-live-1` par `.env` (déprécié le 2026-12-01, servi jusqu'au 2027-06-01) ; 0,05 $/min ; voix FR `brise` / `sillage` ; défaut **validé en réel le 2026-12-06 par un client Go (`act1`), pas par l'app Flutter** (essai de 023, VERDICT OK, 0,04 € ; instructions au gabarit, [pdr-0099](../decisions/pdr-0099-voice-instructions-gpt-live-1-1-template.md)) | fournisseur **accepté** ([pdr-0012](../decisions/pdr-0012-voice-provider-openai.md)) ; modèle : décision contrainte [pdr-0097](../decisions/pdr-0097-voice-model-gpt-live-1-1-default.md) | [rt-gpt-live-overview], [rt-gpt-live-session-config] |
| LLM texte de composition A2UI | petit modèle texte OpenAI, **`gpt-6-luna`** retenu par la mesure du 2026-10-30 (p50 1,79 s, p90 2,69 s ; [pdr-0060](../decisions/pdr-0060-small-openai-text-model-guided-a2ui.md), Q-17, [p-ar-llm-composer](llm-composer.md), [ma-openai-small-model-structured-latency]) | décidé, livré par 012 (modèle injecté par `COMPOSER_MODEL`) | — |
| Gemini Live | alternative documentée, non retenue | ouvert | [rt-provider-abstraction] |

## Outillage de conception

| Outil | Usage | Source |
|---|---|---|
| Claude Design | maquettes, prototypes, slides du talk | [adr-0007-ds-design-tool-claude-design] |
| Widgetbook (sans Cloud) | catalogue publié en web statique, goldens locaux | [adr-0006-ds-no-widgetbook-cloud] |

### Contexte repris de `knowledge/` (transféré le 2026-10-28)

| Origine (knowledge) | Contenu |
|---|---|
| [adr-0008-ds-widgetbook-4-beta] (contexte d'origine), [ds-widgetbook-4-beta], [ds-widgetbook-versions] | `widgetbook: 4.0.0-beta.14` adopté le 2026-10-28, épinglé en version exacte (sans `^`), contre la recommandation de l'assistant (attendre la stable). Raison du porteur : démo pour un talk Flutter GenUI, avance de phase assumée ; argument fort pour le talk : la doc v4 a une section GenUI (`CatalogItem` ↔ composant, rejeu de surfaces A2UI en cache). Les notes Widgetbook 3.x restent une référence mais ne s'appliquent pas au code du projet |
| [adr-0008-ds-widgetbook-4-beta], [ds-widgetbook-4-risks] | Issue #1797 (pas de stratégie d'URL `path` ni de liens profonds fiables) : pour la démo, on navigue depuis l'accueil. Issue #1984 (état qui fuit entre stories) : impact direct, le projet étant en Bloc uniquement ; non reproduit par le spike ([ds-widgetbook-4-spike]). Repli : retour à la 3.25.0 stable (avec les notes 3.x) si une bêta casse la démo sans contournement avant la date du talk ; point à suivre dans [spikes.md](../roadmap/spikes.md) |
| [adr-0007-ds-design-tool-claude-design], [ds-claude-design-overview], [ds-claude-design-workflow], [ds-tokens-figma-sources] | Claude Design sert aussi aux slides du talk ; raison complémentaire : cohérent pour un talk, tout l'outillage IA venant du même écosystème. Le projet n'utilise pas Figma. Synchronisation code → design uniquement, décidée et confirmée par le porteur le 2026-10-28 |
| [ds-widgetbook-publish-web] | Build, hébergement et CI de publication du catalogue à la charge de l'équipe (pas de Cloud, [adr-0006-ds-no-widgetbook-cloud]) ; pour une démo en Wasm multi-thread, préférer Firebase Hosting à GitHub Pages (opinion) |
| [ma-backend-stack-options] | Score du panel backend et lentille « Équipe » pour ce projet : [p-rm-backend-production-plan](../roadmap/backend-production-plan.md) § « Socle de production d'origine » |

## Plateformes

| Plateforme | Rôle | Vérification connue |
|---|---|---|
| Linux (x86_64) | **seule cible** ([pdr-0028](../decisions/pdr-0028-linux-demo-machine.md), remplace pdr-0002) | `flutter_webrtc` 1.6.3 vérifié sur la machine de démo ([rt-flutter-webrtc-overview]) ; 1.7.0 : `flutter build linux` et rejeu vérifiés, micro à vérifier en répétition, l'essai de 023 n'ayant pas utilisé l'app ([pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)) ; `genui` 0.10.4 (jusqu'à 022) exigeait les en-têtes GStreamer via `audioplayers_linux` (SP-10) ; depuis 022, `audioplayers_linux` et `url_launcher_linux` ont quitté le registre, rejeu act1/act2 identique ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) ; spike Widgetbook validé sous Linux ([ds-widgetbook-4-spike]) |
| macOS, Windows | plus des cibles ([pdr-0028](../decisions/pdr-0028-linux-demo-machine.md)) | — |

## Points ouverts (registre : [p-rm-open-questions](../roadmap/open-questions.md))

- Versions : Flutter figé ([pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md), Q-25) ; Go figé et Style Dictionary figé à son introduction par 013 (5.7.1) ([pdr-0094](../decisions/pdr-0094-go-1-27-4-and-tool-versions-pinned.md), Q-46). Plafonds à lever quand `injectable_generator` et `widgetbook` passeront à `build` 5 ; essai au micro sous Flutter 3.50.1 non fait (l'essai de 023 du 2026-12-06 est passé par un client Go ; à observer en répétition) ; Q-95 (widget d'erreur de `genui`) : close le 2026-12-05, sans objet depuis 022. `bloc_test` non adopté (porteur, 2026-12-05, [pdr-0093](../decisions/pdr-0093-flutter-3-50-1-pinned.md)). Reste à figer : le modèle texte (mesure J3, [pdr-0060](../decisions/pdr-0060-small-openai-text-model-guided-a2ui.md)).
- Rendu effectif de `genui` sous Linux (historique, avant 022) : ✅ confirmé par SP-10 le 2026-10-29 (en-têtes GStreamer requis) ([pdr-0028](../decisions/pdr-0028-linux-demo-machine.md)). Q-45 (Windows) sans objet.
- ~~Inclusion de `genui_a2a`~~ → tranchée : hors stack de l'app, canal = WSS app-channel maison ; compatibilité A2A v0.3 avec a2a-go vérifiée en SP-03 ([pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md), Q-39).
- ~~Version du protocole A2UI montrée par la démo~~ → tranchée : A2UI v0.9 avec genui 0.10.4 ([pdr-0018](../decisions/pdr-0018-a2ui-v09-genui-0-10-4.md)), puis v0.9 avec `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md), 022) ; v1.0 en 024 ([pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md)).
- ~~Montée vers genui 0.10.6~~ (non publiée, `a2ui_core` embarqué) avant le talk : interdite sans PR dédiée ([pdr-0047](../decisions/pdr-0047-go-and-tool-versions-pinned.md), Q-46).
