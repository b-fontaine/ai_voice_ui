# language: fr
# id: p-fn-feature-a2ui-engine-022
# Scénarios complémentaires de 022 (moteur de rendu `genui` remplacé par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0, fil A2UI v0.9 inchangé) : E-01 et E-02, hors des 9 de la fiche (pdr-0049).
# Décisions : pdr-0092 (décision 1, premier temps), pdr-0018 (A2UI v0.9 conservé), pdr-0053 (validation côté client), pdr-0056 (refus sur une surface active).
# Le moteur `a2ui_core` 0.10.0 lit aussi `"v0.9.1"` et `"1.0"` et refuse tout champ inconnu ([genui-migration-to-a2ui-packages]).
# Ordre du client (specs/022-genui-to-a2ui-packages/plan.md) : décodage, puis validateur, puis moteur. Un message que le décodeur refuse est montré au panneau avec le code du validateur.
# Avant 022, le convertisseur décodait avant le validateur : un message refusé au décodage était ignoré sans trace. E-01 et E-02 sont rouges au départ.
# Réécrits par 024 (fil v1.0, 2026-12-05) : E-01 refuse désormais un message `"v0.9"` reçu en direct (l'app accepte exactement `"1.0"` en direct) ; E-02 porte un createSurface v1.0. Depuis 024 (revue du plan P1), les deux validateurs, Go et Dart, ferment les clés du corps de chaque opération : un champ inconnu dans `createSurface` est refusé des deux côtés (fixtures `contracts/a2ui/genesis/v2/invalid/create_inline_*`). Suite : [p-fn-feature-a2ui-v1-wire-024](a2ui-v1-wire-024.feature).
# Automatisé en Flutter : apps/genesis_canvas/test/acceptance/moteur_a2ui.feature.
# Steps sans chiffre initial (pdr-0022-gherkin-steps-no-leading-digit).

Fonctionnalité: Le moteur de rendu refuse ce qui n'est pas de l'A2UI v1.0 en direct, et le refus se voit au panneau du protocole
  Depuis 024, l'app ne parle que l'A2UI v1.0 en direct (avant 024 : v0.9 seulement). Un message d'une autre version, ou dont un champ est inconnu, ne crée aucune surface. Le panneau du protocole le montre refusé, avec son code, comme tout autre message refusé.
  Contexte:
    Étant donné un faux backend local
    Et l'app lancée sur ce backend

  @E-01 @FR-05
  Scénario: E-01 Un message A2UI de version « v0.9 » reçu en direct est refusé et le refus se voit au panneau
    Quand le serveur émet un createSurface de version {'v0.9'}
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'bad_version'}
    Et aucune erreur n'est signalée

  @E-02 @FR-05
  Scénario: E-02 Un createSurface avec un champ inconnu est refusé et le refus se voit au panneau
    Quand le serveur émet un createSurface v1.0 avec le champ inconnu {'extra'}
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'bad_operation'}
    Et aucune erreur n'est signalée
