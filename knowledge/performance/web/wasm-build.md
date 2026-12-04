---
id: perf-web-wasm-build
title: Flutter web — build WebAssembly (--wasm), état à Flutter 3.50
tags: [web, wasm, dart2wasm, js-interop, browser-support]
status: verified
updated: 2026-12-04
sources:
  - https://docs.flutter.dev/platform-integration/web/wasm
  - https://flutter.dev/blog/whats-new-in-flutter-3-50
  - https://docs.flutter.dev/release/release-notes/release-notes-3.50.0
links: [perf-web-renderers, perf-web-coop-coep, perf-web-initial-load, proj-avw-overview, arch-flutter-3-50-upgrade]
---
# `flutter build web --wasm` : toujours opt-in, avec fallback JS automatique

Relu le 2026-12-04 (doc Wasm mise à jour le 2026-11-30, qui reflète Flutter 3.50 ; blog 3.50) : le build Wasm **n'est pas le défaut** ; il faut `--wasm`. Le build produit alors deux sorties : dart2wasm + skwasm, et dart2js + CanvasKit. `flutter_bootstrap.js` choisit selon le navigateur.

```bash
flutter run -d chrome --wasm
flutter build web --wasm --source-maps   # source maps pour symboliser en prod
flutter build web --wasm --no-strip-wasm # noms de fonctions gardés, binaire ~+47 %
```

**Navigateurs (doc 3.50) :** Wasm exige WasmGC, les JS String Builtins et l'Exception Handling phase 4.

| Moteur | Minimum | Par défaut dans un build `--wasm` |
|---|---|---|
| Chromium | 137+ | Wasm (`wasmAllowList.blink: true`) ; Chrome < 137 → JS |
| Safari / tout iOS | 26.2+ | JS + CanvasKit ; opt-in `wasmAllowList: {webkit: true}` |
| Firefox | 147+ | JS + CanvasKit ; opt-in `wasmAllowList: {gecko: true}` (garde Firefox < 147 ajoutée en 3.50, #193180) |

Le blog 3.50 invite à activer Safari et Firefox dès maintenant, avant qu'ils ne passent par défaut « dans une future version stable » (sans date). Sans opt-in, **iOS et Safari tournent en JS + CanvasKit** : tester les deux chemins.

**Interop obligatoire :** `package:web` et `dart:js_interop`. Ne sont pas supportés : `dart:html`, `dart:js`, `dart:js_util`, `dart:web_audio`, `package:js`. Un `flutter build web` sans `--wasm` fait un *dry run* Wasm et affiche un warning non bloquant listant les imports incompatibles (désactivable avec `--no-wasm-dry-run`). Depuis **3.50**, `--no-deprecated-js-interop` transforme l'usage des anciennes bibliothèques en erreur de compilation (dart2js et DDC ; `build`, `run`, `drive`, `test --platform chrome`).

**Chargement différé en Wasm :** disponible depuis 3.50, désactivé par défaut : `--enable-wasm-deferred-loading` (voir [[perf-web-initial-load]]).

## ⚠️ Pièges
- Les plugins audio et WebRTC doivent être compatibles Wasm. Tester `flutter_webrtc`, `record` et `flutter_soloud` en `--wasm` avant de s'engager.
- Multi-thread skwasm : viser 3.50.1 au moins (correctif d'un plantage au rendu de texte, voir [[perf-web-renderers]]).
