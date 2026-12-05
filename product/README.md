---
id: p-readme
title: Documentation produit Genesis Canvas
area: meta
status: draft
updated: 2026-12-05
sources: [specs/024-a2ui-v1-0-wire/plan.md, product/sources/product-description.pdf, product/sources/design-example.pdf, AGENTS.md]
links: [pdr-0098-a2ui-v1-0-wire-genesis-v2, pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, pdr-0091-rehearsals-close-q79-q80-q87, pdr-0089-design-accepted-for-demo-after-019, p-ar-design-system-look, p-ar-design-system-motion, pdr-0087-design-system-fidelity-no-24px-minimum, pdr-0088-019-design-system-fidelity-ui-details-assistant-decided, p-ar-voice-recovery, p-fn-feature-garde-fou-reprise-016, p-ar-design-system, pdr-0075-013-design-ergonomics-details-assistant-decided, p-ar-llm-composer, pdr-0065-009-act3-interact-details-assistant-decided, p-fn-dataset-acts, pdr-0064-008-act2-transform-details-assistant-decided, p-ar-frontend-screen, pdr-0041-backend-in-this-repo-local-no-auth, pdr-0042-calendar-and-cut-order-validated, pdr-0043-light-spec-kit-sdd-template, p-conventions, p-sources, p-fn-vision, p-fn-requirements, p-fn-screen, p-ar-overview, p-rm-roadmap, p-rm-open-questions, pdr-0001-conference-demo-deliverable, pdr-0004-mvp-three-acts, pdr-0006-replay-fallback-must, pdr-0011-adopt-knowledge-adrs, pdr-0012-voice-provider-openai, pdr-0014-six-component-catalog, pdr-0015-app-held-canvas-layout, pdr-0016-validate-release-action, pdr-0017-source-hierarchy-sheet-over-mockups, pdr-0018-a2ui-v09-genui-0-10-4, pdr-0019-six-limit-applies-to-surfaces, pdr-0020-act1-four-surfaces, pdr-0021-mockup-data-not-corrected, pdr-0022-gherkin-steps-no-leading-digit, pdr-0023-example-guided-composition, pdr-0024-act2-android-only, pdr-0025-top-bar-speaker-and-ai-lines, pdr-0026-desktop-only-target, pdr-0027-talk-context-meetup-flutter-nantes, pdr-0028-linux-demo-machine, pdr-0029-local-docker-compose-hosting, pdr-0032-obs-video-fallback-a2ui-replay-act, pdr-0036-real-a2a-agents-produce-a2ui, pdr-0045-app-backend-channel-wss-recommended, pdr-0046-flutter-3-47-8-pinned, pdr-0047-go-and-tool-versions-pinned, pdr-0048-session-log-only-no-otel-signoz, pdr-0049-sheet-gherkin-scenarios-only, pdr-0050-gpt-live-client-delegation-recommended, pdr-0051-orb-level-from-sideband-rms-recommended, pdr-0052-one-gpt-live-session-per-act-recommended]
tags: [meta, readme, entree, carte]
---
# Genesis Canvas — documentation produit

**En bref.** Tout ce qui est **propre** à Genesis Canvas : ce que fait le produit, comment on y arrive, comment il est construit, et chaque décision prise. Les humains lisent cette page ; les agents IA partent de [`index.yaml`](index.yaml). Le savoir technique réutilisable vit dans [`knowledge/`](../knowledge/), cité par id (`[rt-barge-in]`).

## Le produit en 5 lignes

1. Une **app Flutter desktop** (Linux, [pdr-0028](decisions/pdr-0028-linux-demo-machine.md)) projetée pendant un talk de 45 min au Meetup Flutter Nantes le 2026-11-12 ([pdr-0027](decisions/pdr-0027-talk-context-meetup-flutter-nantes.md)) construit des écrans sous les yeux du public, à partir de la **voix** du speaker ([vision](functional/vision.md), fiche p1).
2. La voix déclenche un **orchestrateur** côté backend, qui délègue à des **agents A2A** ; ceux-ci, vrais serveurs A2A, renvoient de l'**UI déclarative A2UI**, rendue par **GenUI** avec un catalogue fermé ([overview](architecture/overview.md), [pdr-0036](decisions/pdr-0036-real-a2a-agents-produce-a2ui.md)). Tout tourne en local ([pdr-0029](decisions/pdr-0029-local-docker-compose-hosting.md)).
3. Cas d'usage : **Release Copilot**, la décision go/no-go d'une release mobile 3.4 face à la 3.3, sur des **données fictives figées** ([pdr-0003](decisions/pdr-0003-use-case-release-copilot.md), [pdr-0005](decisions/pdr-0005-frozen-fictional-dataset.md)).
4. La démo tient en **3 actes** (créer, transformer, interagir), plus un acte 4 de rejeu du flux A2UI ([pdr-0032](decisions/pdr-0032-obs-video-fallback-a2ui-replay-act.md)), sur un **écran unique en 6 zones** qui montre la fabrication ([pdr-0004](decisions/pdr-0004-mvp-three-acts.md), [écran](functional/screen.md)).
5. Message du talk : « L'agent ne génère pas du code, il génère de la donnée d'interface ; le développeur Flutter garde la main sur le rendu via son catalogue. » C'est un **livrable de conférence**, pas un produit de production ([pdr-0001](decisions/pdr-0001-conference-demo-deliverable.md)).

## Par où commencer

| Profil | Lire dans cet ordre |
|---|---|
| **Porteur** (relire, décider) | [questions ouvertes](roadmap/open-questions.md) → [maquettes (illustration) et différences](functional/mockups.md) → [décisions](decisions/index.yaml) → [roadmap](roadmap/roadmap.md) |
| **Dev Flutter** | [vision](functional/vision.md) → [écran](functional/screen.md) → [exigences](functional/requirements.md) et [scénarios](functional/features/) → [catalogue](functional/catalog.md) → [frontend](architecture/frontend.md) → [écran et catalogue livrés](architecture/frontend-screen.md) → [qualité](architecture/quality.md) |
| **Dev backend (Go)** | [vue d'ensemble](architecture/overview.md) → [backend](architecture/backend.md) → [agents et protocoles](architecture/agents-protocols.md) → [contrat de l'app-channel](architecture/app-channel-contract.md) → [sécurité](architecture/security.md) → [rejeu](architecture/replay.md) → [jeu de données](functional/dataset.md) |
| **Agent IA** | [`index.yaml`](index.yaml) (section `tasks`) → documents listés → leurs `links` sur un niveau ; skill `product-lookup` sous Claude Code ; procédure manuelle dans `AGENTS.md` § 1 bis |

## Carte des documents

| Zone | Documents | Répond à la question |
|---|---|---|
| [functional/](functional/index.yaml) | [vision](functional/vision.md), [personas et parcours](functional/personas-journey.md), [périmètre](functional/scope.md) | Pourquoi ce produit, pour qui, qu'est-ce qui est dedans ou dehors ? |
| | [exigences FR](functional/requirements.md), [NFR](functional/nfr.md), [règles RG](functional/business-rules.md), [scénarios Gherkin](functional/features/) | Que doit faire le produit, et comment le vérifie-t-on ? |
| | [écran](functional/screen.md), [catalogue](functional/catalog.md), [jeu de données](functional/dataset.md) et [actes 2 et 3](functional/dataset-acts.md), [maquettes](functional/mockups.md), [glossaire](functional/glossary.md) | À quoi ressemble-t-il, avec quels composants et quelles données ? |
| | [risques, plan B, DoD](functional/risks-acceptance.md) | Qu'est-ce qui peut rater sur scène, et quand est-ce « fini » ? |
| [architecture/](architecture/index.yaml) | [vue d'ensemble](architecture/overview.md), [frontend](architecture/frontend.md) et [écran livré](architecture/frontend-screen.md), [backend](architecture/backend.md), [agents et protocoles](architecture/agents-protocols.md), [contrat de l'app-channel](architecture/app-channel-contract.md) | Comment est-il construit, qui parle à qui ? |
| | [design system et Widgetbook](architecture/design-system.md), [stack](architecture/stack.md), [rejeu](architecture/replay.md), [sécurité](architecture/security.md), [qualité](architecture/quality.md), [scène](architecture/stage-runtime.md) | Avec quelles versions, comment tient-il sans réseau, comment le teste-t-on et le joue-t-on en salle ? |
| [roadmap/](roadmap/index.yaml) | [roadmap](roadmap/roadmap.md), [backlog](roadmap/backlog.md), [spikes](roadmap/spikes.md), [questions ouvertes](roadmap/open-questions.md), [au-delà](roadmap/beyond.md), [plan backend de production](roadmap/backend-production-plan.md) | Dans quel ordre le construire, que reste-t-il à décider, que faire après le talk ? |
| [decisions/](decisions/index.yaml) | `pdr-0001` … `pdr-0075`, ADR hérités de `knowledge/` | Qu'a-t-on décidé, pourquoi, qui l'a décidé ? |
| méta | [conventions](_conventions.md), [sources](sources/README.md), [`index.yaml`](index.yaml) | Comment écrire ici, d'où viennent les faits ? |

## État au 2026-10-31

| Élément | État |
|---|---|
| Jalon | **UI validée pour la démo par le porteur après essai en direct, pas de 020 (pdr-0089, 2026-11-03)** ; **019 livrée par la boucle, en attente de publication : fidélité au design system (structure des composants, échelle de texte sans minimum de 24 px, animations ; pdr-0087, pdr-0088 ; NFR-05 suspendue ; question Q-94 ouverte)** ; **018 livrée par la boucle, en attente de publication (barre de rejeu toujours atteignable, pdr-0085, pdr-0086 ; Q-93 ouverte)** ; **017 livrée par la boucle, en attente de publication : application du design system du 2026-11-02, UI seulement (pdr-0083, pdr-0084 ; question Q-92 ouverte)** ; **J0 Cadrage et docs** en relecture par le porteur ; calendrier daté validé (pdr-0042) : J1 29/10 → J7 9/11, gel 10-11/11, talk 12/11 ([roadmap](roadmap/roadmap.md)) ; développement par la boucle autonome (`tools/loop/`, fonctionnalités dans `specs/NNN-*`, [pdr-0043](decisions/pdr-0043-light-spec-kit-sdd-template.md)) ; **J2 livré (003, 004, 005) et J3 livré côté dépôt : 006 (backend de l'acte 1) et 007 (app Flutter : catalogue `genesis` fermé et validé côté client, rail, panneau du protocole, étagère, remise à vide), terminées le 2026-10-30** ; **J4 livré côté dépôt : 008 (acte 2 « Transformer » : mutation par `updateDataModel` seul, comparaison 3.3, correction de plateforme, canevas partagé entre sessions), terminée le 2026-10-30** ; **J5 livré côté dépôt : 009 (acte 3 « Interagir » : Barre d'actions en cinquième surface, `POST /canvas/actions`, agent Livraison, « Bloquée » / « Validée », voix après `completed`), terminée le 2026-10-30** ; **J6 livré côté dépôt : 010 (acte 4, rejeu, FR-09), terminée le 2026-10-30** ; **011 (interaction vocale et corrections de l'essai au micro : « Stop » vocal, coupure du son, orbe « Interrompue », mémoire de focus, indicateur d'acte automatique, retour au clic) terminée le 2026-10-30** ; **012 (compositeur LLM derrière une passerelle interne avec repli déterministe, puis CrashList réel de bout en bout) terminée le 2026-10-31** ([p-ar-llm-composer](architecture/llm-composer.md)) ; **013 (design et ergonomie : rail horizontal de 96 px, cellules lisibles, apparition animée, tokens et catalogue Widgetbook) terminée le 2026-10-31** ([p-ar-design-system](architecture/design-system.md), [pdr-0075](decisions/pdr-0075-013-design-ergonomics-details-assistant-decided.md)) ; **014 (faire taire, micro coupé, correction en vol), 015 (couper la parole sans mot d'arrêt, liaison animée de délégation) et 016 (consigne de silence des instructions vocales, reprise « pouvez-vous répéter ? » d'une demande mal comprise ; [p-ar-voice-recovery](architecture/voice-recovery.md), [pdr-0082](decisions/pdr-0082-016-voice-guard-and-repeat-request.md)) terminées le 2026-10-31** ; prochaine étape : le reste de J7 en répétition avec le porteur (durcissement ; mesure des 60 i/s ; confirmer que la consigne de silence tient avec une voix réelle dans la pièce, Q-89 suivi et Q-90). La coupure du son sous Linux n'a pas été vérifiée (Q-79). L'essai réel de bout en bout avec micro reste à faire en répétition |
| Sources | fiche produit validée + 3 maquettes (illustration) + design system du 2026-11-02 (source de l'UI seulement, pdr-0083) ([sources](sources/README.md)) |
| Talk | 45 min, Meetup Flutter Nantes, **2026-11-12**, enregistré ; logistique et supports gérés par le porteur ([pdr-0027](decisions/pdr-0027-talk-context-meetup-flutter-nantes.md)) |
| Spikes | SP-00 Widgetbook 4 fait ; J1 réduit (29-30/10) fait : SP-10, SP-01, SP-03, SP-02 réduit ; SP-04 à SP-07 absorbés dans les jalons ; SP-09 sans objet ([spikes](roadmap/spikes.md)) |
| Décisions | 88 PDR : 86 acceptées (dont 9 décisions contraintes : pdr-0018 à pdr-0026), 2 remplacées (pdr-0002 → pdr-0028, pdr-0006 → pdr-0032), aucune proposée ; 8 ADR hérités ([index](decisions/index.yaml)) |
| Questions | 94 au registre : 89 closes (81 tranchées dont Q-92 et Q-94 → pdr-0089 après essai en direct du porteur le 2026-11-03 dont Q-73 résolue par 008, Q-83 par 013, Q-77 et Q-85 livrées par 015, 2 conformes dont Q-78 observée à la répétition du 2026-10-31, 3 sans objet, 3 gérées par le porteur), 5 ouvertes avant J7 et non bloquantes (Q-91 retranchée → pdr-0087 après pdr-0083 D4 ; Q-92 mise en page et rendu après 017, ses points (b à e) acceptés par pdr-0089, son point (a) tranché par pdr-0085 et livré par 018 ; Q-93 panneau du protocole déplié (018) ; Q-90 frontière bruit / demande pour 016 ; Q-79, Q-80 et Q-87 closes le 2026-11-11 sur constat du porteur en répétition (pdr-0091, sans compte rendu versé au dépôt) ; Q-88 et Q-89 tranchées par pdr-0081) ; 22 écarts entre sources, dont E1, E2, E3, E4, E7, E8, E9, E10, E12, E13, E14, E17, E11, E15, E16, E19, E20, E21 et E22 tranchés (21 fiche ↔ maquettes, 1 fiche ↔ ADR hérités) ([registre](roadmap/open-questions.md)) |

## Décisions clés

Liste complète et résumés : [`decisions/index.yaml`](decisions/index.yaml). Les plus structurantes : démo de conférence ([pdr-0001](decisions/pdr-0001-conference-demo-deliverable.md)), Flutter desktop Linux ([pdr-0028](decisions/pdr-0028-linux-demo-machine.md)), 3 actes ([pdr-0004](decisions/pdr-0004-mvp-three-acts.md)), rejeu A2UI en acte 4 et secours vidéo géré par le porteur ([pdr-0032](decisions/pdr-0032-obs-video-fallback-a2ui-replay-act.md)), hébergement local ([pdr-0029](decisions/pdr-0029-local-docker-compose-hosting.md)), agents A2A réels ([pdr-0036](decisions/pdr-0036-real-a2a-agents-produce-a2ui.md)), voix gpt-live-1 ([pdr-0012](decisions/pdr-0012-voice-provider-openai.md)), catalogue fermé et thème de scène ([pdr-0007](decisions/pdr-0007-closed-catalog-stage-theme.md)), versions figées ([pdr-0010](decisions/pdr-0010-pinned-experimental-versions.md)), rendu A2UI par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 depuis 022 ([pdr-0096](decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md), qui remplace pdr-0018 et genui 0.10.4 pour les paquets), fil A2UI v1.0 et catalogue `genesis/v2` depuis 024, journaux v0.9 encore rejouables ([pdr-0098](decisions/pdr-0098-a2ui-v1-0-wire-genesis-v2.md), qui remplace pdr-0096 D1 et D6), fiche produit = référence, maquettes = illustration ([pdr-0017](decisions/pdr-0017-source-hierarchy-sheet-over-mockups.md)), application des ADR génériques — orchestrateur backend en Go, Bloc, TDD/BDD ([pdr-0011](decisions/pdr-0011-adopt-knowledge-adrs.md)).

## Questions ouvertes majeures

Règle en vigueur ([pdr-0017](decisions/pdr-0017-source-hierarchy-sheet-over-mockups.md), remplace « tout laisser ouvert ») : la fiche produit fait foi, les maquettes n'illustrent que la vision et ne comptent pas pour le technique. Les questions à réponse unique imposée par les faits sont des **décisions contraintes**, tranchées par l'assistant et signalées au porteur ([_conventions.md](_conventions.md) § 5).

| Question | Pourquoi elle compte |
|---|---|
| Q-01, Q-02, Q-29, Q-60, Q-62 tranchées par le porteur (pdr-0013 à pdr-0016) ; décisions contraintes : Q-03 (pdr-0018, A2UI v0.9), Q-04 (pdr-0019, limite = surfaces), Q-28 (pdr-0020, acte 1 = 4 surfaces), Q-33 (pdr-0021), Q-34 (pdr-0022, steps sans chiffre), Q-38 (pdr-0023, composition guidée par exemples), Q-58 (pdr-0024, acte 2 Android seul), Q-59 (pdr-0025, répliques speaker + IA), Q-64 (pdr-0026, desktop seul) | Fixaient le contenu des actes 1 à 3 |
| Réponses du porteur du 2026-10-29 : Q-05, Q-06, Q-07, Q-08, Q-10, Q-11, Q-12, Q-13, Q-15, Q-16, Q-18, Q-19, Q-23, Q-26, Q-36, Q-37, Q-54, Q-56, Q-61 (pdr-0012 acceptée, pdr-0027 à pdr-0040) ; Q-45, Q-50, Q-51 sans objet ; Q-14, Q-24, Q-57 gérées par le porteur | Fixent le calendrier, la plateforme, l'hébergement et le backend |
| Q-17, Q-20, Q-21, Q-22, Q-30, Q-31, Q-32, Q-35, Q-44, Q-49, Q-52, Q-69, Q-70, Q-71, Q-72 tranchées par le porteur le 2026-10-30 (pdr-0053 à pdr-0061) ; règle permanente fiche/maquette (pdr-0062) | Débloquent J3 (007) à J6 |
| SP-10 — genui sous Linux : ✅ confirmé le 2026-10-29 | Plus de risque plateforme connu ([pdr-0028](decisions/pdr-0028-linux-demo-machine.md)) |
| Q-25, Q-39, Q-46, Q-55, Q-63 tranchées par le porteur le 2026-10-29 (pdr-0046, pdr-0045, pdr-0047, pdr-0048, pdr-0049) | Fixent les versions, le canal app ↔ backend, l'observabilité et la couverture Gherkin |
| Q-79 (coupure de piste sous Linux, SP-11), Q-80 (horloges, NFR-02, chevauchement) et Q-87 (correction en vol) tranchées le 2026-11-11 sur constat du porteur en répétition ([pdr-0091](decisions/pdr-0091-rehearsals-close-q79-q80-q87.md)) ; Q-88 (rail en rejeu : état réel documenté) et Q-89 (voix parasite : l'IA l'ignore ; moyen livré par 016, tenue de la consigne à confirmer en répétition) tranchées par le porteur ([pdr-0081](decisions/pdr-0081-rail-in-replay-and-ignore-stray-speech.md)) ; Q-77 et Q-85 (couper la parole sans mot d'arrêt, liaison animée) sont tranchées par le porteur (pdr-0077) et livrées par 015 ([registre](roadmap/open-questions.md)) | Q-80 conditionne le réglage du chevauchement de parole (FR-13, FR-18, S-05) |
| Q-43, Q-47, Q-53 tranchées par le porteur le 2026-10-29 (pdr-0051, pdr-0050, pdr-0052) ; Q-67 — délai d'arrêt de la voix après interruption (avant J7) ; Q-68 — plafond de durée par session GPT-Live (avant J7) | Fixent l'orbe, la délégation GPT-Live et les sessions ; Q-67 conditionne FR-13 |

## Contribuer

| Besoin | Outil |
|---|---|
| Lire avant d'agir | skill `product-lookup` (avec `kb-lookup` pour les faits techniques) |
| Ajouter ou corriger un document, une exigence, une question | skill `product-curate` |
| Proposer, accepter, remplacer une décision | skill `product-decide` → `decisions/pdr-NNNN-*.md` |
| Mise à jour transverse (plusieurs zones) | agent `product-steward` |
| Contrôler | `python3 -I product/_tools/product_lint.py` (0 erreur exigée) |

Règles d'écriture : [`_conventions.md`](_conventions.md). L'assistant recommande, le porteur décide.

## Frontière `knowledge/` ↔ `product/`

| `knowledge/` | `product/` |
|---|---|
| Savoir **réutilisable** sur d'autres projets : faits vérifiés et datés, patterns, ADR technologiques génériques (`adr-*`) | Ce qui est **propre à Genesis Canvas** : fonctionnel, roadmap, architecture du produit, décisions produit (`pdr-*`) |
| Ex. : « GPT-Live n'émet pas d'événement d'interruption » `[rt-barge-in]` | Ex. : « l'orbe passe par l'état Interrompue » (RG-17) et la question de sa détection (Q-40) |
| Skills `kb-lookup`, `kb-curate` | Skills `product-lookup`, `product-curate`, `product-decide` |
