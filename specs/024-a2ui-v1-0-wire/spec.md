# 024 — Protocole : passage du fil A2UI de v0.9 à v1.0

> **En bref.** Les agents Go émettent de l'A2UI v1.0, version courante de la spécification, et l'app le rend. Le public voit les mêmes écrans ; le panneau du protocole montre des messages v1.0. Les journaux de rejeu enregistrés en v0.9 restent rejouables.

- **Jalon** : après le talk ([pdr-0092](../../product/decisions/pdr-0092-post-talk-update-scope-and-order.md), décision 1, second temps). **Dépend de 022** (les paquets `a2ui_*` lisent v0.9 et v1.0 avec un seul `MessageProcessor`).
- **Exigences visées** : inchangées pour le rendu ; FR-05 (panneau du protocole : messages bruts) et le rejeu (acte 4) changent de contenu affiché, pas de comportement
- **Décisions applicables** : pdr-0092 ; la PDR de 022 (v0.9, à remplacer pour le protocole) ; pdr-0036 (les agents A2A produisent l'A2UI) ; pdr-0023 et pdr-0060 (composition par LLM guidé par exemples) ; pdr-0053 (validation côté client) ; pdr-0055 (`catalogId` en URI versionnée) ; pdr-0007, pdr-0014 (catalogue fermé de 6 composants) ; pdr-0032, pdr-0066 (rejeu)
- **Hors périmètre** : nouvelles capacités de v1.0 qui changent le produit (appels de fonction renderer ↔ agent, catalogues mélangés, `userMessage` sur les actions) : à lister pour le porteur, pas à adopter ; tout changement visuel ; un nouveau composant

## Sources
- Spécification v1.0 et guide d'évolution : `https://a2ui.org/specification/v1.0-a2ui/`, `https://a2ui.org/specification/v1.0-evolution-guide/` ; dans le dépôt `a2ui-project/a2ui` : `specification/v1_0/docs/`, et `specification/v0_9_1/docs/evolution_guide.md` pour l'étape intermédiaire.
- Guide de migration Dart (`dart_genui_to_1_0.md`) : notes « v1.0 » de chaque recette ; imports `package:a2ui_flutter/basic_catalog.dart` et `CommonSchemasV1`.
- Relevé : [`../020-post-talk-knowledge-refresh/research.md`](../020-post-talk-knowledge-refresh/research.md) § 2 (dont les points « non revérifiés », à confirmer ici) ; note « A2UI v0.9 → v1.0 » écrite par 020.

## Ce qui change sur le fil (à confirmer point par point sur la spécification à l'étape Définir)
- `version` vaut `"1.0"` (sans `v`) dans toutes les enveloppes.
- Préfixe `@` des clés de protocole : liaisons `path` → `@path`, appels `call` → `@call` ; clés d'enveloppe des composants `@accessibility`, `@checks`, `@metadata`, `@catalogId`.
- Un catalogue écrit pour v0.9 ne sert pas tel quel : le catalogue `genesis` est reconstruit avec `protocolVersion: 1.0`.
- Non revérifié : `createSurface` sans `theme`, `catalogId` facultatif, type MIME `application/a2ui+json`, renommage de `callFunction`.

## Surface touchée
- **Contrat** : `contracts/a2ui/genesis/v1/` (`catalog.json`, `examples/`, `invalid/`). Un catalogue v1.0 est un **nouveau contrat** : `contracts/a2ui/genesis/v2/` avec un nouvel `catalogId` versionné (pdr-0055), `v1/` conservé pour les journaux v0.9. Le nom exact de l'URI est une décision contrainte par pdr-0055 (même schéma, `/v2`).
- **Go** : `backend/agents/internal/{kit,delivery,quality,voice,llmcompose,dataset}` (construction des messages, exemples donnés au LLM, schéma de sortie structurée), `backend/orchestrator/internal/{app,adapter,domain,port,bootstrap}` (validation, registre de canevas, remise à vide), tests unitaires et d'acceptation (plus de 80 occurrences de `"version": "v0.9"`).
- **Flutter** : `A2uiDecoder` (version acceptée), `GenesisMessageValidator`, `genesisCatalog()` et les 6 composants (schémas `CommonSchemasV1`, lecture des liaisons), `A2uiGate`, journal et source de rejeu, fixtures de test, stories Widgetbook.
- **Protocole app ↔ backend** : `product/architecture/app-channel-contract.md` si l'enveloppe du canal cite la version.

## Règles
1. **Bascule nette, pas de double émission.** Le backend émet une seule version, `1.0`. *Amendé à Définir (choix C2 de `plan.md`, revue du plan P7, 2026-12-05) : pas de variable `A2UI_PROTOCOL_VERSION` ; la bascule se fait dans la branche, Go et Flutter ensemble ; la version est une constante par pile, reliée par un test au `protocolVersion` du contrat v2 ; aucun code d'émission v0.9 ne reste.*
2. **L'app accepte exactement** `"1.0"` en direct. En rejeu, elle accepte aussi `"v0.9"` pour les journaux enregistrés avant la bascule (pdr-0066 : le rejeu passe par le même gate) ; un journal ne mélange pas les versions.
3. **Validation deux fois** (orchestrateur puis client, pdr-0053) contre le catalogue v2 ; les cas `invalid/` sont portés en v1.0.
4. **Composition par LLM** : les exemples d'écrans attendus et le schéma de sortie structurée sont en v1.0 ; le repli sans LLM aussi. Les clés préfixées `@` doivent passer le mode strict de l'API Responses ([ma-openai-responses-structured-request]) : à vérifier d'abord, car c'est le risque principal ; si le mode strict refuse ces clés, le plan structuré reste dans un format interne et le kit Go écrit l'A2UI.
5. Ordre TDD : contrat v2 et ses exemples → kit Go (construction) → agents → orchestrateur (validation) → app (décodage, validation, catalogue) → rejeu → bascule du défaut. Go et Flutter en parallèle dès que le contrat v2 est committé.

## Scénarios (Gherkin)
À ajouter d'abord dans `product/functional/features/` (`product-curate`), puis automatisés :
- le panneau du protocole affiche des messages de version `1.0` pendant l'acte 1 ;
- un message `"v0.9"` reçu en direct est refusé et signalé ;
- un journal enregistré en v0.9 se rejoue à l'identique ;
- un message v1.0 hors catalogue `genesis` v2 est refusé (reprise du scénario « hors catalogue » existant).
Les scénarios existants des quatre actes restent verts sans changer de texte.

## Critères d'acceptation
- [ ] `contracts/a2ui/genesis/v2/` validé par les tests de contrat Go et Dart ; `v1/` inchangé
- [ ] Le backend émet v1.0 (constante reliée au contrat, C2) ; `grep` : plus de `"v0.9"` dans le code Go
- [ ] Suites d'acceptation Go et Flutter vertes, scénarios nouveaux compris, aucun scénario retiré
- [ ] Captures `app-smoke.sh` des actes 1 et 2 en direct v1.0 identiques à celles de 022 ; rejeu d'un journal v0.9 identique
- [ ] Essai réel **non requis** (aucun changement voix) ; un essai du compositeur LLM en v1.0 seulement si `openai-budget.sh check` répond OK, coût consigné
- [ ] `tools/loop/gate.sh --full` vert ; revue d'architecte CONFORME
- [ ] PDR « A2UI v1.0 » qui remplace celle de 022 pour le protocole ; `product/` à jour (`agents-protocols`, `app-channel-contract`, `backend`, `llm-composer`, `replay`, `security`, `catalog`, `beyond` : la piste « Passage à A2UI v1.0 » est close) ; notes `knowledge/` des pièges
- [ ] Capacités de v1.0 non adoptées listées dans `progress.md` pour le porteur

## Questions ouvertes
- Si le mode strict des sorties structurées refuse les clés `@…` et que le format interne ne suffit pas : `Q-xx` bloquante pour la seule partie « composition par LLM » ; le reste continue.
- `AGENTS.md` cite « A2UI » et le gabarit `specs/_templates/plan.md` cite « A2UI v0.9 » : le gabarit est mis à jour ici ; `AGENTS.md` est signalé au porteur.
