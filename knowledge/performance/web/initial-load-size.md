---
id: perf-web-initial-load
title: Flutter web — taille initiale, deferred imports, cache
tags: [web, deferred-loading, bundle-size, caching, startup]
status: verified
updated: 2026-12-04
sources:
  - https://docs.flutter.dev/perf/deferred-components
  - https://docs.flutter.dev/platform-integration/web/wasm
  - https://docs.flutter.dev/platform-integration/web/faq
  - https://docs.flutter.dev/platform-integration/web/initialization
  - https://docs.flutter.dev/deployment/web
  - https://docs.flutter.dev/perf/app-size
  - https://github.com/flutter/flutter/blob/stable/CHANGELOG.md
links: [perf-web-wasm-build, perf-web-renderers, perf-web-multi-view]
---
# Réduire le premier chargement : imports différés et cache par hash

Le premier chargement télécharge le code Dart compilé **plus** le moteur (CanvasKit ou skwasm). Pour l'alléger :

1. **Imports différés**. En JS, chaque bibliothèque différée devient un fichier `*.js` séparé.

```dart
import 'agent_surface.dart' deferred as surface;
Future<void> openSurface() async {
  await surface.loadLibrary(); // appeler tôt pour précharger
  // utiliser surface.* seulement après
}
```

2. **Wasm différé** (disponible depuis 3.50, désactivé par défaut ; doc Wasm relue le 2026-12-04) : `flutter build web --wasm --enable-wasm-deferred-loading`. On personnalise le chargement des modules via `wasmDeferredModulesLoader` dans le bootstrap.
3. **`canvasKitVariant: 'chromium'`** : variante plus légère, à réserver aux cibles 100 % Chromium.
4. **Cache** : `--web-content-hash` (Flutter 3.50+, rendu visible en 3.50, #193040) insère un hash de 8 caractères dans les entrypoints et `assets/**`. Les fichiers hashés passent en `public, max-age=31536000, immutable`, tandis que `index.html`, `flutter_bootstrap.js`, `flutter.js` et `canvaskit/**` sont en `no-cache`. Charger les assets par `rootBundle` : une URL `assets/...` codée en dur renvoie 404.
5. Le service worker de cache n'est plus généré par défaut. Pour du offline, utiliser Workbox par exemple, alimenté par `build/web/precache_manifest.json` (généré avec `--web-content-hash`).

Candidats au différé dans une app voix + UI générative : le catalogue de composants et les écrans rarement ouverts. Le **runner voix**, lui, doit être prêt dès le premier geste utilisateur (opinion).

## ⚠️ Pièges
- `--web-content-hash` ne supporte **pas encore** les imports différés (`deferred as`), ni en dart2js ni en dart2wasm : les points 1-2 et 4 restent incompatibles en 3.50 (doc deployment/web relue le 2026-12-04).
- 3.50.0 : un `flutter build web` sans `--web-content-hash` lancé après un build hashé supprimait `build/web/index.html` ; corrigé en 3.50.1 (CHANGELOG stable).
- `--analyze-size` ne couvre pas le web (apk/appbundle/ios/desktop uniquement).
- Ne pas coder `main.dart.js` en dur dans un bootstrap custom : utiliser `{{flutter_build_config}}`.
