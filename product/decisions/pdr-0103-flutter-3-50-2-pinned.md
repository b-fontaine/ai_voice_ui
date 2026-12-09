---
id: pdr-0103-flutter-3-50-2-pinned
title: "PDR-0103 — Flutter figé à 3.50.2 (Dart 3.14.2)"
area: decisions
status: validated
updated: 2026-12-09
sources: [pubspec.yaml, pubspec.lock, tools/flutter-upgrade.sh, tools/demo/run.sh]
links: [pdr-0093-flutter-3-50-1-pinned, pdr-0010-pinned-experimental-versions, pdr-0028-linux-demo-machine, pdr-0031-github-actions-ci-linux, pdr-0097-voice-model-gpt-live-1-1-default, p-ar-stack, p-ar-stage-runtime, p-fn-nfr, p-rm-open-questions]
tags: [pdr, decision, versions, flutter, reproducibility]
decision_status: acceptée
decided_on: 2026-12-09
decided_by: "Assistant (décision contrainte), sur délégation du porteur du 2026-10-29 ; essai au micro validé par Benoît FONTAINE (porteur), conversation du 2026-12-09"
constraint_basis: [pdr-0010-pinned-experimental-versions, pdr-0028-linux-demo-machine, pdr-0093-flutter-3-50-1-pinned]
scope: technique
supersedes: [pdr-0093-flutter-3-50-1-pinned]
superseded_by: null
---
# PDR-0103 — Flutter figé à 3.50.2

> **En bref.** Le porteur a mis à jour le Flutter de sa machine en 3.50.2 (Dart 3.14.2). Le dépôt exigeait 3.50.1 exactement : l'app ne se construisait plus. La version figée passe à **3.50.2 / 3.14.2**. Remplace [pdr-0093](pdr-0093-flutter-3-50-1-pinned.md) pour la version de Flutter ; ses autres points (paquets montés en 021, plafonds, `bloc_test` non adopté) sont repris tels quels. Le porteur a fait un essai au micro sous cette version et l'a jugé concluant.

Part de l'assistant : constat, exécution par `tools/flutter-upgrade.sh`, vérifications, mise en forme. Décision contrainte, que le porteur peut contester.

## Contexte
- Le 2026-12-09, le porteur demande une session d'essai de l'app : « lance une session d'essai pour que je teste si l'application fonctionne toujours après tes modifications ».
- `flutter --version` sur sa machine : 3.50.2, Dart 3.14.2. `flutter pub get` échoue : « Because genesis_canvas_workspace requires SDK version 3.14.0, version solving failed. »
- [pdr-0010](pdr-0010-pinned-experimental-versions.md) fige la version de Flutter par une contrainte exacte ; [pdr-0028](pdr-0028-linux-demo-machine.md) fait de la machine du porteur la machine de démo. Même situation que pdr-0090 le 2026-11-09 (3.47.8 → 3.47.9).

## Hypothèses
- ✅ Le SDK 3.50.2 épingle toujours `test_api` 0.7.14 : `test` reste à 1.32.0, les plafonds de pdr-0093 ne changent pas (`pubspec.lock` après la montée).
- ✅ L'app se construit et démarre : `tools/demo/run.sh --check` rend la capture de l'écran neutre (2026-12-09).
- ✅ `tools/loop/gate.sh --full` vert, 70 contrôles, sur le verrou retenu (2026-12-09).
- ✅ Essai réel au micro par le porteur le 2026-12-09, fait **avant** le retour au verrou d'origine, donc avec les dépendances transitives montées (`preact_signals` 7.0.0, `analyzer` 14.7.0) ; l'état committé a les dépendances de `main`, couvertes par la porte (session `gpt-live-1.1` ouverte puis fermée proprement, aucune erreur ni avertissement dans l'app ni dans l'orchestrateur). Cet essai lève aussi l'hypothèse non confirmée de pdr-0093 sur le comportement au micro sous Flutter 3.50 et `flutter_webrtc` 1.7.0.
- ⚠️ Non couvert par cet essai : les réglages de chevauchement avec une enceinte, toujours à faire en répétition → [p-rm-open-questions](../roadmap/open-questions.md) (Q-99).

## Options
1. **Aligner le dépôt sur 3.50.2** (retenue)
2. Revenir à 3.50.1 sur la machine du porteur

## Décision
- Flutter **3.50.2** (Dart **3.14.2**) est la version figée du produit, dans le `pubspec.yaml` racine, celui de chaque paquet du workspace et `pubspec.lock`. La CI lit cette version dans `pubspec.yaml`.
- **Aucune dépendance ne change**, directe ou transitive : dans `pubspec.lock`, seules les deux lignes du SDK bougent. La montée se fait par `flutter pub get` sur le verrou existant, pas par `flutter pub upgrade` (voir Conséquences).
- La politique est conservée : toute montée de Flutter passe par une PR dédiée, une PDR et un essai.

## Raisons
- Une seule réponse possible : le dépôt doit se construire avec le SDK installé sur la machine de démo (pdr-0010, pdr-0028).
- 3.50.2 est un correctif de la même branche stable.

## Options écartées
- Revenir à 3.50.1 en local : le porteur a choisi de mettre son SDK à jour ; le dépôt le suit, comme en pdr-0090.

## Conséquences
- [p-ar-stack](../architecture/stack.md) et [p-ar-stage-runtime](../architecture/stage-runtime.md) : Flutter 3.50.2 / Dart 3.14.2.
- NFR-10 ([p-fn-nfr](../functional/nfr.md)) inchangée ; la preuve du build propre reste la CI ([pdr-0031](pdr-0031-github-actions-ci-linux.md)).
- Le worktree de la boucle (`../ai_voice_ui-loop`) reste en 3.50.1 tant qu'il n'a pas repris `main` : `pub get` y échoue avec le SDK 3.50.2.
- Les notes `knowledge/` et les relevés datés qui citent 3.50.1 restent tels quels : ils décrivent ce qui a été vérifié à leur date.
- **`tools/flutter-upgrade.sh` ne suffit pas tel quel** : son `flutter pub upgrade` monte `analyzer` de 14.1.0 à 14.7.0, et `build_runner` 2.16.1 (plafonné, pdr-0093) ne compile plus (« The setter 'contextFeatures' isn't defined for the type 'AnalysisOptionsImpl' ») : `gate.sh --full` rouge sur la génération de code. Il monte aussi `preact_signals` de 1.9.4 à 7.0.0. Le verrou d'origine a donc été gardé. À corriger dans le script ou à lever avec le plafond de `build_runner`.

## Réexaminer si
- une régression propre à 3.50.2 apparaît ;
- un paquet figé exige une autre version de Flutter.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-09 | Constat (SDK local en 3.50.2, build impossible), alignement par `tools/flutter-upgrade.sh`, contrôle sans micro vert | Assistant |
| 2026-12-09 | Essai au micro jugé concluant. Parole du porteur : « Oui, tout fonctionne » | Benoît FONTAINE (porteur), conversation |
| 2026-12-09 | Porte complète rouge avec le verrou produit par `flutter pub upgrade` (`build_runner` 2.16.1 contre `analyzer` 14.7.0) ; verrou d'origine rétabli, `flutter pub get` seul ; porte complète verte, 70 contrôles | Assistant |
| 2026-12-09 | Acceptée en décision contrainte ; remplace pdr-0093 pour la version de Flutter | Assistant (décision contrainte, signalée au porteur) |

Pas d'archive brute.
