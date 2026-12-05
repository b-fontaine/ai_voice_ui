# language: fr
# id: p-fn-feature-a2ui-v1-wire-024
# Scénarios complémentaires de 024 (fil A2UI v0.9 → v1.0) : W-01 à W-04, hors des 9 de la fiche (pdr-0049).
# Spec : specs/024-a2ui-v1-0-wire/spec.md ; plan : choix C1 à C5 et revue du plan P1 à P3 (specs/024-a2ui-v1-0-wire/plan.md).
# Décisions : pdr-0092 (décision 1, second temps), pdr-0053 (validation côté client), pdr-0055 (catalogId versionné : genesis/v2 pour v1.0), pdr-0066 (le rejeu repasse par le même gate, mêmes verdicts).
# Faits : [genui-a2ui-v09-to-v10], [genui-a2ui-v1-rc], [genui-catalog-ids].
# Le refus d'un message v0.9 reçu en direct est E-01 (réécrit, a2ui-engine-022.feature) ; E-02 y est porté en v1.0.
# Les scénarios des quatre actes ne changent pas de texte : ils passent en v1.0 par le contrat genesis/v2.
# Automatisé en Flutter : apps/genesis_canvas/test/acceptance/fil_a2ui_v1.feature.
# Steps sans chiffre initial (pdr-0022-gherkin-steps-no-leading-digit).

Fonctionnalité: L'app parle A2UI v1.0 en direct et rejoue encore les journaux enregistrés en v0.9
  Les agents émettent de l'A2UI v1.0 contre le catalogue genesis v2. Le public voit les mêmes écrans ; le panneau du protocole montre des messages v1.0. Un scénario enregistré en v0.9 se rejoue à l'identique. Un message hors du catalogue v2, ou qui utilise une capacité v1.0 non adoptée, est refusé et le refus se voit au panneau.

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
