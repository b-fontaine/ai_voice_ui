---
id: pdr-0101-026-validators-refuse-update-without-root
title: "PDR-0101 — 026 : les validateurs A2UI du client et du Go refusent un updateComponents sans composant root"
area: decisions
status: validated
updated: 2026-12-06
sources: [specs/022-genui-to-a2ui-packages/status.md, specs/022-genui-to-a2ui-packages/plan.md, knowledge:genui-migration-to-a2ui-packages, knowledge:genui-a2ui-security]
links: [pdr-0102-026-missing-root-code-and-condition, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0053-client-side-a2ui-validation-from-007, pdr-0056-failed-agent-partial-surfaces-removed, pdr-0062-standing-rule-sheet-wins-assistant-decides-ui-details, pdr-0099-voice-instructions-gpt-live-1-1-template, p-ar-agents-protocols, p-ar-frontend-screen, p-ar-quality, p-rm-backlog, p-rm-roadmap, genui-migration-to-a2ui-packages, genui-a2ui-security]
tags: [pdr, decision, a2ui, validateur, a2ui_core, protocole, "026", apres-talk]
decision_status: acceptée
decided_on: 2026-12-05
decided_by: "Benoît FONTAINE (porteur), conversation du 2026-12-05 avec l'assistant"
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0101 — 026 : refus d'un `updateComponents` sans `root` par les deux validateurs

> **En bref.** Le cas réel de T14 (022) est corrigé : un `updateComponents` sans composant `root` doit être **refusé par le validateur**, côté client (Dart) et côté Go, pour que le panneau du protocole ne montre plus « accepté » quand le moteur refuse. Nouvelle fonctionnalité **026**, « À faire », traitée **après la publication de 025**. [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) D3, D4 et D5 restent en vigueur.

Part de l'assistant : constat (022, T14), recommandation et mise en forme. Le choix est du porteur.

## Contexte
- 022, T14 (`specs/022-genui-to-a2ui-packages/status.md`, 2026-12-04, commit `93ae9a2`) : un `updateComponents` sans composant `root` passe le validateur du client, mais le moteur le refuse en `strict` (« Missing root component »). Le panneau le montre « accepté », une seule ligne d'erreur part sur `errorSink`, le squelette reste affiché et le mode capture sort avec le code 1 [genui-migration-to-a2ui-packages].
- [pdr-0096](pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md) D5 traite ce « refus du moteur seul » sans compensation ; il ne devait pas arriver, le validateur étant censé être plus strict que le moteur sur le métier.
- Les deux validateurs partagent leurs codes fermés et leurs fixtures négatives (`contracts/a2ui/genesis/v2/invalid/`, [p-ar-agents-protocols](../architecture/agents-protocols.md), [pdr-0053](pdr-0053-client-side-a2ui-validation-from-007.md), [pdr-0098](pdr-0098-a2ui-v1-0-wire-genesis-v2.md)).

## Options
1. **Refuser ce message dans les deux validateurs** (retenue).
2. Garder D5 tel quel pour ce cas (panneau « accepté », erreur du moteur seulement).

## Décision
- **D1.** Le validateur du client et le validateur Go refusent un `updateComponents` dont les composants ne contiennent pas `root`. Le panneau du protocole le montre refusé.
- **D2.** Le refus suit le chemin commun des refus du validateur : compensation sur une surface active ([pdr-0056](pdr-0056-failed-agent-partial-surfaces-removed.md)), comme pdr-0096 D4.
- **D3.** Parité Go/Dart par une fixture négative partagée, dans le contrat v2 et, si le rejeu v0.9 est concerné, dans `v1/invalid/`.
- **D4.** pdr-0096 D5 reste la règle pour tout autre refus du moteur seul.
- **Calendrier** : fonctionnalité 026, après la publication de 025 (elle-même après l'essai réel de 023, [pdr-0099](pdr-0099-voice-instructions-gpt-live-1-1-template.md)).
- Détails laissés à 026, à l'étape Définir (tranchés le 2026-12-06 par [pdr-0102](pdr-0102-026-missing-root-code-and-condition.md)) (boucle, [pdr-0062](pdr-0062-standing-rule-sheet-wins-assistant-decides-ui-details.md) pour l'affichage) : code de refus (code existant ou nouveau code commun) ; condition exacte (chaque `updateComponents`, ou le premier d'une surface seulement), à aligner sur le comportement du moteur `strict` et sur la règle « chaque `updateComponents` porte un graphe complet » (pdr-0096, raisons de D6).

## Raisons
- Le panneau du protocole doit dire vrai (écran qui montre la fabrication) : « accepté » suivi d'un refus du moteur trompe le public.
- Un refus dans le validateur rend visible et testé un cas aujourd'hui seulement journalisé.

## Options écartées
- **Garder D5 pour ce cas** : le cas n'est plus théorique (T14) ; le panneau resterait faux.

## Conséquences
- [p-ar-agents-protocols](../architecture/agents-protocols.md), [p-ar-frontend-screen](../architecture/frontend-screen.md), [p-ar-quality](../architecture/quality.md) : à mettre à jour par 026 à sa clôture.
- [p-rm-backlog](../roadmap/backlog.md) et [p-rm-roadmap](../roadmap/roadmap.md) : 026 inscrite « À faire ».
- `specs/progress.md` et `specs/026-*/` : à créer par la session principale ou la boucle (hors `product/`).

## Réexaminer si
- `a2ui_core` change le refus « Missing root component » en `strict` ;
- une version du protocole autorise un `updateComponents` partiel sans `root`.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-05 | Acceptée. Recommandation relayée par l'assistant de la session principale : « le cas réel trouvé en T14 (de 022) est à corriger : un `updateComponents` sans composant `root` doit être refusé par le validateur, côté client et côté Go, pour que le panneau du protocole ne montre plus « accepté » quand le moteur refuse. Nouvelle fonctionnalité « À faire » (026), à traiter après la publication de 025 ». Parole du porteur, conversation avec l'assistant : « ok pour toutes tes recommandations, enregistre et relance la boucle » | Benoît FONTAINE (porteur), conversation |
| 2026-12-05 | Consignée en PDR ; 026 inscrite au backlog et à la roadmap ; ligne d'Historique dans pdr-0096 | Assistant (mise en forme) |
| 2026-12-06 | Détails laissés à 026 tranchés par [pdr-0102](pdr-0102-026-missing-root-code-and-condition.md) (code `missing_root`, condition « chaque `updateComponents` porte `root` », ordre des contrôles, parité, affichage) ; la décision du porteur n'est pas modifiée | Assistant (délégation du porteur, pdr-0062) |
| 2026-12-06 | Livrée par 026 le 2026-12-06 : refus par les validateurs du client et du Go, code `missing_root` ([pdr-0102](pdr-0102-026-missing-root-code-and-condition.md)) ; la décision du porteur n'est pas modifiée | Assistant (mise en forme) |

Pas d'archive brute.
