# 022 — Tâches

Format : `- [ ] Txx [P?] <pile> — <tâche> · test d'abord : <test qui doit échouer>`. `[P]` = indépendante des autres tâches ouvertes. Une seule pile (Flutter) : pas de parallélisme. Amendées après la revue du plan (P1 à P8, `status.md`).

## Gherkin
- [x] T01 Docs (session principale, `product-curate`) — nouveau `product/functional/features/a2ui-engine-022.feature`, deux scénarios. (a) Un message A2UI de version `"1.0"` est refusé : aucune surface n'apparaît et le panneau du protocole montre le refus `bad_version`. (b) Un `createSurface` avec un champ inconnu est refusé : aucune surface, et un refus `bad_operation` au panneau. Les scénarios existants ne changent pas de texte.
- [x] T02 Flutter — automatiser T01 avec bdd_widget_test dans `apps/genesis_canvas/test/acceptance/moteur_a2ui.feature`, en réutilisant les steps au maximum · test d'abord : (a) rouge parce que le convertisseur jette le message avant le validateur et que le panneau ne montre rien ; (b) rouge parce que `a2ui_core` 0.1.1 accepte le champ inconnu ou parce que le refus n'est pas visible. Citer la sortie rouge dans `status.md`.
- [x] T03 Docs (session principale, `product-decide`) — PDR qui remplace pdr-0018 pour les paquets, **avant T11** (revue P8). Contenu : `genui` 0.10.4 est remplacé par `a2ui_core` 0.10.0 et `a2ui_flutter` 0.6.0, A2UI v0.9 est conservé. La décision vient du porteur (pdr-0092, décision 1). Les détails sont tranchés par l'assistant (pdr-0062) : ordre décodage → validateur → moteur, `bad_operation` avec compensation pour un refus du décodeur, pas de compensation pour un refus du moteur seul, `strict`. pdr-0018 est marquée « remplacée par » pour la partie paquets.

## TDD
- [x] T10 Flutter — **décodage dans le gate, sur l'ancien moteur** (plan § Ordre de passage).
  - `A2uiEnvelopeReceived` perd le champ `message` ; le convertisseur passe le brut.
  - `GenesisMessageValidator.check(raw, agent:, task:, decodable:)` (revue P1).
  - `A2uiGate` suit l'ordre décodage → validateur → moteur.
  - `A2uiJournal` ne décode plus ; `hasCreateSurface` se calcule sur `raw`.
  - `replayEvents` prend des bruts ; les entrées d'`A2uiReplaySource` ne portent plus que `raw`, et le décodage y reste un contrôle.

  Test d'abord :
  - `a2ui_gate_test` : un message `"v0.8"` produit une branche `rejected/bad_version`, rien dans `accepted`, et `onRejected('bad_version')`.
  - `genesis_message_validator_test` :
    - `decodable: false` sur un `updateComponents` qui vise une surface active donne `bad_operation`, avec `compensations == [id]` ;
    - un `createSurface` avec `decodable: false` n'inscrit pas la surface : un `createSurface` valide sur le même id est ensuite accepté ;
    - un message `"1.0"` de plus de 64 Kio donne `too_large`.
  - `session_event_converter_test` : un A2UI `"v0.8"` produit un `A2uiEnvelopeReceived` ; il n'est plus ignoré.
  - `a2ui_journal_test` : un `createSurface` refusé compte pour `hasCreateSurface`.
  - Le scénario (a) de T02 passe au vert.
- [ ] T11 Flutter — **montée du moteur, en trois temps dans une seule tâche** (revue P4 ; un seul commit, le lock est commun).
  - **(1) Dépendances.** Tous les `pubspec.yaml` du workspace passent à `a2ui_core: 0.10.0`. `a2ui_flutter: 0.6.0` est ajouté pour `features/canvas`, `apps/genesis_canvas` et `apps/genesis_widgetbook`. `genui` est retiré partout, lock compris.
  - **(2) Tests d'abord, sur la nouvelle API.** Ils doivent être rouges **par assertion** (une erreur de compilation ne compte pas) ; la sortie est citée dans `status.md`. Il faut donc d'abord une coquille de `GenesisEngine` qui compile.
    - `a2ui_decoder_test` refuse `"v0.9.1"`, `"1.0"`, une version absente et un champ inconnu.
    - `genesis_engine_test` :
      - `apply` ne lève jamais ;
      - un `createSurface` en double donne `INTEGRITY_ERROR` ;
      - `clear()` vide toutes les surfaces sans erreur ;
      - `read` rend l'objet du data model ;
      - `onError` est appelé et `dispose()` l'arrête ;
      - un composant hors catalogue ne rend rien et signale une erreur.
    - `genesis_engine_contract_test` (revue P6) : tous les exemples de `contracts/a2ui/genesis/v1/examples/` et les journaux des actes 1 à 3 passent en `strict` sans aucune erreur.
    - `canvas_bloc_test` : un message refusé par le moteur laisse l'état du Bloc inchangé.
    - `engine_error_watcher_test` : le watcher compte, écrit une ligne sur `errorSink`, puis se désabonne.
    - `bound_item` : `props.value('data')` rend l'objet lié.
  - **(3) Portage.**
    - Couture `GenesisEngine` (plan § Couture), 6 composants en `ComponentImplementation`, `CatalogImplementation`.
    - `CanvasBloc(GenesisEngine)`, `CanvasBoard` (`A2uiSurface`, squelette piloté par la phase).
    - Page : un `catalog`, ordre de fermeture `_bloc.close` → `_engineErrors.dispose` → `engine.dispose()`, avec un test d'ordre. App, hôte Widgetbook (moteur libéré dans `State.dispose`).
    - Harnais et steps portés. Fixtures `components: []` corrigées. `canvas_board_fallback_test.dart` est supprimé (caractérisation Q-95 de genui). `genui_recreate_probe_test.dart` est renommé `engine_recreate_probe_test.dart`.
    - Registre Linux régénéré, sans `audioplayers_linux` ni `url_launcher_linux`. Vérifier que `tools/loop/app-smoke.sh`, le `Dockerfile` et la CI ne font pas référence à ces plugins.
  - **Sortie.** La suite existante est verte, sans scénario retiré ni affaibli. `grep -r "package:genui" apps packages testing` ne trouve rien.
- [ ] T12 Flutter — **champ inconnu de bout en bout** (point 2) : le scénario (b) de T02 passe au vert · test d'abord : `a2ui_gate_test` sur un `createSurface` avec `"extra": 1` donne `rejected/bad_operation`, rien dans `accepted`, et aucune exception.
- [ ] T13 Flutter — **remise à vide et ordre des messages** (point 3, revue P5) · test d'abord : tests de page (`page_rig`) pour trois enchaînements :
  - seek arrière pendant un rejeu ;
  - « Recommencer » ;
  - « Remettre à vide » suivi aussitôt d'un `createSurface` vivant de même id.

  Attendu : `EngineErrorWatcher.count == 0` et la surface rendue. En plus, l'acte 2 met à jour sur place sans recréer : même `State` d'`A2uiSurface`. Si un test est rouge, la remise à vide du moteur passe par le handler `sequential` du Bloc.
- [ ] T14 Flutter — **message accepté par le validateur, refusé par le moteur** (points 4 et 5, revue P6) · test d'abord : test de page avec un validateur qui accepte et un message que le moteur refuse. Attendu :
  - rien au canevas, qui garde son squelette et jamais une cellule vide muette ;
  - une ligne sur `errorSink` ;
  - le panneau montre « accepté » ;
  - en mode capture, le code de sortie vaut 1.
- [ ] T15 Flutter — **liaison et copie du data model** (point 6) · test d'abord :
  - un `updateDataModel` sur un sous-chemin (cascade de la checklist) re-rend la cellule ;
  - `a2ui_journal_test` : modifier le data model du moteur ne change pas l'entrée du journal, qui redécode depuis le brut.
- [ ] T16 Flutter — **Widgetbook** : les stories des 6 composants et des surfaces rejouées s'affichent par le nouveau moteur · test d'abord : `genesis_surface_host_test` et `widgetbook_test` sans erreur sur `onError`, et moteur libéré au démontage.

## Clôture
- [ ] T90 `tools/loop/gate.sh --full` vert ; `app-smoke.sh act1-replay` et `act2-replay` comparés à la capture de `main` (rejeu d'un journal enregistré avant la migration)
- [ ] T91 Revue architect-reviewer + refactorisations
- [ ] T92 Docs (session principale) :
  - compléter la PDR de T03 (configuration `strict` ou `relaxed` retenue, faits constatés) ;
  - `product/architecture/` (stack, frontend, frontend-screen, replay, overview, security) ;
  - note `knowledge/` des pièges rencontrés (`kb-curate`) ;
  - `progress.md` : signaler au porteur la PR #9 à fermer et la mention de `genui` dans `AGENTS.md` (fichier interdit à la boucle).
- [ ] T93 `gate.sh --full` vert après refactorisation ; état d'avancement mis à jour ; fusion et `publish.sh`
