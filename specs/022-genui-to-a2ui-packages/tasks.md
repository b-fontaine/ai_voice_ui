# 022 — Tâches

Format : `- [ ] Txx [P?] <pile> — <tâche> · test d'abord : <test qui doit échouer>`. `[P]` = indépendante des autres tâches ouvertes. Une seule pile (Flutter) : pas de parallélisme.

## Gherkin
- [ ] T01 Docs (session principale, `product-curate`) — nouveau `product/functional/features/a2ui-engine-022.feature`, deux scénarios. (a) Un message A2UI de version `"1.0"` est refusé : aucune surface n'apparaît et le panneau du protocole montre le refus `bad_version`. (b) Un `createSurface` avec un champ inconnu est refusé : aucune surface et un refus au panneau. Les scénarios existants ne changent pas de texte.
- [ ] T02 Flutter — automatiser T01 avec bdd_widget_test dans `apps/genesis_canvas/test/acceptance/moteur_a2ui.feature`, steps réutilisés au maximum · test d'abord : (a) rouge parce que le convertisseur jette le message avant le validateur et que le panneau ne montre rien ; (b) rouge parce que `a2ui_core` 0.1.1 accepte le champ inconnu ou parce que le refus n'est pas visible. Citer la sortie rouge dans `status.md`.

## TDD
- [ ] T10 Flutter — **décodage dans le gate, sur l'ancien moteur** (plan § Ordre de passage). `A2uiEnvelopeReceived` sans `message`. Le convertisseur passe le brut. `GenesisMessageValidator.refuse` est sans état. `A2uiGate` suit l'ordre décodage → validateur → moteur. `A2uiJournal` ne décode plus. `replayEvents` prend des bruts. · test d'abord :
  - `a2ui_gate_test` : un message `"v0.8"` donne une branche `rejected/bad_version`, rien dans `accepted`, et `onRejected('bad_version')` ;
  - `genesis_message_validator_test` : `refuse` ne change pas l'état (un `createSurface` valide sur la même surface reste accepté ensuite) ;
  - `session_event_converter_test` : un A2UI `"v0.8"` donne un `A2uiEnvelopeReceived`, il n'est plus ignoré.
  - Le scénario (a) de T02 passe au vert.
- [ ] T11 Flutter — **montée du moteur**.
  - Dépendances : tous les `pubspec.yaml` du workspace passent à `a2ui_core: 0.10.0` ; `a2ui_flutter: 0.6.0` pour `features/canvas`, `apps/genesis_canvas` et `apps/genesis_widgetbook` ; `genui` est retiré partout, lock compris.
  - Port mécanique : décodeur (`AgentToRendererMessage`, version stricte avant `fromJson`), couture `engine/genesis_engine.dart`, 6 composants (`ComponentImplementation`), `CatalogImplementation`, `CanvasBloc` (`processMessagesWithErrors`, état inchangé si erreurs), `CanvasBoard` (`A2uiSurface`), page, app, `EngineErrorWatcher` (`model.onError`), hôte Widgetbook.
  - Tests : harnais et steps portés ; fixtures `components: []` corrigées ; `canvas_board_fallback_test.dart` supprimé (caractérisation Q-95 de genui) ; `genui_recreate_probe_test.dart` renommé `engine_recreate_probe_test.dart`.
  - Registre Linux régénéré, sans `audioplayers_linux` ni `url_launcher_linux` ; vérifier que `tools/loop/app-smoke.sh`, le `Dockerfile` et la CI n'y font pas référence.
  - · test d'abord : `a2ui_decoder_test` refuse `"v0.9.1"`, `"1.0"`, une version absente et un champ inconnu. Après la montée, ces tests échouent tant que la vérification de version n'est pas en place. Ensuite, suite existante verte sans scénario retiré ni affaibli : `grep -r "package:genui" apps packages testing` ne doit rien trouver.
- [ ] T12 Flutter — **champ inconnu** (point 2) : le décodage refuse, `refuse(bad_operation)`, le refus est visible au panneau, sans exception · test d'abord : `a2ui_gate_test` sur un `createSurface` avec `"extra": 1`. Le scénario (b) de T02 passe au vert.
- [ ] T13 Flutter — **second `createSurface`, remise à vide, rejeu, acte 2** (point 3) · test d'abord : `engine_recreate_probe_test` enchaîne act1 → `CanvasResetRequested` + `gate.reset()` → act1 avec zéro erreur sur `model.onError`, et un rendu identique. Un `createSurface` en double envoyé au moteur sans passer par le gate donne `INTEGRITY_ERROR`, et `CanvasBloc` n'ajoute pas de surface. L'acte 2 met à jour sur place sans recréer : même `State` d'`A2uiSurface`.
- [ ] T14 Flutter — **composant inconnu et erreurs du moteur** (points 4 et 5) · test d'abord :
  - un `updateComponents` avec un composant hors catalogue, envoyé directement au moteur, ne rend rien ;
  - `EngineErrorWatcher.count` vaut 1 et la ligne est écrite sur `errorSink` ;
  - `CanvasBoard` montre squelette ou état neutre, jamais une cellule vide muette ;
  - test de l'`EngineErrorWatcher` : désabonnement au `dispose`.
- [ ] T15 Flutter — **liaison et copie du data model** (point 6) · test d'abord :
  - `props.value('data')` rend l'objet du data model ;
  - un `updateDataModel` sur un sous-chemin (cascade de la checklist) re-rend la cellule ;
  - `a2ui_journal_test` : modifier le data model du moteur ne change pas l'entrée du journal, qui redécode depuis le brut.
- [ ] T16 Flutter — **Widgetbook** : les stories des 6 composants et des surfaces rejouées s'affichent par le nouveau moteur · test d'abord : `genesis_surface_host_test` et `widgetbook_test` en `ValidationConfig.strict`, sans erreur sur `model.onError`.

## Clôture
- [ ] T90 `tools/loop/gate.sh --full` vert ; `app-smoke.sh act1-replay` et `act2-replay` comparés à la capture de `main` (rejeu d'un journal enregistré avant la migration)
- [ ] T91 Revue architect-reviewer + refactorisations
- [ ] T92 Docs (session principale) :
  - PDR qui remplace pdr-0018 pour les paquets, A2UI v0.9 conservé (`product-decide`), avec l'ordre décodage → validateur, les codes `bad_version` / `bad_operation` d'un refus du décodeur et le choix `strict` / `relaxed` ;
  - `product/architecture/` mise à jour (stack, frontend, frontend-screen, replay, overview, security) ;
  - note `knowledge/` des pièges rencontrés (`kb-curate`) ;
  - `progress.md` : signaler au porteur la PR #9 à fermer et la mention de `genui` dans `AGENTS.md` (fichier interdit à la boucle).
- [ ] T93 `gate.sh --full` vert après refactorisation ; état d'avancement mis à jour ; fusion et `publish.sh`
