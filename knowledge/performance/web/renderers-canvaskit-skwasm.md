---
id: perf-web-renderers
title: Flutter web — renderers CanvasKit et skwasm
tags: [web, renderer, canvaskit, skwasm, wasm]
status: verified
updated: 2026-12-04
sources:
  - https://docs.flutter.dev/platform-integration/web/renderers
  - https://docs.flutter.dev/platform-integration/web/wasm
  - https://docs.flutter.dev/platform-integration/web/initialization
  - https://github.com/flutter/flutter/issues/190039
  - https://github.com/flutter/flutter/issues/193695
  - https://github.com/flutter/flutter/blob/stable/CHANGELOG.md
links: [perf-web-wasm-build, perf-web-coop-coep, perf-web-initial-load, perf-impeller-status]
---
# Deux renderers : CanvasKit (JS) et skwasm (Wasm)

Flutter web dessine via CanvasKit ou skwasm, sur WebGL/WebGPU. Le renderer HTML n'existe plus. Un `flutter build web` classique (dart2js) utilise **toujours CanvasKit**. Un build `--wasm` choisit **skwasm** à l'exécution et retombe sur dart2js + CanvasKit si le navigateur ne convient pas.

Relevé du 2026-10-26 (stable 3.47), relu le 2026-12-04 sur la doc 3.50 (pages renderers, Wasm, initialisation) : inchangé.

- Impeller **n'est pas** utilisé sur le web : le web reste sur Skia (CanvasKit/skwasm).
- skwasm peut rendre sur un thread dédié (web worker), mais seulement avec les en-têtes COOP/COEP (voir [[perf-web-coop-coep]]).
- Pour forcer un renderer, dans `flutter_bootstrap.js` :

```js
_flutter.loader.load({
  config: {
    renderer: 'canvaskit',          // ou 'skwasm'
    canvasKitVariant: 'auto',       // 'full' | 'chromium' (plus léger, Chromium seul)
    forceSingleThreadedSkwasm: false,
  },
});
```

- `verboseBuildSelection: true` affiche dans la console pourquoi un build (JS ou Wasm) a été retenu ; `suppressMultithreadingWarning` masque l'avertissement émis quand skwasm tourne en mono-thread faute de COOP/COEP ; `wasmAllowList` choisit les moteurs qui reçoivent le build Wasm.
- À l'exécution, on détecte le build Wasm avec `const isWasm = bool.fromEnvironment('dart.tool.dart2wasm');`.

## ⚠️ Pièges
- Avec un `onEntrypointLoaded` custom, le `config` **n'est pas transmis** : il faut passer les options à `initializeEngine({...})`.
- Bug skwasm multi-thread : corruption du heap Wasm lors de layout de texte et rasterisation concurrents ([flutter#190039](https://github.com/flutter/flutter/issues/190039)). Son correctif (#190048, caches de glyphes par thread, livré en 3.50.0) a ouvert une course sur l'état FreeType partagé ([flutter#193695](https://github.com/flutter/flutter/issues/193695) : accès mémoire hors limites, blocages, en multi-thread sous COOP/COEP seulement), corrigée dans **3.50.1** (CHANGELOG stable). En multi-thread, viser 3.50.1 au moins ; garder `forceSingleThreadedSkwasm` comme levier de repli.
