# 023 — Voix : `gpt-live-1.1` par défaut et `openai-go` v4

> **En bref.** La démo parle avec `gpt-live-1.1`, le remplaçant du modèle `gpt-live-1` déprécié le 2026-12-01 (arrêt le 2027-06-01), et le backend utilise `openai-go` v4. Le speaker ne voit ni n'entend de différence de comportement : mêmes actes, même délégation, même « Stop ». Un essai réel, un seul, le confirme.

- **Jalon** : après le talk ([pdr-0092](../../product/decisions/pdr-0092-post-talk-update-scope-and-order.md), décision 4)
- **Exigences visées** : inchangées — exigences voix de `product/functional/requirements.md` et scénarios `voice-interaction-011`, `silence-micro-correction-014`, `chevauchement-liaison-015`, `garde-fou-reprise-016`, `barge-in`
- **Décisions applicables** : pdr-0092 ; pdr-0012 (fournisseur voix OpenAI) ; pdr-0060 (petit modèle texte pour l'A2UI) ; pdr-0094 (versions Go, remplace pdr-0047 ; à compléter) ; adr-0002, adr-0003 (orchestrateur backend en Go, fournisseurs derrière des ports) ; AGENTS.md § 2 (modèles injectés par configuration, aucune clé côté client, vrais résultats d'outils)
- **Hors périmètre** : mode *standby*, Decisions natif, voix générée par prompt, SIP (nouveautés de l'API Live : à noter pour le porteur, pas à adopter) ; Gemini Live ; l'app Flutter, sauf si un événement de session change de forme

## Sources
- `https://developers.openai.com/api/docs/deprecations` et `/changelog` (entrées du 2026-11-19 et du 2026-12-01) ; guide GPT-Live.
- `openai-go` : notes de v4.0.0 et guide `docs/MIGRATION_4.0.0.md` du dépôt `openai/openai-go`. Points cassants qui touchent ce backend : chemin de module `/v3` → `/v4` ; « Live API : update delegation tool choices and Decisions types » ; sérialisation des booléens facultatifs et des objets requis ; HTTPS exigé pour les requêtes distantes authentifiées ; configuration de réduction de bruit Realtime nullable.
- Relevé : [`../020-post-talk-knowledge-refresh/research.md`](../020-post-talk-knowledge-refresh/research.md) § 3 ; notes `rt-gpt-live-*`, `ma-backend-sdk-go`, `ma-openai-responses-*` mises à jour par 020 ; `knowledge/projects/ai-voice-widget/risks.md` à relire avant de toucher au code voix.

## Surface touchée
- `backend/orchestrator` : `internal/adapter/openailive/` (fournisseur, sideband), `internal/app/voice/`, `internal/bootstrap/config.go`, la passerelle du compositeur LLM (API Responses) ; `go.mod` (`openai-go/v3` 3.90.0 → `/v4`, version figée la plus récente au moment de Définir).
- `backend/agents` si un agent appelle OpenAI (`internal/llmcompose`).
- `docker-compose.yaml` : défaut de `VOICE_MODEL` (`gpt-live-1` → `gpt-live-1.1`) ; `.env.template` et la doc de configuration.
- Le modèle reste **injecté par configuration** : aucun nom de modèle en dur dans le code Go ; `VOICE_MODEL=gpt-live-1` doit continuer à fonctionner tant qu'OpenAI le sert.

## Comportements à prouver par test (frontières mockées : API OpenAI)
1. La configuration de session envoyée pour `gpt-live-1.1` a la même forme que celle validée pour `gpt-live-1` (le changelog annonce « une configuration de session Live existante ») : test sur la requête construite.
2. La délégation à l'orchestrateur (choix d'outil de délégation, types de la v4) produit la même requête et lit la même réponse : tests existants du sideband et de la délégation, adaptés aux types v4, sans assertion retirée.
3. La sortie structurée du compositeur (API Responses, `json_schema` strict) est lue de la même façon avec la v4 ([ma-openai-responses-structured-response]).
4. Les URL de base de test (serveurs factices en `http://127.0.0.1`) restent acceptées malgré l'exigence HTTPS de la v4 ; sinon, adapter les faux serveurs, pas la règle.
5. Aucune régression des tests d'acceptation Go (`-tags acceptance`) ni des scénarios voix Flutter.

## Essai réel payant (autorisé par pdr-0092)
- Un seul, à l'étape Vérification, selon dev-loop § 3 : `openai-budget.sh check <coût estimé>` doit répondre OK (dépensé au 2026-12-04 : 0,58 € sur 12 €) ; coût réel consigné par `openai-budget.sh add` et dans `specs/openai-spend.tsv`.
- Il couvre aussi la dette de 021 : première session réelle sous Flutter 3.50.1 et `flutter_webrtc` 1.7.0.
- Observations à noter dans `status.md` : session établie avec `gpt-live-1.1`, première réponse audio, une délégation jusqu'à une surface affichée, « Stop ». Ce que la boucle ne peut pas juger (qualité de la voix, accent, chevauchement avec une enceinte) est listé pour une répétition du porteur.

## Scénarios (Gherkin)
Aucun scénario nouveau : le comportement visible ne change pas. Si un événement de session change de forme entre les deux modèles, le scénario concerné est d'abord ajouté dans `product/functional/features/`.

## Critères d'acceptation
- [ ] `grep -r "openai-go/v3" backend` : aucun résultat ; `go.sum` committé
- [ ] `VOICE_MODEL` vaut `gpt-live-1.1` par défaut ; aucun nom de modèle en dur dans le code Go hors valeurs par défaut de configuration
- [ ] Tests unitaires et d'acceptation Go verts, aucune assertion retirée ; un test par point 1 à 4
- [ ] `tools/loop/gate.sh --full` vert ; revue d'architecte CONFORME
- [ ] Essai réel fait et consigné, ou `openai-budget.sh` a refusé et c'est noté, ou en attente de [Q-97](../../product/roadmap/open-questions.md), noté et remonté au porteur (essai alors obligatoire avant la publication de 025 ; revue du plan P4)
- [ ] PDR : modèle voix `gpt-live-1.1` (décision contrainte : dépréciation officielle + pdr-0012) et `openai-go` v4 ; `product/architecture/` (backend, stack, sécurité) et notes `knowledge/` à jour
- [ ] Nouveautés de l'API Live non adoptées listées dans `progress.md` pour le porteur

## Questions ouvertes
- ⚠️ Hypothèse non confirmée : les seuils `VOICE_OVERLAP_*` et la fenêtre `VOICE_RECOVERY_WINDOW`, réglés en répétition sur `gpt-live-1`, conviennent à `gpt-live-1.1`. Seule une répétition du porteur le dira → `Q-xx` non bloquante à créer à la clôture.
