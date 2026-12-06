---
id: p-rm-beyond
title: Au-delà du talk
area: roadmap
status: draft
updated: 2026-12-06
sources: [specs/024-a2ui-v1-0-wire/plan.md, specs/022-genui-to-a2ui-packages/status.md, specs/020-post-talk-knowledge-refresh/status.md, product/sources/product-description.pdf#p2-p3, product/sources/product-description.pdf#p12, product/roadmap/backend-production-plan.md, knowledge:proto-a2a-overview]
links: [pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, p-rm-roadmap, p-rm-open-questions, p-fn-scope, p-ar-overview, pdr-0001-conference-demo-deliverable, pdr-0004-mvp-three-acts, pdr-0009-french-only, p-rm-backend-production-plan, ma-target-architecture, proto-a2a-overview, proto-a2a-agent-card, proto-mcp-overview, genui-a2ui-v1-rc, genui-a2ui-v09-to-v10, pdr-0092-post-talk-update-scope-and-order, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0028-linux-demo-machine, pdr-0029-local-docker-compose-hosting, pdr-0035-no-third-party-agent, p-fn-catalog, pdr-0065-009-act3-interact-details-assistant-decided, pdr-0007-closed-catalog-stage-theme, pdr-0014-six-component-catalog, p-ar-security]
tags: [au-dela, hors-perimetre, evolutions, roadmap]
---
# Au-delà du talk : pistes hors périmètre MVP

**En bref.** Pistes d'évolution après J9. **Toutes sont hors périmètre du MVP** ([pdr-0001](../decisions/pdr-0001-conference-demo-deliverable.md), [pdr-0004](../decisions/pdr-0004-mvp-three-acts.md)) : aucune ne doit consommer d'effort avant le talk sans décision explicite du porteur. Chaque piste retenue fera l'objet d'un PDR via le skill `product-decide`. Après le talk, le porteur a engagé la mise à jour du dépôt ([pdr-0092](../decisions/pdr-0092-post-talk-update-scope-and-order.md), fonctionnalités 020 à 025, suivies dans [roadmap.md](roadmap.md) § « Après le talk ») ; parmi les pistes ci-dessous, seul le passage à A2UI v1.0 en relevait (fait par 022 et 024). Les montées de Flutter (021) et du modèle voix (023, essai réel fait le 2026-12-06) n'y figuraient pas.

| Piste | Ce que ça apporte | Ce que ça demande | Source / lien | Statut |
|---|---|---|---|---|
| **Agent tiers en A2A** | Montrer un agent d'un autre éditeur qui s'intègre sans adaptation : « l'argument le plus fort de l'approche multi-agents » | Un agent externe publiant une Agent Card ; contrat de catalogue partagé ; un acte de plus | Fiche § 3 ; [Q-10](open-questions.md) ; [proto-a2a-overview], [proto-a2a-agent-card] | Hors de la démo (« Non, l'intérêt n'est pas là », [pdr-0035](../decisions/pdr-0035-no-third-party-agent.md)) ; après le talk : à confirmer par le porteur |
| **Vraies sources de données** | Crashlytics, App Store Connect, Google Play Console au lieu du jeu figé | Outils MCP ou agents A2A authentifiés (OAuth, secrets côté backend) ; fin du déterminisme de NFR-08 | Fiche § 3 « Hors périmètre » ; [proto-mcp-overview], [ma-mcp-security] | Hors MVP |
| **Web et mobile** | Même démo dans un navigateur ou sur téléphone | Rendu A2UI web/mobile ; contraintes Wasm, audio et permissions par plateforme | Fiche § 3 « Mobile et web : desktop uniquement » ; [pdr-0028](../decisions/pdr-0028-linux-demo-machine.md) (remplace pdr-0002) | Hors MVP |
| **Multi-utilisateur et persistance** | Plusieurs personnes sur un même tableau, historique au-delà de la session | Authentification, autorisation, stockage, tenants | Fiche § 3 « Hors périmètre » ; [p-rm-backend-production-plan](backend-production-plan.md) étapes 1, 4 | Hors MVP |
| **Autres langues** | Talk en anglais ou démo bilingue | Voix, consignes, catalogue et données localisés | Fiche § 3 ; [pdr-0009](../decisions/pdr-0009-french-only.md) | Hors MVP |
| **Ouvrir le code de la démo** | Les développeurs repartent avec un exemple GenUI + A2A complet | Retrait des dépendances internes, licence, nettoyage des secrets ; si Q-27 confirme « ce dépôt », le code y vit déjà ([pdr-0029](../decisions/pdr-0029-local-docker-compose-hosting.md)) | [Q-27](open-questions.md) | Hors MVP, non décidé |
| **Réutilisation dans les projets Septeo** | Porter le patron voix → orchestrateur → A2UI dans les produits (successeur d'`ai_voice_widget`) | Reprise du plan backend complet : Keycloak, Kong, Temporal, MCP gateway, observabilité | [p-rm-backend-production-plan](backend-production-plan.md) étapes 9 à 12 ; [ma-target-architecture] ; `knowledge/projects/` | Hors MVP |
| **Passage à A2UI v1.0** | Fil à la version courante de la spécification ; base des capacités v1.0 ci-dessous | Moteur `a2ui_core` / `a2ui_flutter` (`genui` arrêté) : **fait par 022** ; fil v1.0 (`"version": "1.0"`, `@path`), catalogue `genesis/v2`, kit Go et validateurs : **fait par 024** | [genui-a2ui-v1-rc], [genui-a2ui-v09-to-v10] ; [pdr-0092](../decisions/pdr-0092-post-talk-update-scope-and-order.md), [pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md), [pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md) | **Close** : 024 livrée le 2026-12-05 (`specs/024-a2ui-v1-0-wire/`, [pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md), qui remplace pdr-0096 D1 et D6) ; mêmes écrans, journaux v0.9 encore rejouables. Historique : notée par 020 le 2026-12-04, 022 livrée le 2026-12-04 (paquets, fil v0.9 inchangé) |

## Capacités A2UI v1.0 non adoptées par 024

Listées par [pdr-0098](../decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md) (§ Conséquences) ; celles qui passent par le fil agent → app sont refusées aujourd'hui par les deux validateurs (clés fermées, D3). Pistes possibles, **à décider par le porteur** : chacune passerait par une PDR (`product-decide`) et une fonctionnalité ; aucune n'est engagée.

| Capacité v1.0 | Ce qu'elle permettrait | Effet sur le produit actuel | Statut |
|---|---|---|---|
| RPC `callRendererFunction` / `callAgentFunction` | appels de fonction dans les deux sens (agent → renderer et renderer → agent), avec réponse et appelants déclarés au catalogue ([genui-a2ui-v1-rc]) | nouveau sens d'échange ; le canal WSS est descendant, les clics passent en HTTP ([pdr-0065](../decisions/pdr-0065-009-act3-interact-details-assistant-decided.md)) ; aujourd'hui `bad_operation` | Non décidé (porteur) |
| Catalogues mélangés dans une surface | composer avec plusieurs catalogues dans une surface (`@catalogId` par composant, [genui-a2ui-v1-rc]) | remet en cause le catalogue fermé ([pdr-0007](../decisions/pdr-0007-closed-catalog-stage-theme.md), [pdr-0014](../decisions/pdr-0014-six-component-catalog.md)) | Non décidé (porteur) |
| `createSurface` en ligne (`components`, `dataModel`, `metadata`) | créer une surface complète en un message | sans contrôle dédié, contournerait la liste blanche, les plafonds, pdr-0065 et le registre (pdr-0098 D3) ; aujourd'hui `bad_operation` | Non décidé (porteur) |
| `Action.event.userMessage` | un texte résolu par le renderer, joint à l'action sortante ([genui-a2ui-v1-rc]) | le retour vocal d'une action passe par l'orchestrateur ([pdr-0065](../decisions/pdr-0065-009-act3-interact-details-assistant-decided.md)) | Non décidé (porteur) |
| Binding A2A en tableau, type `application/a2ui+json` | parts conformes au binding de l'extension A2A v1.0 | aujourd'hui un message par `DataPart` objet, sans type MIME, lien interne (pdr-0098 D8) | Non décidé (porteur) |

## Règles

- Une piste ne remonte dans le MVP que par un PDR qui modifie [pdr-0004](../decisions/pdr-0004-mvp-three-acts.md).
- Les faits techniques appris en explorant une piste vont dans `knowledge/` (savoir réutilisable). Ce qui est propre à Genesis Canvas reste dans `product/`.
