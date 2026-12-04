---
id: proto-a2a-dart-sdk
title: A2A en Dart/Flutter — packages disponibles
tags: [a2a, dart, flutter, sdk, pub.dev]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/api/packages/a2a, https://pub.dev/packages/a2a/versions/4.3.1, https://pub.dev/api/packages/genui_a2a, https://github.com/orgs/a2aproject/repositories, https://a2a-protocol.org/latest/]
links: [proto-a2a-go-v03-compat, proto-a2a-overview, proto-a2ui-pointer, proto-stack-recommendation, genui-a2a-connector, genui-a2ui-transports, ma-package-versions]
---
# A2A en Dart : pas de SDK officiel, un package communautaire en v0.3

Les SDK officiels A2A couvrent Python, JS, Java, .NET, Go et Rust, **pas Dart** (dépôts `a2aproject`, relus le 2026-12-04). Côté pub.dev, relevé le 2026-12-04 :

## `a2a` 4.3.1 (communautaire, publié le 2026-08-07)
- Éditeur vérifié : darticulate.com. Licence MIT. Dart ≥ 3.12.0. Plateformes : Android, iOS, Linux, macOS, Windows (pas de web).
- **Cible la spec A2A v0.3** (README : « implements the A2A Protocol Specification V0.3 ») et ne supporte que JSON-RPC 2.0. Carte servie avec `protocolVersion = '0.3.0'`.
- **Client** : `sendMessage`, `sendMessageStream` (SSE), `getTask`, `cancelTask`, `set/getTaskPushNotificationConfig`, `resubscribeTask`. CLI `a2a_cli_client`.
- **Serveur** : basé sur le micro-framework Darto. On implémente un `AgentExecutor`. Les envois sont toujours traités en mode bloquant.
- Ne gère **ni l'authentification** de la § 4 de la spec (« excepting HTTPS support ») **ni la carte étendue**.
- Le pubspec 4.3.1 tire `genkit` ^0.14.1, `genai_primitives` et `darto` : dépendances lourdes pour un simple client.

## `genui_a2a` 0.10.1 : arrêté
- Marqué `isDiscontinued` sur pub.dev, sans remplaçant déclaré ; il parlait A2A v0.3 et dépendait de `genui` (lui aussi arrêté). Historique et équivalents : [genui-a2a-connector], [genui-a2ui-transports].

## Conséquence (opinion)
- Pour un client Flutter générique A2A **v1.0**, il faut une fine couche maison : `http` + SSE + modèles générés depuis le schéma officiel.
- Un client A2UI sur A2A v0.3 peut s'appuyer sur `a2a` 4.3.1 : c'est ce que fait l'exemple Flutter officiel du dépôt A2UI ([genui-a2a-connector]).
- Une autre option consiste à placer l'orchestrateur A2A côté backend (Python, Go…) et à ne parler à l'app qu'en AG-UI ou A2UI (voir proto-stack-recommendation).

⚠️ **Pièges**
- Le décalage v0.3 / v1.0 casse les noms de méthodes et la forme des Parts.
- Un serveur v1.0 doit servir un binding v0.3 pour ces clients (en Go : [proto-a2a-go-v03-compat]).
