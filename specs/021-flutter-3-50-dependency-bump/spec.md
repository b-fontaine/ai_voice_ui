# 021 — Socle : Flutter 3.50.1, paquets mineurs, Go 1.27.4

> **En bref.** Le dépôt se construit et passe toute sa porte de qualité avec Flutter 3.50.1 (Dart 3.14.0), les dernières versions mineures des paquets déjà utilisés et Go 1.27.4. Le comportement de l'app et du backend ne change pas. `genui` reste en 0.10.4 : son remplacement est la fonctionnalité 022.

- **Jalon** : après le talk ([pdr-0092](../../product/decisions/pdr-0092-post-talk-update-scope-and-order.md), décision 2)
- **Exigences visées** : NFR-10 (versions figées, build propre sur machine vierge) ; aucune exigence fonctionnelle
- **Décisions applicables** : pdr-0092, pdr-0010 (épinglage exact, conservé), pdr-0090 et pdr-0047 (à remplacer), pdr-0031 (CI), adr-0008 (Widgetbook bêta épinglé)
- **Hors périmètre** : `genui`, `a2ui_core`, `a2ui_flutter` (022) ; `openai-go` v4 et le modèle voix (023) ; tout changement de comportement, **sauf une exception nommée** : a2a-go 2.9.0 #532 (voir ci-dessous) ; `spikes/` (datés, hors CI)

## Première de la série
Cette fonctionnalité passe **avant 020** (ordre corrigé le 2026-12-04). La machine n'a que Flutter 3.50.1 (Dart 3.14.0) alors que le dépôt exige 3.47.9 (Dart 3.13.7) : `flutter pub get` échoue, donc `gate.sh` est rouge sur `main` tel quel, côté Flutter. Conséquences :
- la **première tâche** est la montée de Flutter seule ; tant qu'elle n'est pas faite, aucune porte Flutter ne peut être verte, et ce rouge de départ n'est pas une régression ;
- la référence « avant » est la CI de `main` (elle lit 3.47.9 dans `pubspec.yaml`) et les captures déjà produites, pas une exécution locale ;
- les notes `knowledge/` ne sont pas encore rafraîchies : lire les changelogs à la source (étape 1 de la méthode) et consigner les faits appris, que 020 complétera.

## Versions visées
Relevé du 2026-12-04 : [`../020-post-talk-knowledge-refresh/research.md`](../020-post-talk-knowledge-refresh/research.md) § 5 et 6. À revérifier le jour de la montée ; prendre la dernière version **stable** si elle a bougé.

> **Amendé par la revue du plan (2026-12-04, essais de résolution sous le SDK 3.50.1)** : `test` → 1.32.0 (1.33.0 exige `test_api` 0.7.15) ; `bdd_widget_test` → 3.0.5 et `build_runner` reste 2.16.1 (3.1.0 et 2.17.x exigent `build` 5, bloqué par `injectable_generator` 3.1.3 et `widgetbook`) ; migration `material_ui` ajoutée (116 dépréciations Material en 3.50) ; règle d'annulation précisée. Détail : [`plan.md`](plan.md), [`tasks.md`](tasks.md).
>
> **Exception de comportement acceptée (2026-12-04, décision contrainte de la boucle, revue du code R1)** : avec a2a-go 2.9.0 (#532), le client A2A ignore un événement de flux de **type inconnu** ; la tâche se termine alors selon les événements connus (succès si un `completed` suit), là où v2.7.0 la faisait échouer. `constraint_basis` : pdr-0092 vise 2.9.0 ; aucune option du client ne rétablit le mode strict (paquet interne) et la seule parade, réanalyser le SSE dans un `RoundTripper`, est disproportionnée ; nos agents n'émettent jamais de type inconnu (aucun effet sur la démo). Figé par `TestSendUnknownStreamEventIsSkipped`. Réexaminer si un agent tiers entre dans la démo. Contestable par le porteur (rester en 2.8.0).

| Élément | De | Vers | Remarque |
|---|---|---|---|
| Flutter / Dart | 3.47.9 / 3.13.7 | 3.50.1 / 3.14.0 | par `tools/flutter-upgrade.sh` (tous les `pubspec.yaml` du workspace, le lock, la CI lit `pubspec.yaml`) |
| `bloc`, `flutter_bloc`, `bloc_concurrency` | 9.2.1, 9.1.1, 0.3.0 | 9.2.2, 9.1.2, 0.3.1 | correctifs |
| `flutter_webrtc` | 1.6.3 | 1.7.0 | lire le changelog avant ; le code voix est sensible ([proj-avw-risks]) |
| `bdd_widget_test` | 3.0.4 | 3.1.0 | régénérer les tests d'acceptation |
| `build_runner` | 2.16.1 (plafonné) | 2.17.1 si la résolution le permet | le plafond venait du `test_api` de Flutter 3.47 (pdr-0090) |
| `test` | 1.31.1 | version imposée par le SDK 3.50 | |
| `widgetbook` | 4.0.0-beta.14 | 4.0.0-beta.15 si elle se résout et que les stories passent | pas de 4.0 stable ; sinon rester en beta.14 et le noter |
| Go | 1.27.3 | 1.27.4 | `go.mod` de `backend/orchestrator` et `backend/agents`, images Docker, CI |
| `a2a-go/v2` | 2.7.0 | 2.9.0 | lire « Behavior Changes » de 2.9.0 (historique tronqué, `contextId` par défaut, erreurs typées) contre les tests d'acceptation Go |
| `golang.org/x/*` indirects | — | dernières | par `go get -u=patch` puis `go mod tidy` |

`bloc_test` : réévaluer s'il devient utilisable sous Flutter 3.50 ([test-bloc-test]). S'il l'est, **ne pas** l'adopter ici : le noter pour le porteur (changement d'outillage de test = décision).

## Méthode
1. Lire avant de toucher : changements cassants de Flutter 3.50 et Dart 3.14 (docs.flutter.dev), notes de version de Go 1.27.4, changelogs de `flutter_webrtc` 1.7.0, `bdd_widget_test` 3.1.0, `widgetbook` beta.15. Les faits appris vont dans `knowledge/` (`kb-curate`).
2. Une montée par tâche, dans cet ordre : Flutter seul → paquets Dart un par un → Go → modules Go. Chaque tâche : la suite existante est le test ; elle doit redevenir verte (`gate.sh --unit <pile>`) avant la suivante. Une montée qui casse et ne se répare pas en trois tentatives est **annulée seule** et consignée, sans bloquer les autres.
3. Les avertissements de dépréciation nouveaux de l'analyseur sont corrigés dans la même fonctionnalité (pas de `// ignore`).

## Scénarios (Gherkin)
Aucun scénario nouveau : le comportement ne change pas. La suite d'acceptation existante (`apps/genesis_canvas/test/acceptance/`, tests Go `acceptance`) est le filet : 137 scénarios Flutter verts au départ, 137 verts à l'arrivée.

## Critères d'acceptation
- [ ] `flutter --version` 3.50.1 exigé par le `pubspec.yaml` racine et chaque membre ; `tools/flutter-upgrade.sh --check` vert ; `pubspec.lock` et `go.sum` committés
- [ ] Suite d'acceptation Flutter et Go verte, sans scénario retiré ni affaibli
- [ ] `tools/loop/gate.sh --full` vert sur arbre propre ; CI verte
- [ ] `tools/loop/app-smoke.sh act1-replay` : capture conforme à celle d'avant la montée (comparaison visuelle)
- [ ] `docker compose build` puis démarrage des conteneurs en Go 1.27.4
- [ ] Nouvelle PDR qui remplace pdr-0090 (Flutter) et PDR qui remplace ou reconfirme pdr-0047 (Go, outils), `decided_by` : porteur, parole du 2026-12-04 citée dans pdr-0092
- [ ] `product/architecture/stack.md` à jour ; notes `knowledge/` de versions à jour
- [ ] Revue d'architecte : CONFORME

## Questions ouvertes
- ⚠️ La démo au micro sous Flutter 3.50.1 et `flutter_webrtc` 1.7.0 n'est vérifiable que par un essai réel : il est fait une fois, en 023 (essai autorisé par pdr-0092, décision 4). D'ici là, le noter dans `status.md`.
