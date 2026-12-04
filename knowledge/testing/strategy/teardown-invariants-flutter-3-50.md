---
id: test-flutter-teardown-invariants
title: flutter_test 3.50 — minuteries et rappels de trame vérifiés après les addTearDown
tags: [flutter, widget-test, flutter_test, teardown, timers, fonts, flutter-3-50]
status: verified
updated: 2026-12-04
sources: [https://github.com/flutter/flutter/blob/3.50.1/packages/flutter_test/lib/src/binding.dart, https://github.com/flutter/flutter/blob/3.50.1/packages/flutter_test/lib/src/widget_tester.dart, https://docs.flutter.dev/release/release-notes/release-notes-3.50.0]
links: [test-fake-async-streams, test-flutter-real-fonts-overflow, genui-test-a2a-roundtrip, test-bdd-app-running-fixture]
---
# Depuis Flutter 3.50, un `testWidgets` échoue si une minuterie ou un rappel de trame reste en attente **après** ses `addTearDown`

Vérifié le 2026-12-04 dans le code de `flutter_test` 3.50.1 : les contrôles d'invariants de fin de test (minuteries `FakeAsync` en attente, animation ou rappel de trame transitoire encore actif, variables de débogage modifiées) sont faits dans `TestWidgetsFlutterBinding.postTest`, par `_verifyInvariants`. `testWidgets` enregistre `postTest` comme **premier** `addTearDown` ; les teardowns tournent en ordre inverse, donc tous les `addTearDown` du test passent **avant** ces contrôles. Seul le reste de microtâches est encore vérifié juste après le démontage de l'arbre (`_verifyPostPumpInvariants`). Jusqu'en 3.47.9, ces contrôles passaient avant les `addTearDown` (constaté : des tests verts en 3.47.9 échouent en 3.50.1 sans changement de code).

Le bon côté : un `addTearDown` peut remettre l'état à zéro avant le contrôle. Le revers : un teardown qui **lance** du travail à délai (fermeture ordonnée, `Future.timeout`, `Timer`) laisse ce travail en attente au moment du contrôle, et le test échoue (« A Timer is still pending even after the widget tree was disposed »). Le message liste la pile de création de chaque minuterie.

## Conséquences et parades (observées sur une montée 3.47.9 → 3.50.1)
- **Teardown qui ferme des ressources à délai** : drainer à la fin du teardown, en alternant temps réel et trames jusqu'à épuisement des chaînes, puis faire expirer explicitement les délais bornés (`await tester.pump(timeout)`) pour un faux qui ne rend jamais la main.
  ```dart
  Future<void> drain(WidgetTester tester) async {
    for (var i = 0; i < 14; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump();
    }
  }
  ```
- **Polices chargées dans un test** (`FontLoader.load`, [[test-flutter-real-fonts-overflow]]) : chaque police émet une notification `fontsChange` livrée par la zone racine, hors de la zone `FakeAsync`. Appelé directement, le chargement rend la main avant la livraison, qui tombe sur l'arbre de fin de test et y laisse un rappel de trame : échec après le corps du test. Parade : charger dans `tester.runAsync`, écouter `PaintingBinding.instance.systemFonts` et attendre autant de notifications que de polices chargées (avec un délai de garde), puis laisser la trame suivante du test traiter les rappels.

⚠️ Pièges
- Ne pas « réparer » en supprimant le délai de production ni en masquant la minuterie : le drain doit laisser la chaîne réelle aller à son terme ; une fuite réelle reste visible.
- Prévoir ce poste dans toute montée de SDK : sur un dépôt réel, 66 tests (49 de page avec fermeture à délai, 17 qui chargeaient des polices) ont cassé à la montée, tous réparés par l'une des deux parades.
- Les sources ne précisent pas la PR exacte du changement ; le comportement est celui du code 3.50.1 lu le 2026-12-04.
