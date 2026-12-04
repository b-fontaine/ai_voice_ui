# 023 — Plan technique

Lu avant d'écrire : [ma-openai-go-v4-migration], [ma-backend-sdk-go], [rt-gpt-live-delegation], [rt-gpt-live-sideband], [ma-best-practices-review-2026-12], [ma-openai-responses-structured-request], [ma-openai-responses-structured-response], `knowledge/projects/ai-voice-widget/risks.md` ; produit : [p-ar-backend], [p-ar-stack], pdr-0012, pdr-0047, pdr-0050, pdr-0092, Q-97.

## Constat (relevé au 2026-12-05 dans le code)
- `openai-go/v3` v3.90.0 n'est importé que par **deux fichiers** : `backend/orchestrator/internal/adapter/openailive/provider.go` et `sideband.go`. `backend/agents` ne dépend pas d'`openai-go`.
- Le compositeur LLM (`internal/adapter/openaitext`) appelle l'API Responses **en HTTP brut** (`net/http`), sans SDK : la montée ne le touche pas. Le point 3 de la spec se prouve par les tests existants de `openaitext` et de `llmgateway`, qui doivent rester verts sans modification.
- Délégation : seul `live.NewClientDelegationParam()` (mode `client`, pdr-0050) et `AcknowledgementDelayMs` sont utilisés. Aucun type renommé par la v4 (choix d'outil de délégation `responses`, Decisions) n'apparaît dans le code. Les modes `responses` et `decisions` restent refusés par `New`.
- Sideband : `Live.Sideband.Connect`, événements `session.commentary.append` / `session.instructions.append` avec `DelegationID = param.Null[string]()` ; inchangés en v4.2.0 d'après [ma-openai-go-v4-migration].
- Le `BaseURL` de `openailive.Options` n'est renseigné que par les tests (faux serveurs `httptest` en `http://127.0.0.1`) ; la production n'en passe pas (défaut du SDK, HTTPS). La v4 refuse toute requête authentifiée en HTTP, loopback compris, sauf `option.WithUnsafeAllowHTTP()`.
- Les tests d'acceptation Go utilisent un `port.LiveProvider` factice (`acceptance/fake_live_test.go`) : ils ne passent pas par le SDK.
- `VOICE_MODEL` est obligatoire dans `ConfigFromEnv` (aucun défaut Go) ; seul `docker-compose.yaml` porte le défaut `gpt-live-1`. `.env.template` ne le mentionne pas.
- La voix `brise` n'est pas dans l'enum `BuiltInVoice` de la v4 : le code passe déjà par `Voice.OfString` (inchangé).

## Où
| Pile | Paquet / module | Couche | Fichiers créés ou modifiés |
|---|---|---|---|
| Go | `backend/orchestrator` | adaptateur sortant `openailive` | `provider.go`, `sideband.go` (imports `/v4`) ; `export_test.go` (nouveau, option de test) ; `provider_test.go` (faux serveurs) |
| Go | `backend/orchestrator` | module | `go.mod`, `go.sum` (`github.com/openai/openai-go/v4` **v4.2.0**, dernière version publiée au 2026-12-05 ; `/v3` retiré) |
| Go | `backend/orchestrator/acceptance` | acceptation | `voice_model_default_test.go` (nouveau) |
| Config | racine | — | `docker-compose.yaml` : `VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}` (session principale : fichier partagé) |
| Docs | `product/`, `knowledge/` | — | PDR, `architecture/stack.md`, `backend.md`, `security.md` ; notes `ma-backend-sdk-go`, `rt-gpt-live-*` si un fait change |

## Contrats
- **Aucun port ne change** (`port.LiveProvider`, `port.Sideband`, `port.LlmText`). La migration reste confinée à l'adaptateur (adr-0003, hexagonal).
- **Configuration** : `VOICE_MODEL` reste injecté et obligatoire ; seul le défaut du compose change. `VOICE_MODEL=gpt-live-1` continue de fonctionner : le modèle est une chaîne passée telle quelle (`live.MediaSessionConfigModel(p.model)`).
- **HTTP en test seulement** : `option.WithUnsafeAllowHTTP()` n'est ajoutée que par un champ **non exporté** d'`Options` (ou du `Provider`), positionné par une fonction de `export_test.go` (fichier compilé seulement avec les tests du paquet). `bootstrap` ne peut pas l'atteindre ; aucune variable d'environnement ne l'active. Le SDK limite de toute façon l'exception au loopback.
- **Forme JSON** : la requête `POST /live` (création de session) et les trames sideband sortantes sont comparées champ par champ à une forme attendue écrite **sous v3** (tests de caractérisation) : la v4 omet un booléen facultatif non renseigné et envoie un objet requis vide ([ma-openai-go-v4-migration], « Même code, autre JSON »). Toute différence est soit corrigée dans l'adaptateur, soit justifiée dans `status.md` (champ sans effet), jamais masquée en retirant une assertion.

## Ordre de passage
1. **Gherkin** (T01) : test d'acceptation du défaut `VOICE_MODEL` lu dans `docker-compose.yaml` ; rouge (`gpt-live-1`).
2. **T10** caractérisation sous v3 (verts dès l'écriture, prouvés par mutation) : forme JSON de la création de session pour `gpt-live-1` et `gpt-live-1.1`, forme des trames sideband sortantes.
3. **T11** montée v4.2.0 : test d'abord « une base `http://127.0.0.1` sans l'option de test échoue avant d'atteindre le serveur » (rouge sous v3 : la requête arrive) ; puis imports, `go mod tidy`, option de test, faux serveurs. T10 reste vert sans retouche d'assertion.
4. **T12** défaut du compose (session principale), T01 au vert.
5. **T13** docs : PDR contrainte, `product/architecture/`, `knowledge/`.

## Essai réel (Vérification)
- Bloqué par **Q-97** (forme des instructions vocales pour `gpt-live-1.1`, décision du porteur) : l'unique essai payant n'a lieu qu'après la réponse. Si Q-97 est tranchée en faveur de l'option 2, la restructuration de `config/voice-instructions.fr.md` devient une tâche T14 (garde : `voice_instructions_test.go`, `voice_instructions_guard_test.go`) **avant** l'essai.
- Si Q-97 reste ouverte à la Vérification : `gate --full` et `app-smoke` sont faits ; l'essai réel est noté « en attente de Q-97 » et la fonctionnalité est close « Terminée ⚠️ (essai réel en attente) » — à confirmer par la revue du plan.
- `openai-budget.sh check` avant ; observations : session `gpt-live-1.1` établie, première réponse audio, une délégation jusqu'à une surface, « Stop ».

## Hors périmètre (renvoyé)
- `docs/flux/index.html`, `slides/` et le `README` mentionnent `gpt-live-1` : relevés pour **025** (documentation et slides).
- `AGENTS.md` (ligne 5) mentionne `gpt-live-1` : la boucle ne le modifie pas ; à signaler au porteur.
- `spikes/003-live-check` : code jetable, non touché.
- Nouveautés de l'API Live (standby, Decisions natif, voix générée, SIP) : listées pour le porteur dans `progress.md`, non adoptées.

## Références
- `product/architecture/backend.md` § ports (`out.LiveProvider`), `stack.md` (ligne `openai-go`), `security.md` (aucune clé côté client).
- Notes : [ma-openai-go-v4-migration], [ma-backend-sdk-go], [rt-gpt-live-sideband], [rt-gpt-live-delegation], [ma-best-practices-review-2026-12].

## Risques
- La v4 change le JSON envoyé sans changer le code (booléens omis, objets vides) → caractérisation T10 écrite sous v3, avant la montée.
- Un faux serveur en HTTP fait échouer tous les tests de l'adaptateur → option de test non exportée ; test qui prouve que la production refuse l'HTTP.
- L'option de test fuit en production → champ non exporté, posé uniquement par `export_test.go` ; vérifié par la revue de code (grep `WithUnsafeAllowHTTP` hors `_test.go` : un seul site, conditionné au champ).
- `gpt-live-1.1` réagit autrement aux instructions écrites pour `gpt-live-1` → Q-97 avant l'essai réel ; seuils `VOICE_OVERLAP_*` et `VOICE_RECOVERY_WINDOW` : Q-xx non bloquante à la clôture.
- Coexistence `/v3` et `/v4` (ADK Go) → sans objet : le backend n'utilise pas ADK ; `go.sum` ne doit plus contenir `openai-go/v3` (`go mod tidy`).
