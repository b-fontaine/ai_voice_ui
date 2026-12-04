---
id: ux-genui-streaming-loading
title: Streaming et états de chargement des surfaces générées
tags: [genui, a2ui, a2ui_flutter, a2ui_agent, streaming, loading-states, ux]
status: verified
updated: 2026-12-04
sources: [https://a2ui.org/specification/v0.9.1-a2ui/, https://a2ui.org/concepts/data-flow/, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_agent/versions/0.6.0, https://pub.dev/api/packages/genui, https://cloudscape.design/patterns/genai/genai-loading-states/, https://cloudscape.design/patterns/genai/response-regeneration/]
links: [genui-a2ui-messages, genui-data-model, genui-migration-to-a2ui-packages, genui-prompt-builder, ux-genui-errors-validation, ux-voice-multimodal, rt-barge-in]
---
# Montrer l'UI qui se construit plutôt qu'un spinner

A2UI est diffusé en JSONL avec un rendu progressif : l'utilisateur voit l'interface se construire au lieu d'attendre derrière un spinner.

## Ce que permet le protocole (A2UI v0.9.1)
- Les composants arrivent en **liste plate** (liste d'adjacence liée par id), avec exactement un composant `root`.
- Le rendu peut commencer **dès que `root` est défini**. Les mises à jour reçues avant `root` sont mises en tampon.
- `updateComponents` ajoute ou met à jour des composants de façon incrémentale.
- Préférer des mises à jour **granulaires** du data model (`/user/name` plutôt que `/`).
- Côté Flutter, `a2ui_agent` 0.6.0 lit la réponse du modèle au fil de l'eau (`StreamedAnswer` : texte joint en parts, surfaces appliquées à un `MessageProcessor`) ; `A2uiSurface` (`a2ui_flutter` 0.6.0) ne rend rien tant que `root` n'est pas arrivé, ni à la place d'un enfant pas encore reçu ([[genui-prompt-builder]]). `genui` (`A2uiTransportAdapter`, `SurfaceController`) est arrêté : [[genui-migration-to-a2ui-packages]].

Lignes Flutter relues le 2026-12-04 (code des paquets) ; protocole a2ui.org et patterns Cloudscape : relevé du 2026-10-27, non vérifié le 2026-12-04.

## Pattern de chargement (Cloudscape)
- **2 étapes :** *processing* (prompt envoyé, aucune sortie) puis *generation* (la sortie arrive, le traitement continue).
- Tout indicateur est accompagné d'un **texte visible** décrivant l'état.
- **Moins d'une seconde :** pas d'état de chargement (scintillement). Si le streaming démarre presque tout de suite, streamer directement.
- Streaming réservé au **texte** et au code inline. Tableaux et blocs de code : **barre de chargement**.
- Libellés : « Generating » pour un contenu nouveau, « Loading » / « Fetching » pour un contenu existant. Pas de ponctuation finale.
- Pendant la génération, le bouton d'envoi devient **Stop**. Après l'arrêt, **Regenerate** est disponible tout de suite. Regenerate remplace la réponse et **supprime les messages qui la suivaient**.

## Application à une app voix + GenUI (opinion)
- Composant DS de chargement à deux états (traitement / génération) avec libellé localisé, réutilisé par toutes les surfaces.
- Un composant structuré (tableau, formulaire) n'apparaît qu'une fois complet ; un skeleton du DS occupe sa place en attendant.
- État de chargement porté par un Bloc dédié, alimenté par le flux de la réponse via `emit.forEach` ; un squelette du DS est peint **autour** d'`A2uiSurface`, à partir de cet état.
- En voix, Stop équivaut au barge-in ([[rt-barge-in]]).

## ⚠️ Pièges
- `a2ui_flutter` 0.6.0 n'a **aucune API d'état de chargement** (code de `lib/` relu le 2026-12-04) : l'état vient de l'app, pas de la surface.
- Le batching (~16 ms) et le diffing de a2ui.org n'ont été que résumés : ne pas s'en servir comme garantie.
