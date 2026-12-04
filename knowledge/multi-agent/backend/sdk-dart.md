---
id: ma-backend-sdk-dart
title: SDK Dart côté serveur — faits vérifiés (2026-10-27, A2UI revu le 2026-12-04)
tags: [backend, dart, sdk, gpt-live, mcp, a2a, a2ui]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/openai_dart, https://pub.dev/packages/googleai_dart, https://pub.dev/packages/mcp_dart, https://pub.dev/packages/a2a, https://pub.dev/api/packages/a2ui_core, https://pub.dev/api/packages/a2ui_agent, https://pub.dev/api/packages/genui, https://pub.dev/api/packages/genui_a2a, https://ai.google.dev/api/live#AuthToken, https://docs.temporal.io/encyclopedia/temporal-sdks, https://pub.dev/packages/dartastic_opentelemetry]
links: [ma-backend-sdk-landscape, genui-overview, genui-migration-to-a2ui-packages, proto-mcp-dart-sdks, proto-a2a-dart-sdk, genui-a2a-connector]
---
# Écosystème Dart serveur (archives pub.dev inspectées le 2026-10-27 ; A2UI revu le 2026-12-04)

Dernières versions au 2026-12-04 : [[ma-backend-sdk-landscape]]. Les faits ci-dessous portent sur les versions nommées.

**GPT-Live — `openai_dart` 11.0.1 (communautaire, non affilié à OpenAI)** : le code type `LiveDelegationCreated`, `session.thinking/commentary.appended`, l'attach `/live/sessions/{id}/attach`, `delegation.type` (`client` par défaut), limite de 500 tokens. Aucun modèle Live figé : `gpt-live-1` se passe en paramètre.

**Gemini — `googleai_dart` 13.0.0 (communautaire)** : Live (`createLiveClient`) et Auth Tokens. En REST, le champ s'appelle `bidiGenerateContentSetup` (+ `fieldMask`) ; `liveConnectConstraints` est le nom des SDK google-genai.

**MCP — `mcp_dart` 2.4.3** : préfère 2026-07-28 avec repli, Streamable HTTP, OAuth + PKCE ; conformité auto-déclarée.

**A2A** : pas de SDK officiel Dart. `a2a` 4.3.1 = spec v0.3, JSON-RPC seul, serveur toujours bloquant, sans auth §4. `genui_a2a` 0.10.1 (arrêté sur pub.dev, relevé le 2026-12-04) parle aussi la forme v0.3 (`message/send`).

**A2UI — `a2ui_core` 0.10.0 et `a2ui_agent` 0.6.0 (labs.flutter.dev, 2026-12-01, API pub.dev relue le 2026-12-04)** : Dart pur, sans Flutter. `a2ui_core` porte messages, data model, liaisons et expressions communs aux moteurs de rendu et aux agents ; `a2ui_agent` (`a2ui_core ^0.10.0`) négocie les catalogues avec le moteur de rendu, enseigne le catalogue au modèle et analyse sa réponse en messages A2UI : c'est un SDK A2UI côté agent en Dart. `genui` 0.10.4, arrêté, épinglait `a2ui_core ^0.1.0` ([[genui-overview]]).

**Manques** : aucun SDK Temporal Dart ; aucun framework d'agents ; `dartastic_opentelemetry` 0.12 pas encore CNCF ; `opentelemetry` déprécié au profit d'`opentelemetry_wk` ; dart_frog sans release depuis ~12 mois.

⚠️ Pièges
- Partager `a2ui_core` entre l'app et un serveur n'est cohérent que si les deux épinglent la même version ; chaque mineure peut casser ([[genui-migration-to-a2ui-packages]]).
