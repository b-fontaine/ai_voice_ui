# language: fr
Fonctionnalité: Le moteur de rendu refuse ce qui n'est pas de l'A2UI v0.9, et le refus se voit au panneau du protocole
  Scénarios E-01 et E-02 propres à la spec 022, copiés de
  product/functional/features/a2ui-engine-022.feature (référence, à ne pas
  modifier ici sans elle). Les deux messages sont propres au client : ce ne
  sont pas des fixtures du contrat. Aucune session n'est démarrée par le
  scénario : l'étape d'émission en ouvre une avant de publier.

  Contexte:
    Étant donné un faux backend local
    Et l'app lancée sur ce backend

  After:
    Alors l'app est fermée et le faux backend arrêté

  @E-01 @FR-05
  Scénario: E-01 Un message A2UI de version « 1.0 » est refusé et le refus se voit au panneau
    Quand le serveur émet un createSurface de version {'1.0'}
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'bad_version'}
    Et aucune erreur n'est signalée

  @E-02 @FR-05
  Scénario: E-02 Un createSurface avec un champ inconnu est refusé et le refus se voit au panneau
    Quand le serveur émet un createSurface v0.9 avec le champ inconnu {'extra'}
    Alors aucune surface n'est affichée
    Quand je clique sur le bouton du panneau protocole
    Alors le panneau protocole affiche un message {'refusé'}
    Et le panneau protocole affiche le code de refus {'bad_operation'}
    Et aucune erreur n'est signalée
