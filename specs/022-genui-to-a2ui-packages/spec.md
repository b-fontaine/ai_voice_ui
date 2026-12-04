# 022 — Moteur de rendu : `genui` remplacé par `a2ui_core` + `a2ui_flutter`, fil v0.9 inchangé

> **En bref.** L'app rend les mêmes écrans, avec les mêmes messages A2UI v0.9 venus du même backend, mais par les paquets officiels `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0. `genui`, arrêté sur pub.dev, quitte le dépôt. Le backend Go n'est pas touché.

- **Jalon** : après le talk ([pdr-0092](../../product/decisions/pdr-0092-post-talk-update-scope-and-order.md), décision 1, premier temps)
- **Exigences visées** : inchangées — FR et RG du rendu, de la validation côté client et du rejeu (`product/functional/requirements.md`), NFR-10
- **Décisions applicables** : pdr-0092 ; pdr-0018 (A2UI v0.9 **conservé**, `genui` 0.10.4 **remplacé**) ; pdr-0010 ; pdr-0007 et pdr-0014 (catalogue fermé de 6 composants) ; pdr-0053 (validation côté client) ; pdr-0055 (`catalogId`) ; pdr-0056 (surface partielle retirée) ; pdr-0057 (`getIt` à la racine seulement) ; pdr-0066 (rejeu)
- **Hors périmètre** : A2UI v1.0 (024) ; le backend Go ; `a2ui_agent` (l'app ne parle à aucun modèle, pdr-0036) ; `spikes/sp03-a2a` (daté, sur `genui_a2a`, laissé tel quel) ; tout changement visuel ou d'UX

## Sources
- Guide officiel : dépôt `a2ui-project/a2ui`, `.agents/skills/a2ui-migration/SKILL.md` et `references/dart_genui_to_1_0.md` (tableau des correspondances, recettes, changements de comportement). À lire en entier à l'étape Définir.
- Changelogs `dart/a2ui_core/CHANGELOG.md` et `dart/a2ui_flutter/CHANGELOG.md`, de 0.1.1 à 0.10.0 et de 0.1.0 à 0.6.0.
- PR #9 du dépôt (`git fetch origin pull/9/head:pr-9-a2ui`, puis `git diff main...pr-9-a2ui`) : migration générée vers `a2ui_core` 0.6.0 / `a2ui_flutter` 0.2.0. **Référence de lecture seulement** : ne pas la fusionner ni la cherry-picker (versions dépassées, PDR en conflit de numéro). Elle montre où le code change et quatre pièges hors guide.
- Relevé : [`../020-post-talk-knowledge-refresh/research.md`](../020-post-talk-knowledge-refresh/research.md) § 1 et 7 ; notes `knowledge/genui/` mises à jour par 020.

## Surface touchée (relevé du 2026-12-04)
- 42 fichiers importent `package:genui/genui.dart`, 30 importent `package:a2ui_core/a2ui_core.dart` : `packages/features/canvas` (12 lib, 19 tests), `apps/genesis_canvas` (3 lib, 16 tests d'acceptation), `apps/genesis_widgetbook`, `packages/entities/session`, `packages/shared/core`, tests de `replay` et `voice_session`.
- Points d'entrée : `A2uiDecoder` et `A2uiReplaySource` (`shared/core`), `A2uiGate`, `CanvasBloc`, `CanvasBoard`, `genesisCatalog()` et les 6 composants (`features/canvas`), `GenesisMessageValidator` (`entities/catalog`), `GenesisCanvasPage` et `EngineErrorWatcher` (`apps/genesis_canvas`), `GenesisSurfaceHost` (Widgetbook).
- Comme `genui` 0.10.4 exige `a2ui_core ^0.1.0`, tous les membres du workspace montent dans le même commit de dépendances.

## Comportements à préserver, à prouver par test
Chacun de ces points est un changement de comportement des nouveaux paquets ; il lui faut un test qui échoue avant et passe après.

1. **Version stricte.** `a2ui_core` 0.10.0 lit aussi `"v0.9.1"` et `"1.0"`. Tant que 024 n'est pas faite, l'app refuse tout message dont `version` n'est pas exactement `"v0.9"` (pdr-0018) : vérification dans `A2uiDecoder` avant `fromJson`.
2. **Champs inconnus.** `AgentToRendererMessage.fromJson` refuse les champs inconnus : un tel message est rejeté proprement (panneau du protocole, pas d'exception), comme un message invalide aujourd'hui.
3. **Second `createSurface`** sur une surface existante : refusé (`INTEGRITY_ERROR`). Vérifier le rejeu (« Recommencer »), la remise à vide (`POST /canvas/reset`) et l'acte 2 (mutation sur place, sans recréation).
4. **Composant absent ou inconnu : rien n'est rendu**, sans indicateur. L'état neutre, le squelette et `NoDataCell` du produit restent ceux de l'app (pdr-0007) ; une cellule ne doit jamais rester vide sans explication à cause du moteur.
5. **Erreurs du moteur** : elles arrivent par les écouteurs d'erreur du modèle ; `EngineErrorWatcher` les écoute et les journalise.
6. **Liaison de données** : la propriété `data` des composants `genesis` garde son schéma (objet avec `path`) et rend l'objet du data model ; `DataModel.set` copie désormais les valeurs (le journal de rejeu redécode depuis le brut).
7. **`updateComponents` avec `components: []`** : refusé par le schéma (`minItems: 1`) ; corriger les fixtures qui en envoient, vérifier que le backend n'en émet pas.
8. **Plugins Linux** : `audioplayers_linux` et `url_launcher_linux` quittent le registre ; `app-smoke.sh` et le build Docker ou CI n'en dépendent plus.

## Architecture
- Le moteur reste une dépendance du slice `features/canvas` et de `shared/core` ; aucun type `a2ui_*` ne fuit dans les states de Bloc sérialisables ni dans les slices qui n'en ont pas besoin ([bloc-no-non-serializable-state], règles d'import FSD).
- `MessageProcessor` est construit à la racine de composition et injecté par constructeur (pdr-0057), comme le `SurfaceController` aujourd'hui.
- Si 020 conclut qu'un adaptateur maison autour du moteur reste recommandé, l'appliquer ici ; sinon le dire dans `plan.md`.
- Versions figées exactement, sans `^` (pdr-0010) : `a2ui_core: 0.10.0`, `a2ui_flutter: 0.6.0`. Si une version plus récente existe au moment de Définir, la prendre seulement si elle n'exige pas `material_ui` ; sinon rester sur 0.6.0 et le noter.

## Scénarios (Gherkin)
- Les scénarios existants ne changent pas de texte : `voice-screen-generation.feature`, `replay-bar-018.feature`, `llm-composer-012.feature`, `design-*.feature` et la suite `apps/genesis_canvas/test/acceptance/` (137 verts). Seuls les *steps* qui manipulent le moteur changent.
- Scénarios nouveaux, à ajouter d'abord dans `product/functional/features/` (`product-curate`) : message de version `"1.0"` refusé et visible au panneau du protocole (point 1) ; message à champ inconnu refusé (point 2).

## Critères d'acceptation
- [ ] `grep -r "package:genui" apps packages testing` : aucun résultat ; `genui` absent de tous les `pubspec.yaml` et du lock
- [ ] Suite d'acceptation existante verte, sans scénario retiré ni affaibli ; deux scénarios nouveaux verts
- [ ] Un test par point 1 à 7 ci-dessus
- [ ] Rejeu d'un journal enregistré **avant** la migration : identique (capture `app-smoke.sh act1-replay` et `act2-replay` comparée à celle de `main`)
- [ ] Widgetbook : les stories des 6 composants et des surfaces rejouées s'affichent
- [ ] `tools/loop/gate.sh --full` vert sur arbre propre ; revue d'architecte CONFORME
- [ ] PDR qui remplace pdr-0018 pour les paquets (A2UI v0.9 conservé) ; `product/architecture/` (stack, frontend, frontend-screen, replay, overview, security) à jour ; note `knowledge/` des pièges rencontrés

## Questions ouvertes
- Fermeture de la PR #9 et réponse à l'équipe A2UI : au porteur (action publique sur GitHub). La boucle ne commente ni ne ferme la PR.
- `AGENTS.md` cite « le package `genui` » : fichier interdit à la boucle ; à signaler au porteur dans `progress.md` à la clôture.
