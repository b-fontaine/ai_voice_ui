---
id: proto-rtc-flutter-packages
title: Temps réel — packages Flutter (WebRTC, WebSocket, SSE)
tags: [rtc, flutter, pub.dev, webrtc, websocket, sse]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/api/packages/mcp_dart, https://pub.dev/api/packages/ag_ui, https://pub.dev/api/packages/web_socket_channel, https://pub.dev/api/packages/sse_channel, https://pub.dev/packages/flutter_webrtc, https://pub.dev/packages/flutter_webrtc/changelog, https://pub.dev/packages/webrtc_interface/changelog, https://github.com/webrtc-sdk/webrtc-build/releases, https://pub.dev/packages/web_socket_channel, https://pub.dev/packages/web_socket_channel/changelog, https://pub.dev/packages/sse_channel, https://pub.dev/packages/genui_a2a, https://pub.dev/packages/ag_ui]
links: [rt-graceful-close, proto-rtc-transport-choice, proto-a2a-dart-sdk, proto-agui-dart-sdk, proto-mcp-dart-sdks, rt-flutter-webrtc-overview, proj-avw-risks]
---
# Briques de transport Flutter (versions pub.dev relevées le 2026-12-04)

| Besoin | Package | Version | Éditeur | Plateformes |
|---|---|---|---|---|
| WebRTC (audio + DataChannel) | `flutter_webrtc` | 1.7.0 (2026-11-27) | flutter-webrtc.org (vérifié) | Android, iOS, macOS, Windows, Linux ; web marqué supporté dans le tableau de fonctions |
| WebSocket | `web_socket_channel` | 3.0.3 (2025-04-17) | tools.dart.dev | toutes, web compris (`WebSocketChannel.connect`) |
| SSE | `sse_channel` | 0.2.2 (2025-10-07) | jamiewest.dev | toutes, web compris |
| Client AG-UI (SSE) | `ag_ui` | 0.3.0 (2026-06-24, pré-1.0) | community.ag-ui.com | toutes |
| Client MCP (Streamable HTTP) | `mcp_dart` | 2.4.5 (2026-12-03) | leehack.com | toutes (web : client HTTP seulement) |

## `flutter_webrtc` 1.7.0 (relevé le 2026-12-04)
- libwebrtc **150.7871.09** sur toutes les plateformes (1.6.3 : m150.7871.07 sur Windows/Linux) ; exige `webrtc_interface` 1.6.0 et `dart_webrtc` 1.9.0.
- Ajouts seulement : changement de la paire de candidats ICE sélectionnée (`onSelectedCandidatePairChanged`, `RTCIceCandidatePair`), `usernameFragment` sur les candidats. Aucune API retirée ni dépréciée ; `stop`/`close`/`dispose` inchangés (comparaison `diff -r` 1.6.3 / 1.7.0) ; `linux/CMakeLists.txt` identique.
- Linux/Windows : le binaire libwebrtc est téléchargé au premier build depuis **`github.com/webrtc-sdk/webrtc-build/releases`** (`third_party/libwebrtc_version.ini`), et non plus depuis `webrtc-sdk/libwebrtc`.

## Règles d'architecture (opinion)
- Chaque transport est encapsulé dans la **couche data**, derrière une interface de repository, et injecté via `get_it`/`injectable`.
- Le domaine ne voit que des `Stream` typés, jamais `RTCPeerConnection` ou `WebSocketChannel`.
- Il faut un **seul propriétaire** du micro (WebRTC ou `record`) à la fois, sinon les deux runners se disputent l'AEC (voir proj-avw-risks).

⚠️ **Pièges**
- `web_socket_channel` 3.0.3 date du 2025-04-17. Il est stable ; son implémentation web est passée à `package:web` en 2.4.1 « to support WebAssembly compilation ».
- `sse_channel` 0.2.2 n'a pas bougé depuis 2025-10-07 ; son principal utilisateur connu, `genui_a2a`, est arrêté ([proto-a2a-dart-sdk]).
- **Chaîne d'approvisionnement** : `third_party/CMakeLists.txt` télécharge le zip libwebrtc par `file(DOWNLOAD …)` **sans `EXPECTED_HASH`** (vérifié en 1.7.0). Relever l'empreinte SHA-256 de l'archive et la contrôler (ou mettre l'archive en cache vérifié) dans une CI qui construit pour Linux.
- Les tests unitaires ne touchent pas le code natif : après une montée qui change libwebrtc, `flutter build linux` et un essai réel au micro (négociation SDP, annulation d'écho, `stop`/`close` puis redémarrage avec micro libéré) restent nécessaires.
