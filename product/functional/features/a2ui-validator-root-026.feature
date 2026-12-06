# language: fr
# id: p-fn-feature-a2ui-validator-root-026
# Scénarios complémentaires de 026 (les validateurs A2UI refusent un updateComponents sans composant root) : RT-01 et RT-02, hors des 9 de la fiche (pdr-0049). RT-xx, car R-01..R-09 (010) et R-01..R-11 (016) existent déjà.
# Décisions : pdr-0101 (le porteur : refus par les deux validateurs), pdr-0102 (condition « chaque updateComponents porte root », code fermé commun missing_root, contrôle après les autres contrôles de composants), pdr-0053 (validation côté client), pdr-0056 (surface active retirée et bloquée), pdr-0062.
# Contexte : cas réel T14 de 022. Avant 026, le message passait le validateur (panneau « accepté »), puis le moteur strict le refusait (« Missing root component »). RT-01 est rouge au départ ; RT-02 est un garde-fou de non-régression, vert avant et après.
# Le pendant Go (refus par le validateur avant le registre, qui reste inchangé, puis compensation de la surface par l'orchestrateur) est testé en Go (build tag acceptance) et par les fixtures partagées contracts/a2ui/genesis/v2/invalid/update_without_root.jsonl (et v1/invalid/ pour le rejeu v0.9), entrée expected.json → missing_root.
# Étapes nouvelles (les autres existent dans a2ui-engine-022.feature et a2ui-v1-wire-024.feature) :
#   « le serveur émet un createSurface v1.0 puis un updateComponents {'sans'} composant root » (et {'avec'}) : createSurface v1.0 sur le catalogue genesis v2, puis un updateComponents de composants valides, avec ou sans composant d'id root ;
#   « la surface {'<id>'} est affichée » : la surface existe à l'écran ;
#   « le panneau protocole affiche un message {'accepté'} » : symétrique de {'refusé'}.
# Automatisé en Flutter : apps/genesis_canvas/test/acceptance/validateur_root.feature.
# Steps sans chiffre initial (pdr-0022-gherkin-steps-no-leading-digit).

Fonctionnalité: Un updateComponents sans composant root est refusé par le validateur et le refus se voit au panneau du protocole
  Chaque updateComponents porte un graphe complet, composant root compris (pdr-0102). Sans root, le validateur refuse le message avec le code missing_root : la surface active est retirée et bloquée, le panneau du protocole montre « refusé », et le moteur ne reçoit pas le message (aucune erreur).
  Contexte:
    Étant donné un faux backend local
    Et l'app lancée sur ce backend

  @RT-01 @FR-05
  Scénario: RT-01 Un updateComponents sans composant root est refusé, la surface est retirée et le refus se voit au panneau
    Quand le serveur émet un createSurface v1.0 puis un updateComponents {'sans'} composant root
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'missing_root'}
    Et aucune erreur n'est signalée

  @RT-02 @FR-05
  Scénario: RT-02 Un updateComponents avec composant root reste accepté
    Quand le serveur émet un createSurface v1.0 puis un updateComponents {'avec'} composant root
    Alors la surface {'crashes'} est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'accepté'}
    Et aucun message n'est refusé
    Et aucune erreur n'est signalée
