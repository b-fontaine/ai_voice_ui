---
id: bloc-packages-versions
title: Écosystème bloc — packages et versions
tags: [bloc, flutter_bloc, versions, freezed, bloc_test, bloc_concurrency, bloc_lint]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/bloc/changelog, https://pub.dev/packages/flutter_bloc/changelog, https://pub.dev/packages/bloc_concurrency/changelog, https://pub.dev/packages/bloc, https://pub.dev/packages/flutter_bloc, https://pub.dev/packages/bloc_concurrency, https://pub.dev/packages/bloc_test, https://pub.dev/packages/bloc_lint, https://pub.dev/packages/freezed, https://pub.dev/packages/freezed/changelog]
links: [bloc-no-cubit, bloc-sealed-freezed, bloc-event-transformers, ma-package-versions, test-bloc-test, di-setup-versions]
---
# Packages bloc : versions observées sur pub.dev (2026-10-26, bloc revérifié le 2026-12-04)

| Package | Version | Rôle |
|---|---|---|
| `bloc` | **9.2.2** (2026-11-24) | noyau : `Bloc`, `Emitter`, `BlocObserver`, `EventTransformer` |
| `flutter_bloc` | **9.1.2** (2026-11-25 ; dépend de `bloc ^9.0.0`, `provider ^6`) | widgets : `BlocProvider`, `BlocBuilder`, `BlocSelector`… |
| `bloc_concurrency` | **0.3.1** (2026-11-25) | transformers `sequential`, `droppable`, `restartable`, `concurrent` |
| `bloc_test` | **10.0.1** (2026-11-25, dev) | `blocTest`, `MockBloc`, `whenListen` |
| `bloc_lint` | **0.4.4** (2026-11-23, dev, Dart ≥ 3.7 ; correctifs seulement) | règles de lint, dont `prefer_bloc` |
| `freezed` | **4.0.3** (dev, Dart SDK ≥ 3.13) + `freezed_annotation` **3.1.0** | unions scellées, `copyWith`, `==` |

```yaml
dependencies:
  bloc: ^9.2.2
  flutter_bloc: ^9.1.2
  bloc_concurrency: ^0.3.1
  freezed_annotation: 3.1.0   # freezed 4.0.3 épingle exactement cette version
dev_dependencies:
  bloc_test: ^10.0.1
  bloc_lint: ^0.4.4
  freezed: ^4.0.3
  build_runner: any
```

- ai_voice_widget utilise déjà `flutter_bloc ^9.1.1` (proj-avw-overview).
- Changelogs 9.2.2 / 9.1.2 : dépendances, options d'analyse, `bloc_lint` 0.4, `BlocListener` utilisable sans `child` ; aucune API retirée. Montée sans changement de code constatée le 2026-12-04 (Flutter 3.50.1).
- **`bloc_concurrency` 0.3.1 modifie `droppable`** : propagation d'erreur corrigée, flux fermé quand la source se termine pendant un event, annulations faites en parallèle. Relancer les tests des handlers en `droppable()` à la montée (aucun n'a cassé sur un dépôt réel, 2026-12-04).

## ⚠️ Pièges
- freezed est passé en **4.x** (le README renvoie aussi à un guide de migration 3.0). Vérifier le changelog avant de copier d'anciens exemples (`when`/`map` hérités).
- freezed 4.0.3 dépend de `freezed_annotation: 3.1.0` (version exacte) et exige Dart SDK ≥ 3.13. freezed 4.0.0 (2026-08-22) interdit `final` dans les paramètres de constructeur.
