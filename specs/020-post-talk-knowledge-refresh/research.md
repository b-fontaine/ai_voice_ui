# Relevé du 2026-12-04 : ce qui a changé depuis le gel du 2026-11-12

Relevé fait hors boucle, à la demande du porteur, pour cadrer les fonctionnalités 020 à 025. Chaque ligne « vérifié » a été lue à la source le 2026-12-04 (API pub.dev, proxy Go, releases GitHub, pages officielles). Ce fichier est un **point de départ daté** : la fonctionnalité 020 revérifie chaque fait avant de l'écrire dans `knowledge/`, et ce fichier n'est pas une note de la base.

## 1. UI générative : `genui` → paquets A2UI

| Élément | Dépôt | Dernière version | Nature | Source |
|---|---|---|---|---|
| `genui` | 0.10.4 | 0.10.4 (2026-09-29) | **arrêté** (`isDiscontinued`), `replacedBy: a2ui_flutter` | `https://pub.dev/api/packages/genui` |
| `genui_a2a` | hors stack (spike) | 0.10.1 (2026-07-20) | **arrêté**, sans remplaçant déclaré | `https://pub.dev/api/packages/genui_a2a` |
| `a2ui_core` | 0.1.1 | **0.10.0** (2026-12-01) | 9 versions mineures, plusieurs cassantes ; SDK Dart ≥ 3.13.0 depuis 0.9.0 ; dépend de `json_schema_builder ^0.1.7` | `https://pub.dev/api/packages/a2ui_core`, CHANGELOG |
| `a2ui_flutter` | absent | **0.6.0** (2026-12-01) | remplaçant officiel ; exige `a2ui_core ^0.10.0`, Dart ≥ 3.13.0, **Flutter ≥ 3.47.0** | `https://pub.dev/api/packages/a2ui_flutter` |
| `a2ui_agent` | absent | 0.6.0 (2026-12-01) | prompts et analyse du flux d'un modèle ; inutile ici (l'app ne parle à aucun LLM, pdr-0036) | `https://pub.dev/api/packages/a2ui_agent` |
| `json_schema_builder` | 0.1.7 | 0.1.7 | à jour | pub.dev |

Faits de migration (guide officiel `dart_genui_to_1_0.md` du dépôt `a2ui-project/a2ui`, dossier `.agents/skills/a2ui-migration/`) :

- Correspondances : `SurfaceController` → `MessageProcessor` ; `A2uiMessage` → `AgentToRendererMessage` ; `Surface` → `A2uiSurface` ; `CatalogItem` / `Catalog` → `ComponentImplementation` / catalogue dérivé (`v0_9.basicCatalog().derive(...)`) ; `BoundObject` → `ComponentProps`.
- Un seul `MessageProcessor` lit `"v0.9"`, `"v0.9.1"` et `"1.0"`. Le guide recommande de **garder v0.9 tant que l'agent ne change pas dans la même étape**, puis de passer à v1.0 avec l'agent. Imports v0.9 : `package:a2ui_flutter/v0_9/basic_catalog.dart` et `CommonSchemas` ; v1.0 : `package:a2ui_flutter/basic_catalog.dart` et `CommonSchemasV1`.
- `AgentToRendererMessage.fromJson` refuse les champs inconnus et accepte trois versions : une app qui veut rester stricte sur une version vérifie `version` avant `fromJson`.
- Un second `createSurface` sur une surface existante est refusé (`INTEGRITY_ERROR`).
- `a2ui_flutter` 0.1.0 : un composant absent, de type inconnu ou cyclique **ne rend rien** (plus d'indicateur ni de diagnostic rouge) ; les erreurs partent sur les écouteurs d'erreur de la surface.
- `a2ui_flutter` ne ré-exporte pas tout : un paquet qui importe `a2ui_core` le déclare en `dependencies`. Dans un workspace pub, tous les membres montent ensemble.
- Markdown et `openUrl` ne sont plus intégrés ; `audioplayers_linux` et `url_launcher_linux` quittent les plugins Linux (constat de la PR #9 : le build n'exige plus les en-têtes GStreamer pour ces plugins).
- **À venir (section « Unreleased » d'`a2ui_flutter`)** : passage de `package:flutter/material.dart` au paquet découplé `material_ui ^1.0.0`, et rendu Markdown simple des `Text`. La prochaine version demandera donc une migration Material côté app.

PR #9 du dépôt (`migrate-to-a2ui`, équipe A2UI, 2026-11-10) : migration générée vers `a2ui_core` 0.6.0 / `a2ui_flutter` 0.2.0, fil v0.9, 91 fichiers, CI verte le 2026-11-11. Elle n'est plus fusionnable (conflit sur `product/decisions/index.yaml` : elle crée une `pdr-0091`, numéro pris depuis) et vise des versions dépassées. Elle reste une **référence de lecture** : son message de commit liste quatre points que le guide ne couvre pas (vérification de version dans `A2uiDecoder`, propriété `data` traitée comme liaison, `DataModel.set` qui copie, fixtures `components: []` refusées par `minItems: 1`). Branche locale de lecture : `git fetch origin pull/9/head:pr-9-a2ui`.

## 2. Spécification A2UI

| Version | Statut | Source |
|---|---|---|
| v1.0 | **courante** | `specification/versions.json` du dépôt A2UI, `https://a2ui.org/specification/versions.json` |
| v0.9.1 | précédente | idem |
| v0.9 | précédente (celle du dépôt, pdr-0018) | idem |
| v0.8 | dépréciée | idem |

Vérifié dans le guide d'évolution v1.0 (`https://a2ui.org/specification/v1.0-evolution-guide/`) :
- préfixe `@` réservé aux clés de protocole : `path` → `@path`, `call` → `@call` ; clés d'enveloppe des composants `@accessibility`, `@checks`, `@metadata`, `@catalogId` ;
- la valeur de version sur le fil est `"1.0"` (sans `v`) ;
- un catalogue écrit pour v0.9 ne sert pas tel quel à un moteur v1.0 : il est reconstruit (`protocolVersion: 1.0`).

Lu dans le même guide mais **non revérifié** (à confirmer par 020 et 024) : `callFunction` remplacé par `callRendererFunction`, nouveau couple `callAgentFunction` / `agentFunctionResponse` ; `createSurface` perd `theme`, `catalogId` y devient facultatif ; type MIME `application/a2ui+json`.

## 3. Voix temps réel

| Élément | Dépôt | Dernier état | Nature | Source |
|---|---|---|---|---|
| Modèle `gpt-live-1` | défaut de `VOICE_MODEL` (`docker-compose.yaml`) | **déprécié le 2026-12-01, arrêt le 2027-06-01**, remplaçant `gpt-live-1.1` | dépréciation | `https://developers.openai.com/api/docs/deprecations` |
| Modèle `gpt-live-1.1` | — | publié le 2026-11-19 ; « dans une configuration de session Live existante » ; mode *standby* configurable en WebRTC | nouveau modèle | `https://developers.openai.com/api/docs/changelog` |
| `openai-go` | v3.90.0 | **v4.1.0** (2026-12-03) ; v3.111.0 (2026-12-01) dernière v3 | **majeure cassante** : imports `/v3` → `/v4`, « Live API : update delegation tool choices and Decisions types », authentification (HTTPS exigé pour les requêtes distantes authentifiées), API retirées | releases GitHub `openai/openai-go`, guide `docs/MIGRATION_4.0.0.md` |
| `flutter_webrtc` | 1.6.3 | 1.7.0 (2026-11-27) | mineure ; `dart_webrtc ^1.9.0`, `webrtc_interface ^1.6.0` | pub.dev |
| `firebase_ai` | hors code (notes seulement) | 5.2.0 (2026-11-16) ; Flutter ≥ 3.44.0 | mineure | pub.dev |

## 4. Protocoles d'agents

| Élément | Dépôt | Dernière version | Nature | Source |
|---|---|---|---|---|
| `a2a-go/v2` | v2.7.0 | **v2.9.0** (2026-11-17) | mineures ; v2.9.0 a une section « Behavior Changes » : historique tronqué à `Config.HistoryLength` dans `SendMessage` / `SendStreamingMessage`, `contextId` par défaut sur une réponse message, erreurs HTTP JSON-RPC typées, événements de flux inconnus ignorés | releases GitHub `a2aproject/a2a-go` |
| Paquet Dart `a2a` | hors code | 4.3.1 | inchangé | pub.dev |
| `mcp_dart` | hors code | 2.4.5 (2026-12-03) | correctifs | pub.dev |
| `dart_mcp` | hors code | 0.5.2 stable, 0.6.0-beta.0 (2026-11-18) | pré-version | pub.dev |
| `modelcontextprotocol/go-sdk` | hors code | v1.9.0 (2026-11-17) | mineure | proxy Go |

Non revérifié (pistes de la recherche, à confirmer par 020) : spécification A2A toujours v1.0.1 ; révision MCP 2026-07-28 (suppression du handshake `initialize`, dépréciation de roots, sampling et logging).

## 5. Socle Flutter / Dart

| Élément | Dépôt | Dernière version | Nature | Source |
|---|---|---|---|---|
| Flutter / Dart | 3.47.9 / 3.13.7 | **3.50.1 / 3.14.0** (2026-11-20) ; 3.50.0 le 2026-11-11 | nouvelle version stable | `releases_linux.json` de Flutter |
| `bloc` / `flutter_bloc` / `bloc_concurrency` | 9.2.1 / 9.1.1 / 0.3.0 | 9.2.2 / 9.1.2 / 0.3.1 (2026-11-24 et 25) | correctifs | pub.dev |
| `bloc_test` | non utilisé (bloqué par `test_api`, [test-bloc-test]) | 10.0.1 (2026-11-25) | à réévaluer sous Flutter 3.50 | pub.dev |
| `build_runner` | 2.16.1 (plafonné, pdr-0090) | 2.17.1 | à réévaluer sous Flutter 3.50 | pub.dev |
| `bdd_widget_test` | 3.0.4 | 3.1.0 (2026-11-13) | mineure | pub.dev |
| `widgetbook` | 4.0.0-beta.14 | 4.0.0-beta.15 (2026-11-02) ; **pas de 4.0 stable** (stable = 3.25.0) | pré-version | pub.dev |
| `test` | 1.31.1 | 1.33.0 | mineure, liée à `test_api` du SDK | pub.dev |

> **Corrigé par 021 (2026-12-04, essais de résolution sous le SDK 3.50.1, `specs/021-flutter-3-50-dependency-bump/research.md` § 4-5)** : `test` 1.33.0 exige `test_api` 0.7.15, le SDK 3.50.1 épingle 0.7.14 → la version retenue est **1.32.0** ; `build_runner` 2.17.1 et `bdd_widget_test` 3.1.0 exigent `build` 5, bloqué par `injectable_generator` 3.1.3 et `widgetbook` (`build ^4`) → `build_runner` reste 2.16.1, `bdd_widget_test` passe à 3.0.5. Les changements cassants de Flutter 3.50 (dépréciation de `package:flutter/material.dart`, `material_ui`) et les changelogs de `widgetbook` beta.15, `bdd_widget_test` 3.1.0 et `flutter_webrtc` 1.7.0 ont été lus par 021.
| `get_it`, `injectable`, `injectable_generator`, `freezed`, `http`, `web_socket_channel`, `flutter_lints`, `collection`, `meta`, `crypto`, `fake_async` | — | inchangés | à jour | pub.dev |

Non vérifié : la liste des changements cassants de Flutter 3.50 et Dart 3.14 (page « breaking changes » de docs.flutter.dev), dont le découplage Material (`material_ui`). À lire par 021 avant la montée.

## 6. Backend Go

| Élément | Dépôt | Dernière version | Nature | Source |
|---|---|---|---|---|
| Go | 1.27.3 | **1.27.4** (1.26.11 pour la branche précédente) ; pas de 1.28 | correctif (contenu de sécurité à lire dans les notes de version) | `https://go.dev/dl/?mode=json` |
| `coder/websocket` | v1.8.15 | v1.8.15 | à jour | proxy Go |
| `pion/webrtc/v4` | v4.2.26 (spikes seulement) | v4.2.29 | correctifs | proxy Go |

## 7. Incompatibilités croisées relevées

1. `genui` 0.10.4 exige `a2ui_core ^0.1.0` : impossible de monter `a2ui_core` sans retirer `genui`. Les 30 fichiers qui importent `a2ui_core` 0.1.1 et les 42 qui importent `genui` changent dans la même fonctionnalité.
2. `a2ui_flutter` 0.6.0 se résout sous Flutter 3.47.9 comme sous 3.50.1 : la montée de Flutter et la migration A2UI sont indépendantes. La version suivante d'`a2ui_flutter` exigera `material_ui` : monter Flutter d'abord évite de refaire le travail.
3. Le backend Go écrit l'A2UI à la main (`"version": "v0.9"` dans plus de 80 endroits, tests compris) et ne dépend d'aucun paquet A2UI : la migration des paquets Dart ne le touche pas ; le passage à v1.0 le touche en entier, avec le contrat `contracts/a2ui/genesis/v1` et les journaux de rejeu.
4. `openai-go` v4 change les types de délégation de l'API Live : le changement de modèle (`gpt-live-1.1`) et le changement de SDK touchent le même code et se testent ensemble.
5. `build_runner` et `bloc_test` étaient plafonnés par le `test_api` épinglé par Flutter 3.47 ; à réévaluer une fois sous 3.50.

## 8. Ce que la recherche automatique n'a pas couvert

Le workflow de recherche du 2026-12-03 a confirmé 5 faits (tous dans les sections 1 et 2) ; les autres vérifications ont échoué pour une raison technique (jeton expiré), d'où la revérification manuelle ci-dessus. Restent sans source lue : changements cassants de Flutter 3.50, notes de sécurité de Go 1.27.4, changelog détaillé de `widgetbook` beta.15, de `bdd_widget_test` 3.1.0 et de `flutter_webrtc` 1.7.0, AG-UI, Gemini Live (modèles et sessions).
