---
id: ma-package-versions
title: Versions de packages publiées (relevées le 2026-12-04)
tags: [multi-agent, versions, pub.dev, dependencies]
status: verified
updated: 2026-12-04
sources: [https://docs.flutter.dev/release/release-notes/release-notes-3.50.0, https://dart.dev/changelog, https://go.dev/doc/devel/release, https://pub.dev/packages/material_ui, https://pub.dev/api/packages/genui, https://pub.dev/api/packages/genui_a2a, https://pub.dev/api/packages/a2ui_core, https://pub.dev/api/packages/a2ui_flutter, https://pub.dev/api/packages/a2ui_agent, https://pub.dev/api/packages/firebase_ai, https://pub.dev/api/packages/a2a, https://pub.dev/api/packages/mcp_dart, https://pub.dev/api/packages/dart_mcp, https://pub.dev/api/packages/openai_dart, https://pub.dev/api/packages/googleai_dart, https://pub.dev/packages/flutter_webrtc, https://pypi.org/pypi/openai-agents/json, https://pypi.org/pypi/google-adk/json, https://pypi.org/pypi/a2ui-agent-sdk/json, https://registry.npmjs.org/@openai/agents, https://github.com/openai/openai-go/releases, https://proxy.golang.org/github.com/modelcontextprotocol/go-sdk/@v/list, https://github.com/a2aproject/A2A/releases]
links: [genui-migration-to-a2ui-packages, ma-openai-go-v4-migration, ds-material-ui-decoupling, proto-rtc-flutter-packages, ma-backend-sdk-go, ma-flutter-event-bus, genui-a2ui-security, ma-otel-genai-spans, proto-a2a-dart-sdk, genui-overview, bloc-packages-versions, perf-audio-packages, proto-mcp-dart-sdks]
---
# Dernières versions publiées, relevées le 2026-12-04 (API pub.dev, PyPI, npm, proxy Go, releases GitHub)

**Socle au 2026-12-04 :** Flutter **3.50.1** / Dart **3.14.0** (2026-11-11) ; Go **1.27.4** (2026-11-10). Sous Flutter 3.50.1, le SDK épingle `test_api` 0.7.14, donc `test` 1.32.0 au plus (1.33.0 exige 0.7.15). Lignes marquées † : socle revu en profondeur (changelogs lus). Les autres lignes donnent la dernière version publiée et sa date, relevées le 2026-12-04 (le relevé du 2026-10-26 est remplacé) ; ce sont des versions publiées, pas des versions visées par un projet.

**Flutter / Dart (pub.dev) :**

| Package | Version | Publiée | Note |
|---|---|---|---|
| `a2ui_core` | 0.10.0 | 2026-12-01 | cœur A2UI en Dart, Dart ≥ 3.13.0 ([[genui-overview]]) |
| `a2ui_flutter` | 0.6.0 | 2026-12-01 | rendu Flutter, `a2ui_core ^0.10.0`, Flutter ≥ 3.47.0 |
| `a2ui_agent` | 0.6.0 | 2026-12-01 | prompt et analyse d'un modèle, `a2ui_core ^0.10.0` |
| `genui` | 0.10.4 | 2026-09-29 | **discontinued**, remplacé par `a2ui_flutter` ; `a2ui_core ^0.1.0` ([[genui-migration-to-a2ui-packages]]) |
| `genui_a2a` | 0.10.1 | 2026-07-20 | **discontinued**, sans remplaçant déclaré ; `genui ^0.10.0` |
| `genui_a2ui` | 0.7.0 | 2026-02-07 | **discontinued**, remplacé par `genui_a2a` |
| `genui_firebase_ai` / `genui_google_generative_ai` | 0.7.1 | 2026-05-04 | **discontinued**, dépendent de `genui ^0.7.0` |
| `firebase_ai` | 5.2.0 | 2026-11-16 | Gemini Live via Firebase AI Logic ; Flutter ≥ 3.44.0 |
| `flutter_webrtc` † | 1.7.0 | 2026-11-27 | libwebrtc m150.7871.09 ([[proto-rtc-flutter-packages]]) |
| `openai_dart` | 13.0.0 | 2026-11-18 | non officiel |
| `googleai_dart` | 14.0.0 | 2026-11-28 | non officiel |
| `a2a` | 4.3.1 | 2026-08-07 | ([[proto-a2a-dart-sdk]]) |
| `mcp_dart` | 2.4.5 | 2026-12-03 | |
| `dart_mcp` | 0.5.2 | 2026-06-29 | pré-version 0.6.0-beta.0 (2026-11-18) |
| `flutter_bloc` / `bloc` † | 9.1.2 / 9.2.2 | 2026-11-25 / 2026-11-24 | `bloc_concurrency` 0.3.1 ([[bloc-packages-versions]]) |
| `material_ui` † | 1.12.0 | 2026-11-30 | Material hors framework ([[ds-material-ui-decoupling]]) |
| `rxdart` | 0.28.0 | 2024-06-14 | |
| `opentelemetry` | 0.18.11+1 | 2026-10-14 | déprécié, ré-exporte `opentelemetry_wk` (constat du 2026-10-26) |

**Backend / SDK agents :**
- `openai-go` : v4.2.0 (2026-12-04) ; dernière v3 : v3.111.0 ([[ma-openai-go-v4-migration]]) ;
- `modelcontextprotocol/go-sdk` : v1.9.0 (2026-11-17, proxy Go) ;
- `a2a-go/v2` † : v2.9.0 (2026-11-17, [[ma-backend-sdk-go]]) ;
- `openai-agents` (Python) : 0.26.2 (2026-12-01) ; `@openai/agents` / `@openai/agents-realtime` (JS) : 0.23.1 (2026-12-01) ;
- `google-adk` (Python) : 2.16.0 (2026-12-03) ;
- spécification A2A : v1.0.1 (2026-05-28), toujours la dernière release ;
- `a2ui` (Python) : `a2ui-agent-sdk` 0.13.0, `a2ui-adk` 0.4.0 (2026-12-01).

⚠️ Info datée : revérifier avant tout ajout dans un `pubspec.yaml` ou un `go.mod`. `genui` et ses satellites sont arrêtés ; les paquets `a2ui_*` montent ensemble et cassent souvent d'une mineure à l'autre ([[genui-overview]]).
