---
id: pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6
title: "PDR-0096 — A2UI v0.9 conservé, rendu par a2ui_core 0.10.0 et a2ui_flutter 0.6.0 figés à la place de genui"
area: decisions
status: validated
updated: 2026-12-06
sources: [knowledge:genui-migration-to-a2ui-packages, knowledge:ma-best-practices-review-2026-12, knowledge:genui-overview, specs/022-genui-to-a2ui-packages/spec.md, specs/022-genui-to-a2ui-packages/plan.md, specs/022-genui-to-a2ui-packages/status.md]
links: [pdr-0101-026-validators-refuse-update-without-root, pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade, pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0092-post-talk-update-scope-and-order, pdr-0010-pinned-experimental-versions, pdr-0053-client-side-a2ui-validation-from-007, pdr-0056-failed-agent-partial-surfaces-removed, pdr-0057-getit-composition-root-exception, pdr-0062-standing-rule-sheet-wins-assistant-decides-ui-details, pdr-0066-010-act4-replay-details-assistant-decided, p-fn-feature-a2ui-engine-022, p-ar-stack, p-ar-frontend, p-ar-frontend-screen, p-ar-replay, p-ar-overview, p-ar-security, p-ar-agents-protocols, p-ar-quality, p-ar-stage-runtime, p-ar-design-system, p-fn-nfr, p-fn-catalog, p-fn-glossary, p-readme, p-rm-backlog, p-rm-roadmap, p-rm-beyond, p-rm-backend-production-plan, p-rm-open-questions, genui-migration-to-a2ui-packages, ma-best-practices-review-2026-12, genui-overview]
tags: [pdr, decision, a2ui, a2ui_core, a2ui_flutter, genui, versions, migration, apres-talk]
decision_status: acceptée
decided_on: 2026-12-04
decided_by: "Benoît FONTAINE (porteur), conversation du 2026-12-04 (pdr-0092, décision 1) ; détails D3 à D6 : Assistant (délégation du porteur, pdr-0062)"
scope: technique
supersedes: [pdr-0018-a2ui-v09-genui-0-10-4]
superseded_by: null
---
# PDR-0096 — A2UI v0.9 conservé, rendu par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0

> **Depuis le 2026-12-05 : D1 et D6 sont remplacés par [pdr-0098](pdr-0098-a2ui-v1-0-wire-genesis-v2.md) (fil v1.0, deux catalogues en `strict`) ; D2 à D5 restent en vigueur.**
>
> **En bref.** Remplace pdr-0018 pour la partie paquets. Le fil reste A2UI v0.9 (`"version": "v0.9"` exactement). `genui`, arrêté sur pub.dev, est remplacé par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0, figés. Le choix des paquets et de l'ordre vient du porteur (pdr-0092, décision 1). Les détails du client (ordre de passage, codes, configuration) sont tranchés par l'assistant (pdr-0062). Mise en œuvre par la fonctionnalité 022.

Part de l'assistant : il a mis en forme D1 et D2, qui viennent du porteur par pdr-0092, et tranché D3 à D6, des détails techniques et d'affichage au panneau sur lesquels la fiche est muette. Le porteur peut contester ces quatre points.

## Contexte
- `genui` est arrêté au profit d'`a2ui_core` et d'`a2ui_flutter` [genui-overview] ; voir [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md) (décision 1 : d'abord les paquets en v0.9 (022), puis la v1.0 (024) ; décision 6 : 022 remplace pdr-0018 pour les paquets).
- Relevé pub.dev du 2026-12-04, à l'étape Définir de 022 : `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 sont les dernières versions publiées. `a2ui_flutter` 0.6.0 n'exige pas `material_ui` ([Q-96](../roadmap/open-questions.md) ne s'applique pas encore).
- `a2ui_core` 0.10.0 lit `"v0.9"`, `"v0.9.1"` et `"1.0"`. Il refuse tout champ inconnu. Il refuse un second `createSurface` (`INTEGRITY_ERROR`) [genui-migration-to-a2ui-packages].
- Avant 022, le convertisseur décodait l'A2UI avant le validateur du client ([pdr-0053](pdr-0053-client-side-a2ui-validation-from-007.md)). Un message refusé au décodage était donc ignoré sans trace au panneau du protocole.

## Hypothèses
- ✅ Le fil v0.9 se lit à l'identique par `a2ui_core` 0.10.0 (guide officiel de migration, [genui-migration-to-a2ui-packages]).
- ✅ Aucun exemple du contrat `genesis/v1` ne dépend d'une tolérance de `genui`. Prouvé en 022 (T11) : les 17 exemples du contrat et les journaux act1, act2, act3 et crashlist passent le moteur en `strict` sans aucune erreur.

## Options
1. **`a2ui_core` 0.10.0 + `a2ui_flutter` 0.6.0, fil v0.9** (retenue, pdr-0092)
2. Rester sur `genui` 0.10.4 (arrêté)
3. Passer à v1.0 en même temps (écartée par pdr-0092 : deux temps)

## Décision
- **D1.** Le fil agent → app reste A2UI v0.9 : `createSurface`, `updateComponents`, `updateDataModel`, `deleteSurface`, avec `"version": "v0.9"` exactement. L'app refuse `"v0.9.1"` et `"1.0"` tant que 024 n'est pas faite.
- **D2.** `a2ui_core: 0.10.0` et `a2ui_flutter: 0.6.0` sont épinglés sans `^` (pdr-0010) dans tous les membres du workspace qui en ont besoin. `genui` quitte le dépôt.
- **D3. Ordre de passage côté client** : décodage par le moteur (sans état, version stricte), puis validateur du client, puis moteur. Le message décodé est créé dans le gate du canevas seulement. Les événements de session et le journal ne portent que le JSON brut.
- **D4. Refus du décodeur** : le message passe par les règles sans état du validateur, dans l'ordre des codes du validateur Go (`too_large` avant `bad_version`, etc.). Si elles passent, il est refusé `bad_operation`. Sur une surface active, il suit la même compensation que tout autre refus ([pdr-0056](pdr-0056-failed-agent-partial-surfaces-removed.md)) ; un `createSurface` ainsi refusé n'est pas inscrit. Le refus se voit au panneau du protocole (scénarios E-01 et E-02, [p-fn-feature-a2ui-engine-022](../functional/features/a2ui-engine-022.feature)).
- **D5. Refus du moteur seul** (message accepté par le validateur) : aucune compensation. Le canevas ne change pas, le panneau montre « accepté », l'erreur est écrite par l'observateur d'erreurs du moteur, et le mode capture sort avec le code 1. Ce cas ne devrait pas arriver : le validateur est plus strict que le moteur sur le métier.
- **D6.** Le moteur tourne en `ValidationConfig.strict`, avec la même configuration pour l'app et les tests. Si un exemple du contrat ou un journal enregistré est refusé en `strict`, les deux passent ensemble en `relaxed`, et cette PDR est complétée.

## Raisons
- D1, D2 : décision du porteur (pdr-0092, décision 1).
- D3 et D4 : la spec de 022 veut un refus de version ou de champ inconnu visible au panneau. Avec un seul décodage, dans la couture du moteur, `entities/session` n'a plus de dépendance `a2ui_*` [ma-best-practices-review-2026-12]. Les codes restent alignés sur le validateur Go.
- D5 : défense en profondeur sans nouveau comportement visible. Une compensation ajouterait un chemin pour un cas qui ne devrait pas arriver.
- D6 : la surface partielle est retirée (pdr-0056) et chaque `updateComponents` porte un graphe complet. Une seule configuration évite de tester autre chose que ce qui tourne.

## Options écartées
- **Décoder dans le convertisseur** (comme avant) : les refus de version et de champ inconnu resteraient invisibles au panneau.
- **Un refus sans état propre au décodeur** (`refuse`) : il changerait les codes par rapport au Go et contournerait la compensation de pdr-0056 (revue du plan de 022, P1).
- **`relaxed` dans l'app, `strict` en test** : la configuration réelle ne serait jamais testée.

## Mise en œuvre (fonctionnalité 022, clôturée le 2026-12-04)
| Point | Constat | Preuve |
|---|---|---|
| D6 confirmé | `ValidationConfig.strict` retenu pour l'app et les tests, sans repli en `relaxed` : 17 exemples du contrat et journaux act1, act2, act3, crashlist sans erreur | T11, `specs/022-genui-to-a2ui-packages/status.md` |
| D5, cas réel | Un `updateComponents` sans composant `root` passe le validateur du client mais le moteur strict le refuse (« Missing root component ») : panneau « accepté », une ligne d'erreur, squelette inchangé, capture en code 1. D5 n'est donc pas théorique | T14 |
| Remise à vide | Revue du code, R1 : la remise à vide passe dans le **même flux** que les messages acceptés (`A2uiGate.reset()` pousse `CanvasResetRequested` dans `accepted`) ; l'ordre est structurel, plus une affaire de microtâches. Un message resté en mémoire ne peut plus suivre le `clear()` (`INTEGRITY_ERROR`) | R1, lot A (`9d02cd3`) |
| Copie profonde | Retirée du gate : `DataModel.set` d'`a2ui_core` copie déjà les valeurs, et le brut gelé du journal se décode tel quel | T15 |
| Rendu | Rejeu act1 et act2 d'un journal enregistré sous `genui` : captures identiques octet pour octet | Vérification de 022 |

## Conséquences
- [p-ar-stack](../architecture/stack.md), [p-ar-frontend](../architecture/frontend.md), [p-ar-frontend-screen](../architecture/frontend-screen.md), [p-ar-replay](../architecture/replay.md), [p-ar-overview](../architecture/overview.md), [p-ar-security](../architecture/security.md), ainsi que [p-ar-agents-protocols](../architecture/agents-protocols.md), [p-ar-quality](../architecture/quality.md), [p-ar-stage-runtime](../architecture/stage-runtime.md), [p-ar-design-system](../architecture/design-system.md) : mis à jour à la clôture de 022 (T92, 2026-12-04).
- NFR-10 : versions figées, `genui` remplacé par `a2ui_core` et `a2ui_flutter` ([p-fn-nfr](../functional/nfr.md), [p-rm-backlog](../roadmap/backlog.md), mis à jour à la clôture). Glossaire, catalogue, roadmap ([p-rm-beyond](../roadmap/beyond.md) : 022 livrée, 024 à faire) également.
- [Q-95](../roadmap/open-questions.md) : objet disparu avec 022 (`FallbackWidget` de `genui`) ; close par le porteur le 2026-12-05 (sans objet → pdr-0096).
- 024 remplacera D1 et D6 par sa propre PDR pour le protocole (pdr-0092, décision 6).

## Réexaminer si
- Une version d'`a2ui_flutter` qui exige `material_ui` est publiée : acceptée à la prochaine montée ([Q-96](../roadmap/open-questions.md) tranchée → [pdr-0100](pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade.md)).
- `a2ui_core` change le comportement de `processMessagesWithErrors`, de la validation `strict` ou du refus des champs inconnus.
- 024 commence (passage du fil à v1.0).

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-04 | Décision 1 de pdr-0092 : « A2UI en deux temps », d'abord `genui` → `a2ui_core` + `a2ui_flutter` avec le fil v0.9 | Benoît FONTAINE (porteur) |
| 2026-12-04 | PDR écrite à la revue du plan de 022 (T03), avant la montée des paquets ; D3 à D6 tranchés par l'assistant (pdr-0062) | Assistant |
| 2026-12-04 | Clôture de 022 (T92) : D1 à D6 inchangés ; D6 confirmé en `strict` (T11), cas D5 réel constaté (T14), remise à vide dans le flux du gate (R1), copie profonde retirée (T15) ; documentation produit mise à jour | Assistant |
| 2026-12-05 | Réexamen prévu (« 024 commence ») : **D1 et D6 remplacés par pdr-0098** (fil A2UI v1.0, catalogue `genesis` v2, `strict` reconfirmé avec deux catalogues) ; D2 à D5 reconfirmés (paquets figés, ordre décodage → validateur → moteur, refus du décodeur = `bad_operation` après les règles sans état, refus du moteur seul sans compensation) | Assistant (décision contrainte) |
| 2026-12-05 | **D3, D4 et D5 reconfirmés par le porteur.** Parole du porteur, conversation avec l'assistant de sa session principale, en réponse à onze points recommandés (« pdr-0096 : D3, D4 et D5 confirmés ») : « ok pour toutes tes recommandations, enregistre et relance la boucle ». En plus, le cas réel de T14 (un `updateComponents` sans composant `root` passe le validateur du client, le moteur `strict` le refuse, le panneau montre « accepté ») est à corriger : refus par les validateurs du client et du Go, fonctionnalité **026** « À faire », après la publication de 025 ([pdr-0101](pdr-0101-026-validators-refuse-update-without-root.md)) ; D5 reste la règle pour tout autre refus du moteur seul | Benoît FONTAINE (porteur), conversation |
| 2026-12-05 | Condition « Réexaminer si » sur `material_ui` traitée : [Q-96](../roadmap/open-questions.md) tranchée → [pdr-0100](pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade.md) (une version d'`a2ui_flutter` qui exige `material_ui` est acceptée à la prochaine montée ; D2 inchangé d'ici là). [Q-95](../roadmap/open-questions.md) close, sans objet depuis 022 | Benoît FONTAINE (porteur), conversation ; mise en forme : Assistant |
| 2026-12-06 | 026 : le cas réel de D5 devient le composant orphelin (« not reachable from 'root' ») ; un `updateComponents` sans `root` est refusé `missing_root` par le validateur ([pdr-0102](pdr-0102-026-missing-root-code-and-condition.md)) | Assistant |

Pas d'archive brute.
