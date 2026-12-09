---
id: pdr-0093-flutter-3-50-1-pinned
title: "PDR-0093 — Flutter figé à 3.50.1 (Dart 3.14.0) et paquets Dart montés en mineure"
area: decisions
status: superseded
updated: 2026-12-09
sources: [specs/021-flutter-3-50-dependency-bump/spec.md, specs/021-flutter-3-50-dependency-bump/research.md, specs/021-flutter-3-50-dependency-bump/status.md, pubspec.yaml, pubspec.lock, knowledge:di-setup-versions, knowledge:ds-widgetbook-versions, knowledge:test-bdd-widget-test, knowledge:test-bloc-test, knowledge:bloc-packages-versions, knowledge:proto-rtc-flutter-packages]
links: [pdr-0090-flutter-3-47-9-pinned, pdr-0092-post-talk-update-scope-and-order, pdr-0094-go-1-27-4-and-tool-versions-pinned, pdr-0095-material-ui-migration-flutter-3-50, pdr-0010-pinned-experimental-versions, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0031-github-actions-ci-linux, p-ar-stack, p-ar-quality, p-ar-design-system, p-ar-frontend, p-fn-nfr, p-rm-open-questions, adr-0008-ds-widgetbook-4-beta, di-setup-versions, ds-widgetbook-versions, test-bdd-widget-test, test-bloc-test, bloc-packages-versions, proto-rtc-flutter-packages, proj-avw-risks]
tags: [pdr, decision, versions, flutter, reproducibility, 021]
decision_status: remplacée par pdr-0103-flutter-3-50-2-pinned
decided_on: 2026-12-04
decided_by: "Benoît FONTAINE (porteur), conversation avec l'assistant du 2026-12-04 (pdr-0092, décisions 2 et 6) ; parties contraintes (versions plafonnées : build_runner 2.16.1, bdd_widget_test 3.0.5, test 1.32.0) : Assistant (décision contrainte), sur délégation du porteur du 2026-10-29"
constraint_basis: [pdr-0092-post-talk-update-scope-and-order, pdr-0010-pinned-experimental-versions, di-setup-versions, ds-widgetbook-versions, test-bdd-widget-test]
scope: technique
supersedes: [pdr-0090-flutter-3-47-9-pinned]
superseded_by: pdr-0103-flutter-3-50-2-pinned
---
# PDR-0093 — Flutter figé à 3.50.1

> **En bref.** Le porteur a choisi de monter Flutter à **3.50.1** (Dart **3.14.0**) avec les montées mineures des paquets ([pdr-0092](pdr-0092-post-talk-update-scope-and-order.md), décision 2). La fonctionnalité 021 l'a livré le 2026-12-04 (`gate --full` vert, 137 scénarios verts, captures act1 à act3 conformes). Remplace [pdr-0090](pdr-0090-flutter-3-47-9-pinned.md). Trois paquets restent plafonnés par la résolution (partie contrainte). La migration `material_ui` qui accompagne la montée est consignée à part ([pdr-0095](pdr-0095-material-ui-migration-flutter-3-50.md)).

Part de l'assistant : exécution par la boucle (fonctionnalité 021), relevé des versions et de la matrice de résolution, mise en forme. Le choix de la version est du porteur ; les plafonds sont des décisions contraintes.

## Contexte
- [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md), décision 2 : « Flutter 3.50.1 (Dart 3.14.0), dans une fonctionnalité dédiée placée avant la migration A2UI (021), avec les montées mineures des paquets et de Go. » Décision 6 : « Chaque fonctionnalité crée la PDR qui remplace celle dont elle change la version (021 → pdr-0090 et pdr-0047 […]) ».
- [pdr-0010](pdr-0010-pinned-experimental-versions.md) et NFR-10 ([p-fn-nfr](../functional/nfr.md)) : épinglage exact, `pubspec.lock` committé.
- Matrice de résolution sous le SDK 3.50.1 et changelogs lus le 2026-12-04 : `specs/021-flutter-3-50-dependency-bump/research.md` § 2 et 4.

## Hypothèses
- ✅ L'ensemble des versions ci-dessous se résout et passe la porte : `gate --full` vert (67 contrôles), 137 scénarios d'acceptation verts, tests du catalogue Widgetbook 100 / 100 (`specs/021-…/status.md`).
- ✅ `genui` 0.10.4 se construit et rend sous Flutter 3.50.1 (captures act1 à act3 identiques aux références de 019, à l'écart attendu près).
- ⚠️ Hypothèse non confirmée : la démo au micro se comporte comme sous 3.47.9 (Flutter 3.50.1, `flutter_webrtc` 1.7.0 et son binaire libwebrtc m150). Aucun test n'exécute le vrai WebRTC ; la répétition complète et l'essai au micro sont renvoyés à la fonctionnalité 023 (essai autorisé par pdr-0092, décision 4).

## Options
Posées au porteur le 2026-12-04 (pdr-0092, question « Flutter ») :
1. **Monter à 3.50.1** (retenue)
2. Rester en 3.47.9

## Décision
- **Flutter 3.50.1 / Dart 3.14.0**, versions figées dans le `pubspec.yaml` racine, les 19 `pubspec.yaml` du workspace et `pubspec.lock` ; la CI lit la version dans `pubspec.yaml` ([pdr-0031](pdr-0031-github-actions-ci-linux.md)) ; contrôle `tools/flutter-upgrade.sh --check`.
- **Versions exactes retenues** :

| Paquet | De | Vers |
|---|---|---|
| `bloc` / `flutter_bloc` / `bloc_concurrency` | 9.2.1 / 9.1.1 / 0.3.0 | **9.2.2 / 9.1.2 / 0.3.1** |
| `flutter_webrtc` | 1.6.3 | **1.7.0** (`webrtc_interface` 1.6.0, `dart_webrtc` 1.9.0) |
| `test` | 1.31.1 | **1.32.0** (plafonnée, voir ci-dessous) |
| `bdd_widget_test` | 3.0.4 | **3.0.5** (plafonnée) |
| `build_runner` | 2.16.1 | **2.16.1** (plafonnée) |
| `widgetbook` | 4.0.0-beta.14 | **4.0.0-beta.15** (correctif ; [adr-0008-ds-widgetbook-4-beta]) |
| `material_ui` | — | **1.12.0** ([pdr-0095](pdr-0095-material-ui-migration-flutter-3-50.md)) |
| `genui` | 0.10.4 | **0.10.4**, inchangée jusqu'à 022 ([pdr-0018](pdr-0018-a2ui-v09-genui-0-10-4.md)) |

- **Partie contrainte (plafonds)**, `constraint_basis` ci-dessus, faits du 2026-12-04 (`research.md` § 4) :
  - `build_runner` 2.17.x et `bdd_widget_test` 3.1.0 exigent `build` 5 ; `injectable_generator` 3.1.3 ([di-setup-versions]) et toutes les versions de `widgetbook` 4 ([ds-widgetbook-versions]) exigent `build ^4` : la résolution échoue. Restent donc `build_runner` 2.16.1 et `bdd_widget_test` 3.0.5 ([test-bdd-widget-test]).
  - `test` 1.31.1 impose `test_api` 0.7.12 ; le SDK 3.50.1 épingle 0.7.14 ; `test` 1.33.0 exige 0.7.15 : seule **1.32.0** se résout.
- **`bloc_test`** : 10.0.1 se résout de nouveau sous 3.50.1 ([test-bloc-test]) mais **n'est pas adopté** par 021 ; le banc `statesAfter` (`testing/bloc_harness`) reste en place. Changer d'outillage de test relève d'une décision du porteur (spec de 021). **Non adopté par décision du porteur du 2026-12-05**, à reprendre si de nouveaux Blocs sont écrits (Historique).
- Les 20 dépendances transitives montées par `flutter pub upgrade` (T17) sont listées dans `specs/021-…/status.md`.
- La politique de pdr-0090 est conservée : toute montée de Flutter passe par une fonctionnalité dédiée et une nouvelle PDR.

## Raisons
- Choix du porteur (pdr-0092) : la prochaine version d'`a2ui_flutter` passe à `material_ui` ; monter Flutter avant 022 évite de migrer deux fois.
- La machine du porteur n'a que Flutter 3.50.1 : sans la montée, `flutter pub get` échoue et la porte ne tourne pas.
- Plafonds : une seule version de chaque paquet se résout avec les dépendances retenues ; la montée de `build` 5 dépend de paquets tiers.

## Options écartées
- **Rester en 3.47.9** : écartée par le porteur (pdr-0092).
- **`build_runner` 2.17.x, `bdd_widget_test` 3.1.0, `test` 1.33.0** : non résolubles (ci-dessus).
- **Adopter `bloc_test` 10.0.1 dans 021** : hors périmètre (changement d'outillage de test = décision du porteur).

## Conséquences
- [p-ar-stack](../architecture/stack.md), [p-ar-quality](../architecture/quality.md), [p-ar-frontend](../architecture/frontend.md), [p-ar-design-system](../architecture/design-system.md) : versions mises à jour.
- NFR-10 ([p-fn-nfr](../functional/nfr.md)) inchangée ; preuve : CI ([pdr-0031](pdr-0031-github-actions-ci-linux.md)) et `gate --full`.
- [p-rm-open-questions](../roadmap/open-questions.md) : Q-25 renvoie à cette PDR ; Q-95 (widget d'erreur de `genui` sous `material_ui`) : close le 2026-12-05, sans objet depuis 022.
- Points à vérifier en 023 : essai au micro (négociation SDP, annulation d'écho, `stop`/`close`/redémarrage avec micro libéré, [proj-avw-risks]) ; empreinte SHA-256 du binaire libwebrtc téléchargé par le plugin (désormais depuis `webrtc-sdk/webrtc-build`, sans `EXPECTED_HASH`).
- Les relevés datés qui citent 3.47.x (spikes, notes `knowledge/`, PDR antérieures) restent tels quels.

## Réexaminer si
- `injectable_generator` et `widgetbook` passent à `build` 5 (lever les plafonds de `build_runner` et `bdd_widget_test`) ;
- le SDK épingle `test_api` 0.7.15 ou plus (`test` 1.33.0) ;
- l'essai au micro de 023 révèle une régression propre à Flutter 3.50.1 ou à `flutter_webrtc` 1.7.0 ;
- `a2ui_flutter` (022) exige une autre version de Flutter.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-04 | Choix du porteur (conversation avec l'assistant, 2026-12-04, consigné dans pdr-0092) : à la question « Flutter », option retenue « Monter à 3.50.1 » ; pdr-0092 décision 2 : « Flutter 3.50.1 (Dart 3.14.0), dans une fonctionnalité dédiée placée avant la migration A2UI (021), avec les montées mineures des paquets et de Go. » ; décision 6 : « Chaque fonctionnalité crée la PDR qui remplace celle dont elle change la version (021 → pdr-0090 et pdr-0047 […]) » | Benoît FONTAINE (porteur), conversation |
| 2026-12-04 | Acceptée et consignée à la clôture de 021 ; remplace pdr-0090 ; plafonds `build_runner`, `bdd_widget_test`, `test` tranchés en décision contrainte (contestable par le porteur) | Assistant (mise en forme ; parties contraintes) |
| 2026-12-05 | Reconfirmée pour `bloc_test` : **non adopté**, le banc `statesAfter` (`testing/bloc_harness`) est gardé ; à reprendre si de nouveaux Blocs sont écrits. Parole du porteur, conversation avec l'assistant de sa session principale, en réponse à onze points recommandés (« `bloc_test` 10.0.1 : pas d'adoption maintenant ; le banc de test actuel (`testing/bloc_harness`, `statesAfter`) est gardé. À reprendre si de nouveaux Blocs sont écrits. ») : « ok pour toutes tes recommandations, enregistre et relance la boucle ». [Q-95](../roadmap/open-questions.md) close le même jour (sans objet depuis 022, [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)) | Benoît FONTAINE (porteur), conversation |
| 2026-12-09 | Remplacée par [pdr-0103](pdr-0103-flutter-3-50-2-pinned.md) pour la version de Flutter (3.50.2 / Dart 3.14.2, SDK mis à jour sur la machine du porteur) ; paquets, plafonds et `bloc_test` non adopté repris tels quels | Assistant (décision contrainte) |

Pas d'archive brute (relevés : `specs/021-flutter-3-50-dependency-bump/research.md`).
