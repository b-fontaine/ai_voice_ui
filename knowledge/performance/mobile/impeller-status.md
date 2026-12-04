---
id: perf-impeller-status
title: Impeller — état par plateforme (Flutter 3.50)
tags: [impeller, android, ios, desktop, renderer, vulkan]
status: verified
updated: 2026-12-04
sources:
  - https://docs.flutter.dev/perf/impeller
  - https://flutter.dev/blog/whats-new-in-flutter-3-47
  - https://flutter.dev/blog/whats-new-in-flutter-3-50
links: [perf-shader-jank, perf-desktop-specifics, perf-web-renderers]
---
# Impeller est le renderer par défaut partout, sauf sur le web

Doc Impeller relue le 2026-12-04 (elle reflète Flutter 3.50 ; stable courant 3.50.1) : rien n'a changé depuis le relevé du 2026-10-26 sur 3.47. Impeller est le défaut sur iOS et Android API 29+ « depuis la 3.27 », sur desktop depuis la 3.47 (backends Metal/Vulkan cités par le blog 3.47).

| Plateforme | Défaut | Opt-out |
|---|---|---|
| iOS | Impeller, seul moteur supporté | impossible |
| Android API 29+ avec Vulkan | Impeller | possible |
| Android < 29 ou sans Vulkan | repli automatique sur OpenGL | — |
| macOS / Windows / Linux | Impeller (depuis 3.47) : Metal sur macOS, Vulkan sur Windows/Linux | temporaire |
| Web | Skia (CanvasKit/skwasm) | sans objet |

**Opt-out pour le débogage (Android, macOS, Linux, Windows) :** `flutter run --no-enable-impeller`.

**Opt-out en production sur Android**, dans `AndroidManifest.xml` sous `<application>` :

```xml
<meta-data android:name="io.flutter.embedding.android.EnableImpeller"
           android:value="false" />
```

Pour le desktop, voir [[perf-desktop-specifics]].

## ⚠️ Pièges
- Les opt-outs desktop **seront supprimés** dans une version future (toujours annoncé pour 3.50, sans date). Aucune annonce de ce type pour Android. Ne pas en dépendre.
- Une app peut tourner sous Impeller sur un Android récent et sous OpenGL sur un ancien. Profiler sur un appareil bas de gamme ancien (API < 29) en plus d'un appareil récent.
- Pour signaler un bug : titre préfixé `[Impeller]`, appareil, puce, et trace de performance exportée.
