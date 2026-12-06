---
id: pdr-0099-voice-instructions-gpt-live-1-1-template
title: "PDR-0099 — Instructions vocales restructurées selon le gabarit à sections de gpt-live-1.1, règles inchangées, avant l'unique essai réel de 023"
area: decisions
status: validated
updated: 2026-12-06
sources: [product/roadmap/open-questions.md, specs/023-voice-gpt-live-1-1-openai-go-v4/status.md, specs/020-post-talk-knowledge-refresh/status.md, backend/orchestrator/config/voice-instructions.fr.md, backend/orchestrator/internal/bootstrap/voice_instructions_test.go, knowledge:rt-gpt-live-delegation, knowledge:rt-gpt-live-overview, knowledge:ma-best-practices-review-2026-12]
links: [pdr-0097-voice-model-gpt-live-1-1-default, pdr-0037-voice-brise-delegated-instructions, pdr-0081-rail-in-replay-and-ignore-stray-speech, pdr-0082-016-voice-guard-and-repeat-request, pdr-0092-post-talk-update-scope-and-order, pdr-0012-voice-provider-openai, p-rm-open-questions, p-rm-roadmap, p-rm-backlog, p-ar-backend, p-ar-voice-recovery, p-fn-requirements, rt-gpt-live-delegation, rt-gpt-live-overview, ma-best-practices-review-2026-12, ma-openai-go-v4-migration]
tags: [pdr, decision, voice, gpt-live, gpt-live-1.1, instructions, prompt, "023", apres-talk]
decision_status: acceptée
decided_on: 2026-12-05
decided_by: "Benoît FONTAINE (porteur), conversation du 2026-12-05 avec l'assistant"
scope: technique
supersedes: []
superseded_by: null
---
# PDR-0099 — Instructions vocales au gabarit de `gpt-live-1.1`, puis essai réel de 023, puis publication de 025

> **En bref.** Tranche [Q-97](../roadmap/open-questions.md) (option 2). `voice-instructions.fr.md` est restructuré selon le gabarit à sections du guide de prompting de `gpt-live-1.1`, **sans changer les règles**, sous la garde de `voice_instructions_test.go`. Ensuite seulement a lieu l'unique essai réel plafonné de 023 ; ensuite le gel de 025 est levé et 025 est publiée.

Part de l'assistant : recommandation (option 2 de Q-97) et mise en forme. Le choix est du porteur.

## Contexte
- [Q-97](../roadmap/open-questions.md) : le guide officiel de prompting de `gpt-live-1.1` part d'un gabarit à sections (`Backchannel policy`, `Interruption policy`, `Delegation policy` en langage clair) ; `gpt-live-1` attendait `<|SpawnThinking|>` [rt-gpt-live-delegation], [rt-gpt-live-overview], [ma-best-practices-review-2026-12].
- `backend/orchestrator/config/voice-instructions.fr.md` est en prose libre ; son texte est délégué à l'assistant ([pdr-0037](pdr-0037-voice-brise-delegated-instructions.md)). Il porte deux règles du porteur : toujours déléguer release et affichage, ignorer un bruit parasite ([pdr-0081](pdr-0081-rail-in-replay-and-ignore-stray-speech.md) D2, consigne de silence de [pdr-0082](pdr-0082-016-voice-guard-and-repeat-request.md)).
- [pdr-0092](pdr-0092-post-talk-update-scope-and-order.md), décision 4 : un seul essai voix réel payant. [pdr-0097](pdr-0097-voice-model-gpt-live-1-1-default.md) : défaut `gpt-live-1.1` non validé en réel tant que cet essai n'a pas eu lieu ; il est obligatoire avant la publication de 025.

## Hypothèses
- ✅ Le gabarit à sections est celui du guide officiel de `gpt-live-1.1` [rt-gpt-live-delegation].
- ⚠️ Hypothèse non confirmée (reprise de pdr-0092 et pdr-0097) : `gpt-live-1.1` se comporte comme `gpt-live-1` pour la démo. L'essai réel de 023 (2026-12-06, client Go) la confirme pour la délégation, les surfaces et la fidélité des chiffres ; elle reste ouverte pour l'app Flutter, le barge-in et la demande hors catalogue.

## Options
1. Garder le texte et laisser l'essai réel juger.
2. **Restructurer le texte selon le gabarit sans changer les règles, garde par `voice_instructions_test.go`** (retenue).

## Décision
- **D1.** `voice-instructions.fr.md` suit le gabarit à sections de `gpt-live-1.1`. Les règles restent les mêmes : toujours déléguer les questions sur la release et les demandes d'affichage ; ignorer un bruit parasite ; reprise « pouvez-vous répéter ? » de pdr-0082 inchangée.
- **D2.** `voice_instructions_test.go` garde ces règles : il passe avant et après la restructuration, sans assertion retirée.
- **D3. Ordre** : (1) restructuration (D1, D2) ; (2) l'unique essai réel plafonné de 023 (pdr-0092 décision 4, garde-fou de budget) ; (3) levée du gel et publication de 025. L'essai n'a pas lieu avant D1.
- Voix (`brise` ou `sillage` passées par `OfString` en `openai-go` v4, [ma-openai-go-v4-migration]), fournisseur et mode de délégation : inchangés.

## Raisons
- Un seul essai payant est autorisé : le texte des instructions doit être définitif avant (reco de Q-97).
- Le gabarit vient du guide officiel du modèle désormais par défaut ; le garder en prose libre ferait juger l'essai sur un prompt non conforme.

## Options écartées
- **Garder le texte** : l'essai unique jugerait un prompt écrit pour `gpt-live-1` ; une régression ne dirait pas si elle vient du modèle ou du prompt.

## Conséquences
- [p-ar-backend](../architecture/backend.md) (`VOICE_INSTRUCTIONS_FILE`) et [p-ar-voice-recovery](../architecture/voice-recovery.md) : la structure du fichier change, pas les consignes.
- [pdr-0097](pdr-0097-voice-model-gpt-live-1-1-default.md) : l'essai réel de 023 est débloqué, après D1.
- [p-rm-roadmap](../roadmap/roadmap.md), [p-rm-backlog](../roadmap/backlog.md), [p-fn-requirements](../functional/requirements.md) : 023 « essai réel débloqué par Q-97 tranchée » ; 025 publiée après l'essai.
- [Q-99](../roadmap/open-questions.md) (réglages de chevauchement et de reprise) : indépendante, réglée par le porteur en répétition.

## Réexaminer si
- l'essai réel montre une régression sur la délégation, le « Stop » ou le silence face au bruit ;
- OpenAI change le guide de prompting de `gpt-live-1.1` ou publie un autre snapshot.

## Historique
| Date | Événement | Qui |
|---|---|---|
| 2026-12-05 | Acceptée. Parole du porteur, conversation avec l'assistant de sa session principale, en réponse à onze points recommandés (dont « Q-97 : option 2 ») : « ok pour toutes tes recommandations, enregistre et relance la boucle » | Benoît FONTAINE (porteur), conversation |
| 2026-12-05 | Consignée en PDR ; Q-97 passe à « tranchée → pdr-0099 » | Assistant (mise en forme) |
| 2026-12-06 | Instructions éprouvées au gabarit lors de l'essai réel unique de 023 (VERDICT OK, `gpt-live-1.1`, client Go `act1` : délégation, 4 surfaces, commentaire fidèle aux vrais chiffres, sans mot parasite). Non couvert : « Stop » depuis l'interface, barge-in, silence face au bruit, demande hors catalogue. Décision inchangée | Assistant (constat de 023, T91 de 025) |

Pas d'archive brute.
