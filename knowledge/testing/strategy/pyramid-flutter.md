---
id: test-pyramid-flutter
title: Pyramide de tests Flutter — unit, widget, integration
tags: [strategy, unit, widgets, integration]
status: verified
updated: 2026-12-04
sources: [https://docs.flutter.dev/testing/overview]
links: [test-tdd-red-green-refactor, test-integration-test, test-patrol, test-golden-alchemist, bloc-no-cubit]
---
# Beaucoup de tests unitaires et de widgets, peu d'intégration

La doc Flutter (relue le 2026-12-04 ; page mise à jour le 2026-11-23, site aligné sur Flutter 3.50) recommande « beaucoup de tests unitaires et de widgets, suivis par la couverture de code, et assez de tests d'intégration pour couvrir les cas d'usage importants ». Tableau de compromis inchangé depuis le relevé du 2026-10-26.

| | Unit | Widget | Integration |
|---|---|---|---|
| Confiance | faible | plus haute | maximale |
| Coût de maintenance | faible | plus haut | maximal |
| Dépendances | peu | plus | le plus |
| Vitesse | rapide | rapide | lente |

## Répartition proposée (opinion)
- **Unit (`test/`) :**
  - orchestrateur, parseurs d'événements realtime (OpenAI et Gemini)
  - mapping vers A2UI, Bloc (Cubit exclu, [[bloc-no-cubit]])
- **Widget (`test/`) :**
  - écrans
  - rendu des surfaces A2UI à partir d'un message figé
  - scénarios BDD (`bdd_widget_test`)
  - goldens (alchemist)
- **Integration (`integration_test/` ou `patrol_test/`) :**
  - quelques parcours bout en bout sur device
  - permission micro, session vocale réelle contre un backend de test

## ⚠️ Pièges
- Une session voix réelle dans un test d'intégration est lente et instable (réseau, quota). Opinion : réserver ces tests à un job CI nocturne et les taguer (`@Tags(['e2e'])`).
