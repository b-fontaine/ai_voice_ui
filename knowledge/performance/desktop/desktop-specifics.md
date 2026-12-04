---
id: perf-desktop-specifics
title: Desktop (Windows/macOS/Linux) — spécificités perf (Flutter 3.50.1)
tags: [desktop, windows, macos, linux, impeller, audio]
status: verified
updated: 2026-12-04
sources:
  - https://docs.flutter.dev/perf/impeller
  - https://flutter.dev/blog/whats-new-in-flutter-3-47
  - https://flutter.dev/blog/whats-new-in-flutter-3-50
  - https://docs.flutter.dev/release/release-notes/release-notes-3.50.0
  - https://github.com/flutter/flutter/blob/stable/CHANGELOG.md
  - https://docs.flutter.dev/perf/app-size
  - https://pub.dev/packages/record
links: [perf-impeller-status, perf-audio-packages, perf-profile-mode-devtools, rt-provider-abstraction, ux-desktop-adaptive-layout, arch-flutter-3-50-upgrade]
---
# Desktop : Impeller par défaut depuis 3.47, opt-out toujours là en 3.50 (sera supprimé)

Relu le 2026-12-04 sur la doc Impeller (qui reflète Flutter 3.50) : Impeller est le moteur par défaut sur macOS, Windows et Linux **depuis la 3.47** ; « dans une version future, la possibilité de s'en passer sera supprimée ». Le blog 3.47 précise Metal sur macOS, Vulkan sur Windows et Linux, texte en rendu SDF, Wide Gamut actif par défaut sur macOS.

**Opt-out (encore présent en 3.50, à ne pas installer durablement) :**
- débogage : `flutter run --no-enable-impeller` ; en 3.50, l'outil avertit quand un drapeau de choix du backend de rendu accompagne un build release (#191083) ;
- macOS : clé `FLTEnableImpeller` à `<false/>` dans `Info.plist` ;
- Windows (`main.cpp`) : `project.set_impeller_switch(flutter::ImpellerSwitch::Disabled);` ;
- Linux (`my_application.cc`) : `fl_dart_project_set_enable_impeller(project, FALSE);`.

**Linux en 3.50 / 3.50.1 (notes de version, CHANGELOG stable) :**
- compositeur OpenGL de l'embedder remanié (`FlViewRenderer` scindé en backends OpenGL et logiciel, `glBlitFramebuffer` devenu optionnel, synchronisation des trames par fences, MSAA corrigé, tooltips et popups noirs sous Wayland corrigés) ;
- **3.50.1** corrige un contenu décalé sur les pilotes sans `glBlitFramebuffer` (flutter#195885) : sur Linux, viser 3.50.1 plutôt que 3.50.0 ;
- gabarit `flutter create` : plus de header bar GTK (#190120) et imports `material_ui` (#192947) ; un `linux/` existant n'est pas régénéré ;
- multi-fenêtre toujours **expérimental** : `RegularWindow*` renommé `Window*`, `sizedToContent` → `shrinkWrap` (#189363) ; `WindowControllerLinux` gère barres de titre, fenêtres transparentes et déplacement ou redimensionnement natifs (blog 3.50).

**Spécificités à surveiller (opinion, sauf mention contraire) :**
- **Linux/Windows sur Vulkan** : les VM, le RDP et les vieux GPU Intel ont des pilotes Vulkan fragiles. Tester sur le parc réel, souvent sous Windows en entreprise.
- **Profiling** : `flutter run -d windows --profile` et DevTools fonctionnent comme sur mobile.
- **Taille** : `flutter build windows|macos|linux --analyze-size` fonctionne (doc app-size).
- **Audio** : les isolates sont disponibles sur desktop (contrairement au web). `record` 7.2.0 exige sous Linux `parecord`, `pactl` et `ffmpeg` avec un serveur PulseAudio ou PipeWire (`pipewire-pulse`) (README, relu le 2026-12-04). Vérifier les permissions micro macOS (entitlements et `NSMicrophoneUsageDescription`).

## ⚠️ Pièges
- **Intel Mac** (blog 3.50) : Flutter ne teste plus sur Intel ; la CLI avertit une fois au build sur Intel ; une version future exigera un Mac Apple Silicon pour builder iOS, macOS ou Android. Build ARM64 seul : `flutter config --enable-macos-arm64-only`.
- **Minimums OS** relevés en 3.47 (iOS 13 → 15, macOS 10.15 → 12) ; le blog 3.50 n'annonce pas de nouveau relèvement.
