---
id: p-fn-nfr
title: Exigences non fonctionnelles NFR-01 à NFR-12
area: functional
status: validated
updated: 2026-12-04
sources: [specs/022-genui-to-a2ui-packages/status.md, specs/014-j7-silence-micro-correction/status.md, specs/013-design-ergonomie/status.md, product/sources/product-description.pdf#p6, product/sources/product-description.pdf#p7]
links: [pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6, genui-migration-to-a2ui-packages, pdr-0045-app-backend-channel-wss-recommended, pdr-0087-design-system-fidelity-no-24px-minimum, pdr-0088-019-design-system-fidelity-ui-details-assistant-decided, p-ar-design-system-look, pdr-0076-014-silence-mic-correction-assistant-decided, p-fn-feature-silence-micro-correction-014, pdr-0075-013-design-ergonomics-details-assistant-decided, pdr-0072-design-ergonomics-013, p-fn-feature-design-ergonomics-013, p-ar-llm-composer, p-ar-voice-interruption, ux-genui-streaming-loading, ux-desktop-shortcuts, genui-overview, p-fn-requirements, p-fn-business-rules, p-fn-risks-acceptance, p-ar-quality, p-ar-security, pdr-0005-frozen-fictional-dataset, pdr-0010-pinned-experimental-versions, pdr-0012-voice-provider-openai, rt-latency, ma-filler-acknowledgements, ds-a11y-wcag-contrast, perf-profile-mode-devtools, rt-ephemeral-keys, pdr-0019-six-limit-applies-to-surfaces, pdr-0030-llm-budget-20-eur, pdr-0031-github-actions-ci-linux, pdr-0032-obs-video-fallback-a2ui-replay-act, pdr-0033-optional-shortcuts-mouse-first, pdr-0038-latency-measured-on-app-clock, pdr-0029-local-docker-compose-hosting]
tags: [nfr, latence, lisibilite, resilience, securite]
---
# Exigences non fonctionnelles (NFR-01 à NFR-12)

**En bref.** 12 exigences reprises de la fiche (§ 5, p. 6-7). Les seuils sont des **cibles de conception à valider en répétition, pas des mesures**. La façon de les mesurer est détaillée dans [p-ar-quality](../architecture/quality.md).

## Tableau

| ID | Catégorie | Exigence (fiche) | Mesure (fiche) | Repères knowledge |
|---|---|---|---|---|
| NFR-01 | Latence voix | Réponse vocale perçue en moins de 1 s après la fin de la phrase | Chronométré sur 10 répétitions, p90 | [rt-latency] |
| NFR-02 | Latence UI | Premier squelette affiché en moins de 1,5 s après la fin de la phrase | Horodatage du journal A2UI ; ⚠️ depuis 011, la prise de la demande attend jusqu'à `REQUEST_WINDOW_SETTLE` (300 ms) : à remesurer (Q-80) ; **012** : le modèle de composition (p50 1,79 s) ne tient pas ce seuil seul, le squelette part avant l'appel (Q-82, [p-ar-llm-composer](../architecture/llm-composer.md)) | [ux-genui-streaming-loading] |
| NFR-03 | Latence UI | Acte 1 complet en moins de 8 s | Horodatage du journal A2UI | — |
| NFR-04 | Fluidité | 60 images/s pendant les animations d'apparition | Flutter DevTools, onglet Performance | [perf-profile-mode-devtools] |
| NFR-05 | Lisibilité | **Suspendue le 2026-11-03 ([pdr-0087](../decisions/pdr-0087-design-system-fidelity-no-24px-minimum.md))** : ~~texte d'au moins 24 px~~ (tailles du design system) ; contraste WCAG AA maintenu ; à observer en répétition : lisibilité au fond de la salle, la rétablir si elle pose problème | Test sur vidéoprojecteur réel | [ds-a11y-wcag-contrast] |
| NFR-06 | Lisibilité | Au maximum 6 surfaces visibles en même temps | Revue visuelle | — |
| NFR-07 | Résilience | ~~Bascule en mode secours en moins de 2 s, sans redémarrer l'app~~ — **retirée par pdr-0032** | ~~Répétition avec Wi-Fi coupé~~ | — |
| NFR-08 | Déterminisme | Données fictives figées ; seule la composition de l'UI varie | Snapshot des réponses d'agents | — |
| NFR-09 | Sécurité | Aucune clé OpenAI dans l'app ; jeton éphémère fourni par le backend | Revue de code | [rt-ephemeral-keys] |
| NFR-10 | Reproductibilité | Versions Flutter et des paquets de rendu A2UI figées (pubspec.lock committé) : `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0 depuis 022 ([pdr-0096](../decisions/pdr-0096-a2ui-v09-a2ui-core-0-10-a2ui-flutter-0-6.md)). Fiche : « Flutter, genui et genui_a2a » ; `genui` remplacé par 022, `genui_a2a` hors stack ([pdr-0045](../decisions/pdr-0045-app-backend-channel-wss-recommended.md)) | Build propre sur machine vierge | [genui-overview], [genui-migration-to-a2ui-packages] |
| NFR-11 | Coût | Coût d'une répétition complète connu et plafonné | Tableau de bord d'usage OpenAI | — |
| NFR-12 | Accessibilité scène | Toutes les actions critiques ont un raccourci clavier — **assoupli par pdr-0033** | Checklist de répétition | [ux-desktop-shortcuts] |

## Précisions du porteur (2026-10-29)

Le texte de la fiche ci-dessus est inchangé ; ces lignes le précisent.

| NFR | Précision porteur | Décision |
|---|---|---|
| NFR-01..NFR-03 | Chronos pris sur l'horloge de l'app | [pdr-0038](../decisions/pdr-0038-latency-measured-on-app-clock.md) |
| NFR-07 | Retirée : le secours est une vidéo OBS gérée par le porteur | [pdr-0032](../decisions/pdr-0032-obs-video-fallback-a2ui-replay-act.md) |
| NFR-10 | Conservée ; build Linux propre prouvé par la CI GitHub Actions | [pdr-0031](../decisions/pdr-0031-github-actions-ci-linux.md) |
| NFR-11 | Précision porteur : budget total de **20 €** pour l'ensemble des modèles ; plafond par session et par répétition : proposition de l'assistant, après la 1re mesure | [pdr-0030](../decisions/pdr-0030-llm-budget-20-eur.md) |
| NFR-12 | Toute action critique est faisable à la souris ; raccourci ajouté s'il ne pose pas de problème | [pdr-0033](../decisions/pdr-0033-optional-shortcuts-mouse-first.md) |

## État de mesure après 013 (2026-10-31)

Détails d'interface tranchés par la boucle sous pdr-0062 ([pdr-0075](../decisions/pdr-0075-013-design-ergonomics-details-assistant-decided.md), contestables) ; protocole : [p-ar-quality](../architecture/quality.md) § 013.

| NFR | Acquis | Reste |
|---|---|---|
| NFR-04 | périmètre de reconstruction et de peinture prouvé par test (l'arrivée d'une surface ne reconstruit ni ne repeint ses voisines ; fondus de 200 ms et de 150 ms, durée nulle sous `disableAnimations`) ; scénarios D-06 et D-07 ([p-fn-feature-design-ergonomics-013](features/design-ergonomie-013.feature)) | les **60 i/s eux-mêmes** : DevTools au profil `--profile` sur la machine de démo, en répétition (J7) |
| NFR-05 | (suspendue, pdr-0087 : plus de seuil de 24 px) contraste AA vérifiés par tests et par les captures 1920×1080 ; cibles ≥ 48 px sous Linux ; aucun libellé de checklist ni d'avis tronqué (Q-83 → pdr-0075 D2) | mesure sur **vidéoprojecteur réel** et fond de salle : J7, porteur |

## NFR-12 après 014 (2026-10-31)

Détails tranchés par la boucle sous pdr-0062 ([pdr-0076](../decisions/pdr-0076-014-silence-mic-correction-assistant-decided.md) D2, D5, contestables) ; scénarios S-09, M-01 ([p-fn-feature-silence-micro-correction-014](features/silence-micro-correction-014.feature)).

| Acquis | Reste |
|---|---|
| Actions critiques de la régie à la souris : « Couper le micro » / « Rétablir le micro », « Faire taire », indicateur d'acte, « Remettre à vide » (cibles ≥ 48 px ; libellés à 24 px en 013, à la taille du design system depuis 019) ; raccourcis facultatifs `M` et `Échap` (`Focus(autofocus)` + `Shortcuts`), sans effet hors session, jamais `Espace` (il activerait le bouton focalisé, [ux-desktop-shortcuts]) | checklist de répétition : `M` et `Échap` répondent-ils sans clic préalable et après un clic sur un bouton ? (conflit de focus non observé sur la machine de démo) |

## Décisions liées

| NFR | Décision produit |
|---|---|
| NFR-08 | [pdr-0005-frozen-fictional-dataset](../decisions/pdr-0005-frozen-fictional-dataset.md) |
| NFR-07 | [pdr-0006-replay-fallback-must](../decisions/pdr-0006-replay-fallback-must.md), remplacée par [pdr-0032](../decisions/pdr-0032-obs-video-fallback-a2ui-replay-act.md) (NFR-07 retirée) |
| NFR-10 | [pdr-0010-pinned-experimental-versions](../decisions/pdr-0010-pinned-experimental-versions.md), [pdr-0031](../decisions/pdr-0031-github-actions-ci-linux.md) |
| NFR-09, NFR-11 | [pdr-0012-voice-provider-openai](../decisions/pdr-0012-voice-provider-openai.md) (acceptée) ; NFR-11 : [pdr-0030](../decisions/pdr-0030-llm-budget-20-eur.md) ; NFR-09 : [pdr-0029](../decisions/pdr-0029-local-docker-compose-hosting.md) |
| NFR-12 | [pdr-0033](../decisions/pdr-0033-optional-shortcuts-mouse-first.md) ; 014 : [pdr-0076](../decisions/pdr-0076-014-silence-mic-correction-assistant-decided.md) D2 |
| NFR-01..NFR-03 | [pdr-0038](../decisions/pdr-0038-latency-measured-on-app-clock.md) |
| NFR-05 | [pdr-0007-closed-catalog-stage-theme](../decisions/pdr-0007-closed-catalog-stage-theme.md) (thème de scène) ; 013 : [pdr-0072](../decisions/pdr-0072-design-ergonomics-013.md), [pdr-0075](../decisions/pdr-0075-013-design-ergonomics-details-assistant-decided.md) ; **suspendue** (plus de seuil de 24 px) : [pdr-0087](../decisions/pdr-0087-design-system-fidelity-no-24px-minimum.md), mise en œuvre et règle `ink-faint` : [pdr-0088](../decisions/pdr-0088-019-design-system-fidelity-ui-details-assistant-decided.md) F12, [p-ar-design-system-look](../architecture/design-system-look.md) |
| NFR-04 | 013 : [pdr-0072](../decisions/pdr-0072-design-ergonomics-013.md), [pdr-0075](../decisions/pdr-0075-013-design-ergonomics-details-assistant-decided.md) D3 |

✅ **Confirmé le 2026-10-29.** NFR-09 (« aucune clé OpenAI ») et NFR-11 (« tableau de bord d'usage OpenAI ») supposaient OpenAI : le porteur a accepté `gpt-live-1` ([pdr-0012](../decisions/pdr-0012-voice-provider-openai.md), Q-11). Quel que soit le fournisseur, la règle générale reste : aucune clé longue durée côté client.

## Point délicat : NFR-01 contre NFR-02/03 (fiche § 5)

La voix répond vite (< 1 s), mais la chaîne orchestrateur → agents → A2UI prend plusieurs secondes. **L'assistant doit donc parler pendant que les surfaces se construisent** (« je lance l'analyse des crashs... »), pour que l'attente devienne du spectacle.

Traduction en règle : RG-04 ([p-fn-business-rules](business-rules.md)). Repères techniques : [ma-filler-acknowledgements] (accusés de réception sans mentir), [rt-latency].

## Lien avec la Definition of Done

La DoD ([p-fn-risks-acceptance](risks-acceptance.md)) exige que NFR-01 à NFR-03 soient tenus **au p90 sur 10 répétitions** consécutives, et que la bascule en secours (NFR-07) soit testée Wi-Fi coupé. Ce dernier critère (D4) est retiré avec NFR-07 (pdr-0032).

## Écart

NFR-06 porte sur les **surfaces** visibles. Le « n / 6 utilisés » de l'étagère des maquettes (composants du catalogue) est sans portée : E4 · Q-04 tranché par [pdr-0019](../decisions/pdr-0019-six-limit-applies-to-surfaces.md) ([p-fn-mockups](mockups.md)).
