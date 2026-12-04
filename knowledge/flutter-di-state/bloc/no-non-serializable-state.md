---
id: bloc-no-non-serializable-state
title: Ce qui ne doit PAS entrer dans l'état d'un Bloc
tags: [bloc, state, genui, a2ui, audio, anti-pattern]
status: opinion
updated: 2026-12-04
sources: [https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0]
links: [genui-architecture, genui-migration-to-a2ui-packages, proj-avw-genui-bridge, bloc-emit-foreach, bloc-state-modeling, bloc-providers-selector, di-get-it-scopes, genui-voice-bridge, ma-flutter-event-bus, perf-audio-visualizer-60hz]
---
# Garder hors de l'état les objets vivants et non sérialisables

L'état d'un Bloc est un **instantané immuable et comparable** (une valeur). Un objet vivant n'a pas sa place dans l'état : il a une identité, des listeners, des ressources natives ou un état interne mutable.

**À exclure de l'état :**
- **Objets A2UI** (`a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0, types relus dans le code le 2026-12-04) : `MessageProcessor`, `SurfaceGroupModel` (`processor.model`), `SurfaceModel`, `DataModel`, les `Subscription` de leurs écouteurs, `CatalogImplementation` / `ComponentImplementation`. Mutables, à `dispose()`, non sérialisables ([[genui-architecture]]).
- Même règle avec l'ancien `genui` 0.10 (`SurfaceController`, `Conversation`, catalogues) ; ai_voice_widget l'appliquait déjà (proj-avw-genui-bridge). Correspondances : [[genui-migration-to-a2ui-packages]].
- `RTCPeerConnection`, `MediaStream`, sockets Live, `StreamController`, `AudioRecorder`, handles `flutter_soloud`.
- Buffers audio PCM, frames FFT brutes, `BuildContext`, `Widget`, `AnimationController`.

**Où les mettre :**
- Ils vivent dans un **service** injecté, à durée de vie de session (scope get_it, → [[di-get-it-scopes]]).
- L'état ne porte que des **références sérialisables** :
  - `surfaceIds: List<String>`, `status`, `isAiSpeaking`, `level`
  - la dernière erreur, la transcription sous forme de texte.
- L'UI rend la surface avec `A2uiSurface(surface: service.surface(id))`, où le service lit `processor.model.getSurface(id)`. Le Bloc dit **quoi** afficher, le service détient **comment**.

```dart
@freezed
abstract class AssistantState with _$AssistantState {
  const factory AssistantState({
    @Default(AssistantStatus.idle) AssistantStatus status,
    @Default(<String>[]) List<String> surfaceIds,  // ✅ ids
    // ❌ MessageProcessor processor,  SurfaceModel surface,
  }) = _AssistantState;
}
```

**Test rapide :** si l'état ne peut pas être `toJson()` puis rejoué dans un `blocTest` avec `seed`, il contient un objet vivant.

## ⚠️ Pièges
- `==` sur un objet vivant compare des identités : l'UI ne se reconstruit pas, ou se reconstruit à tort.
- Fermer ces objets relève du service ou du scope, jamais de `Bloc.close()` s'ils sont partagés.
