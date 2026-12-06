# language: fr
# Copie des scénarios RT-01 et RT-02 de
# product/functional/features/a2ui-validator-root-026.feature (référence, à ne
# pas modifier ici sans elle). Steps sans chiffre initial (pdr-0022).
Fonctionnalité: Un updateComponents sans composant root est refusé par le validateur et le refus se voit au panneau du protocole
  Chaque updateComponents porte un graphe complet, composant root compris (pdr-0102). Sans root, le validateur refuse le message avec le code missing_root : la surface active est retirée et bloquée, le panneau du protocole montre « refusé », et le moteur ne reçoit pas le message (aucune erreur).
  Contexte:
    Étant donné un faux backend local
    Et l'app lancée sur ce backend

  After:
    Alors l'app est fermée et le faux backend arrêté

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
