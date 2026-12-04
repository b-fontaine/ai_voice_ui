---
id: perf-audio-packages
title: Packages audio et temps réel — versions pub.dev (2026-12-04)
tags: [audio, packages, versions, record, flutter_soloud, flutter_webrtc]
status: verified
updated: 2026-12-04
sources:
  - https://pub.dev/api/packages/record
  - https://pub.dev/packages/record/changelog
  - https://pub.dev/api/packages/flutter_soloud
  - https://pub.dev/packages/flutter_soloud/changelog
  - https://pub.dev/packages/flutter_webrtc/changelog
  - https://pub.dev/api/packages/flutter_bloc
links: [perf-audio-latency, perf-audio-visualizer-60hz, perf-web-wasm-build, proj-avw-overview, rt-flutter-webrtc-overview, ma-package-versions, proto-rtc-flutter-packages]
---
# Versions relevées via l'API pub.dev le 2026-12-04 (relevé du 2026-10-26 remplacé)

| Package | Dernière version | Publiée | Rôle |
|---|---|---|---|
| `record` | 7.2.0 | 2026-11-11 | capture micro, `startStream` en PCM16 (Android, iOS, web, Windows, macOS, Linux) |
| `flutter_soloud` | 5.5.0 | 2026-12-03 | lecture faible latence, injection PCM temps réel, onde et FFT temps réel |
| `flutter_webrtc` | 1.7.0 | 2026-11-27 | transport WebRTC (OpenAI) |
| `flutter_bloc` | 9.1.2 | 2026-11-25 | état |
| `just_audio` | 0.10.6 | 2026-06-29 | lecture fichiers et flux, non optimisé pour le PCM temps réel |
| `audio_session` | 0.2.4 | 2026-06-29 | catégorie de session iOS/Android |
| `flutter_sound` | 9.30.0 | 2025-11-27 | alternative |
| `flutter_pcm_sound` | 3.3.3 | 2025-10-04 | lecture PCM brute (non évalué) |

**Ce qui a changé depuis le 2026-10-26 (changelogs) :**
- `record` 7.2.0 : `RecordConfig.audioRouteChange` (pause, suivre ou arrêter quand l'entrée disparaît), `onStopped()` avec la raison (`RecordStopReason`) ; iOS et macOS passent par `record_darwin`. Défauts de `RecordConfig` inchangés (AAC, 44,1 kHz, stéréo).
- `flutter_soloud` 5.3.0 (2026-11-13) : **injection PCM temps réel** `setRealtimeStream` (Float32 ou Int16, depuis l'isolate principal, un isolate dédié ou le web, ring buffer avec micro-fondus en cas de famine), sources audio procédurales, filtres DSP maison, hôte VST3 sur desktop ; 5.4.x et 5.5.0 : correctifs de l'anneau de rendu, filtres ordonnés.
- `flutter_webrtc` 1.7.0 : libwebrtc m150.7871.09 sur toutes les plateformes, paire de candidats ICE sélectionnée ; aucune API retirée (détails : [[proto-rtc-flutter-packages]]).
- `ai_voice_widget` épingle `flutter_webrtc ^1.3.1` (voir [[proj-avw-overview]]).

## ⚠️ Pièges
- `setRealtimeStream` est décrit par le changelog ; l'API reference n'a pas été relue (non vérifié le 2026-12-04) : la lire avant de coder un lecteur PCM.
- Wasm : le changelog de `flutter_soloud` annonce des builds web mono et multi-thread (AudioWorklet si la page est cross-origin isolated) et la compatibilité « Web et WASM » de `realtime_stream.dart` (5.3.2). Un build Flutter `--wasm` avec `record` ou `flutter_soloud` : non vérifié le 2026-12-04.
- `record` sous Linux exige `parecord`, `pactl` et `ffmpeg` (voir [[perf-desktop-specifics]]).
- Ces versions évoluent vite (`flutter_soloud` a publié 8 versions en trois semaines) : réviser cette note à chaque montée de SDK.
