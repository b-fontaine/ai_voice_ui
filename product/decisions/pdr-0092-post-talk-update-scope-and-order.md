---
id: pdr-0092-post-talk-update-scope-and-order
title: "PDR-0092 — Mise à jour du dépôt après le talk : périmètre et ordre (020 à 025)"
area: decisions
status: validated
updated: 2026-12-06
sources: [specs/020-post-talk-knowledge-refresh/research.md, specs/progress.md, knowledge:genui-overview, knowledge:ma-package-versions, knowledge:genui-a2ui-v1-rc]
links: [pdr-0099-voice-instructions-gpt-live-1-1-template, pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade, pdr-0101-026-validators-refuse-update-without-root, pdr-0097-voice-model-gpt-live-1-1-default, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0010-pinned-experimental-versions, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0090-flutter-3-47-9-pinned, pdr-0047-go-and-tool-versions-pinned, pdr-0001-conference-demo-deliverable, p-rm-beyond, p-ar-stack, genui-overview, ma-package-versions, genui-a2ui-v1-rc, adr-0008-ds-widgetbook-4-beta]
tags: [pdr, decision, versions, migration, a2ui, flutter, slides, apres-talk]
decision_status: acceptée
decided_on: 2026-12-04
decided_by: "Benoît FONTAINE (porteur), conversation avec l'assistant du 2026-12-04"
scope: mixte
supersedes: []
superseded_by: null
---
# PDR-0092 — Mise à jour du dépôt après le talk : périmètre et ordre

> **En bref.** Le talk du 2026-11-12 est passé et `genui` est arrêté sur pub.dev. Le porteur demande de remettre le dépôt à jour (base de connaissances, bonnes pratiques, code, slides, documentation) par la boucle. Il tranche quatre points : A2UI en deux temps (v0.9 puis v1.0), Flutter 3.50.1, slides tenues à jour, un essai voix réel plafonné. Six fonctionnalités (020 à 025) sont inscrites dans cet ordre.

Part de l'assistant : relevé des versions à la source, recommandation sur chaque point, mise en forme. Les quatre choix sont du porteur.

## Contexte
- Demande du porteur (2026-12-03) : « Je pense qu'il est temps de mettre à jour ce repository. […] le package genui était devenu déprécié juste avant ma présentation. »
- Précision du porteur (2026-12-04) : « J'ai vu qu'il y avait une PR mais je veux aller plus loin : reprendre la base de connaissances et mettre à jour toutes les infos qui ont eu une évolution ; refaire le point sur les bonnes pratiques ; migrer le code du projet d'exemple en le testant ; mettre à jour les slides ; mettre à jour les autres éléments de documentation. Et, aussi, préparer tout ça pour le lancer dans la boucle. »
- Relevé du 2026-12-04 (`specs/020-post-talk-knowledge-refresh/research.md`) : `genui` arrêté et remplacé par `a2ui_flutter` ; `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 ; A2UI v1.0 courante ; `gpt-live-1` déprécié le 2026-12-01 (arrêt le 2027-06-01) ; `openai-go` v4 ; Flutter 3.50.1. Les notes [genui-overview], [ma-package-versions] et [genui-a2ui-v1-rc] datent d'avant ces changements : 020 les met à jour.
- Les versions étaient figées pour le talk ([pdr-0010](pdr-0010-pinned-experimental-versions.md), [pdr-0018](pdr-0018-a2ui-v09-genui-0-10-4.md), [pdr-0090](pdr-0090-flutter-3-47-9-pinned.md), [pdr-0047](pdr-0047-go-and-tool-versions-pinned.md)). La condition de réexamen de pdr-0010 (« la refonte modulaire `a2ui_flutter` remplace `genui` ») est remplie. Le passage à A2UI v1.0 était une piste hors MVP de [p-rm-beyond](../roadmap/beyond.md).

## Hypothèses
- ✅ `a2ui_flutter` 0.6.0 se résout sous Flutter 3.47.9 comme sous 3.50.1 (contrainte `flutter: >=3.47.0`, pub.dev, 2026-12-04).
- ⚠️ Hypothèse non confirmée : `gpt-live-1.1` se comporte comme `gpt-live-1` pour la démo (délégation, « Stop », chevauchement). L'essai réel de 023 (2026-12-06, client Go `act1`, VERDICT OK) la confirme pour la délégation, les surfaces et la fidélité des chiffres ; **elle reste ouverte** pour l'app Flutter, le « Stop » depuis l'interface, le barge-in et la demande hors catalogue (non couverts).
- ~~⚠️ Hypothèse non confirmée : Widgetbook 4.0.0-beta.15 et les paquets plafonnés (`build_runner`, `bloc_test`) se résolvent sous Flutter 3.50.1. À établir par 021.~~ Établi par 021 (2026-12-04) : beta.15 et `bloc_test` 10.0.1 se résolvent ; `build_runner` reste plafonné à 2.16.1 (`build` 5 bloqué). Voir [pdr-0093](pdr-0093-flutter-3-50-1-pinned.md).

## Options
Posées au porteur le 2026-12-04, option retenue en gras.

1. Protocole A2UI : **v0.9 puis v1.0** ; v0.9 seulement ; v1.0 directement.
2. Flutter : **monter à 3.50.1** ; rester en 3.47.9.
3. Slides : **deck vivant mis à jour** ; deck figé avec un addendum ; ne pas y toucher.
4. Essai réel de `gpt-live-1.1` par la boucle : **oui, un essai plafonné** ; non, le porteur teste lui-même.

## Décision
1. **A2UI en deux temps.** D'abord `genui` → `a2ui_core` + `a2ui_flutter` en gardant le fil v0.9 (022) ; ensuite le backend Go, le contrat du catalogue `genesis` et l'app passent à v1.0 (024).
2. **Flutter 3.50.1** (Dart 3.14.0), dans une fonctionnalité dédiée placée avant la migration A2UI (021), avec les montées mineures des paquets et de Go.
3. **Les slides suivent le dépôt** : noms d'API, versions, extraits de code ; la slide finale « dernière minute » devient un état des lieux depuis le talk. La version jouée le 2026-11-12 reste accessible par un tag git (025).
4. **Un essai réel payant, un seul,** est autorisé à la boucle pour valider `gpt-live-1.1`, sous le garde-fou `tools/loop/openai-budget.sh` et avec le coût consigné dans `specs/openai-spend.tsv` (023).
5. **Ordre** (corrigé le 2026-12-04, voir Historique : 021 s'exécute avant 020) : 020 base de connaissances et bonnes pratiques → 021 socle (Flutter, paquets, Go) → 022 paquets A2UI en v0.9 → 023 voix (`gpt-live-1.1`, `openai-go` v4) → 024 A2UI v1.0 → 025 documentation et slides.
6. La politique d'épinglage de pdr-0010 est conservée : versions exactes, `pubspec.lock` et `go.sum` committés. Chaque fonctionnalité crée la PDR qui remplace celle dont elle change la version (021 → pdr-0090 et pdr-0047 ; 022 → pdr-0018 pour les paquets ; 024 → la PDR de 022 pour le protocole).

## Raisons
- Le guide officiel de migration recommande de garder v0.9 tant que l'agent ne change pas dans la même étape : deux étapes vertes valent mieux qu'un seul lot (recommandation de l'assistant, retenue par le porteur).
- La prochaine version d'`a2ui_flutter` passera au paquet `material_ui` découplé : monter Flutter d'abord évite de migrer deux fois.
- La base de connaissances vient en premier : les fonctionnalités suivantes s'appuient sur des notes à jour (AGENTS.md § 1).
- La documentation et les slides viennent en dernier : elles décrivent l'état final.

## Options écartées
- **v0.9 seulement** : le dépôt resterait sur une version « précédente » de la spécification.
- **v1.0 directement** : paquets, app, backend, contrat et rejeu changeraient dans un seul lot, difficile à diagnostiquer s'il casse.
- **Rester en Flutter 3.47.9** : possible aujourd'hui, mais repousse la migration Material.
- **Deck figé** : les slides et le dépôt divergeraient ; le tag git garde la version jouée.
- **Fusionner la PR #9** : elle vise `a2ui_core` 0.6.0 et `a2ui_flutter` 0.2.0, n'est plus fusionnable, et ne couvre ni la base de connaissances ni v1.0. Elle sert de référence de lecture à 022. Sa fermeture reste au porteur.

## Conséquences
- `specs/progress.md` : six lignes « À faire » (020 à 025) ; `spec.md` de chacune rédigée le 2026-12-04, `plan.md` et `tasks.md` à écrire par la boucle à l'étape Définir.
- [p-ar-stack](../architecture/stack.md) et les pages d'architecture changent au fil de 021 à 024 ; 025 fait le balayage final.
- [p-rm-beyond](../roadmap/beyond.md) : la piste « Passage à A2UI v1.0 » devient la fonctionnalité 024 (à noter par 020 ou 024).
- [pdr-0001](pdr-0001-conference-demo-deliverable.md) : le livrable reste une démo de conférence ; le périmètre fonctionnel ne change pas, aucun acte n'est ajouté ni retiré.
- Hors boucle (ses règles lui interdisent ces fichiers) : `AGENTS.md`, `.claude/` et `tools/loop/` sont mis à jour par l'assistant à la demande du porteur, après les fonctionnalités qui les rendent faux.

## Réexaminer si
- 021 montre qu'un paquet nécessaire ne se résout pas sous Flutter 3.50.1 ;
- la répétition (app Flutter, barge-in, demande hors catalogue) montre une régression de `gpt-live-1.1` sur la démo (l'essai réel de 023 du 2026-12-06 n'en montre pas sur la délégation) ;
- une version d'`a2ui_flutter` cassante (`material_ui`) sort pendant 022 ou 024 : la version figée au début de la fonctionnalité est gardée, la montée fait l'objet d'une nouvelle fonctionnalité.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-04 | Acceptée : quatre choix du porteur (« v0.9 puis v1.0 », « Monter à 3.50.1 », « Deck vivant mis à jour », « Oui, un essai plafonné »), en réponse aux questions de l'assistant | Benoît FONTAINE (porteur), conversation |
| 2026-12-04 | Consignée en PDR ; fonctionnalités 020 à 025 inscrites | Assistant (mise en forme) |
| 2026-12-04 | Ordre d'exécution corrigé : **021 avant 020**, le reste inchangé (021 → 020 → 022 → 023 → 024 → 025). Fait constaté : seul Flutter 3.50.1 est installé sur la machine et le dépôt exige 3.47.9, donc la porte de qualité ne tourne pas avant la montée de 021. Correction contrainte par ce fait ; les quatre choix du porteur ne changent pas | Assistant (correction contrainte, signalée au porteur) |
| 2026-12-04 | Hypothèse de résolution (beta.15, paquets plafonnés) établie par 021 ; versions figées par [pdr-0093](pdr-0093-flutter-3-50-1-pinned.md) et [pdr-0094](pdr-0094-go-1-27-4-and-tool-versions-pinned.md), décision inchangée | Assistant (constat de 021) |
| 2026-12-05 | 023 : modèle voix par défaut `gpt-live-1.1` consigné par [pdr-0097](pdr-0097-voice-model-gpt-live-1-1-default.md) (décision contrainte) ; `openai-go` v4.2.0 à l'historique de [pdr-0094](pdr-0094-go-1-27-4-and-tool-versions-pinned.md). L'hypothèse sur le comportement de `gpt-live-1.1` reste ouverte : l'essai réel (décision 4) attend Q-97. Décision inchangée | Assistant (constat de 023) |
| 2026-12-05 | Décisions du porteur sur les questions ouvertes par 020 à 024 (« ok pour toutes tes recommandations, enregistre et relance la boucle », conversation) : Q-97 → [pdr-0099](pdr-0099-voice-instructions-gpt-live-1-1-template.md) (instructions restructurées, puis l'essai réel de la décision 4, puis la publication de 025) ; Q-96 → [pdr-0100](pdr-0100-a2ui-flutter-material-ui-accepted-next-upgrade.md) ; fonctionnalité **026** ajoutée après 025, hors des six fonctionnalités de cette PDR ([pdr-0101](pdr-0101-026-validators-refuse-update-without-root.md)). Décision inchangée | Benoît FONTAINE (porteur), conversation ; mise en forme : Assistant |
| 2026-12-06 | Essai réel de la décision 4 **fait** (023, VERDICT OK, 28 s, 0,04 €, total 0,62 € / 12 €) : client Go `act1`, pas l'app Flutter. Hypothèse ⚠️ sur `gpt-live-1.1` : confirmée pour la délégation, les surfaces A2UI 1.0 et la fidélité des chiffres ; **reste ouverte** pour l'app Flutter, le « Stop » depuis l'interface, le barge-in et la demande hors catalogue (RG-08). Détail dans [pdr-0097](pdr-0097-voice-model-gpt-live-1-1-default.md). Décision inchangée | Assistant (constat de 023, T91 de 025) |

Pas d'archive brute.
