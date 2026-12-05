# language: fr
Fonctionnalité: L'app parle A2UI v1.0 en direct et rejoue encore les journaux enregistrés en v0.9
  Scénarios W-01 à W-04 propres à la spec 024, copiés de
  product/functional/features/a2ui-v1-wire-024.feature (référence, à ne pas
  modifier ici sans elle). Les agents émettent de l'A2UI v1.0 contre le
  catalogue genesis v2 (choix C1). Un scénario enregistré en v0.9 se rejoue à
  l'identique (C3, C4). Un message hors du catalogue v2, ou qui utilise une
  capacité v1.0 non adoptée, est refusé et le refus se voit au panneau.

  After:
    Alors l'app est fermée et le faux backend arrêté

  @W-01 @FR-05
  Scénario: W-01 Le panneau du protocole montre des messages de version « 1.0 » pendant l'acte 1
    Étant donné un faux backend local
    Et l'app lancée sur ce backend
    Quand le serveur émet les surfaces de l'acte 1
    Et je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche des messages de version {'1.0'}
    Et aucun message n'est refusé
    Et aucune erreur n'est signalée

  @W-02 @FR-09
  Scénario: W-02 Un scénario enregistré en v0.9 se rejoue à l'identique, rejeu de l'acte 4 compris
    Étant donné l'app lancée sur le scénario embarqué {'act1-replay-v09'}
    Quand le scénario est entièrement joué
    Alors les quatre cellules de l'acte 1 sont affichées comme avec le scénario {'act1-replay'}
    Et aucun message n'est refusé
    Quand je rejoue le journal jusqu'à la moitié
    Alors aucun message n'est refusé
    Et aucune erreur n'est signalée

  @W-03 @FR-05
  Scénario: W-03 Un createSurface v1.0 qui vise le catalogue genesis v1 est refusé en direct
    Étant donné un faux backend local
    Et l'app lancée sur ce backend
    Quand le serveur émet un createSurface de version {'1.0'} sur le catalogue genesis {'v1'}
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'bad_catalog'}
    Et aucune erreur n'est signalée

  @W-04 @FR-05
  Scénario: W-04 Un createSurface v1.0 qui porte ses composants en ligne est refusé
    Étant donné un faux backend local
    Et l'app lancée sur ce backend
    Quand le serveur émet un createSurface de version {'1.0'} avec des composants en ligne
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'bad_operation'}
    Et aucune erreur n'est signalée
