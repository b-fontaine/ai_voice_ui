# 023 — Plan technique

Lu avant d'écrire : [ma-openai-go-v4-migration], [ma-backend-sdk-go], [rt-gpt-live-delegation], [rt-gpt-live-sideband], [ma-best-practices-review-2026-12], [ma-openai-responses-structured-request], [ma-openai-responses-structured-response], `knowledge/projects/ai-voice-widget/risks.md` ; produit : [p-ar-backend], [p-ar-stack], pdr-0012, pdr-0047, pdr-0050, pdr-0092, Q-97.

## Constat (relevé au 2026-12-05 dans le code)
- `openai-go/v3` v3.90.0 n'est importé que par **deux fichiers** : `backend/orchestrator/internal/adapter/openailive/provider.go` et `sideband.go`. `backend/agents` ne dépend pas d'`openai-go`.
- Le compositeur LLM (`internal/adapter/openaitext`) appelle l'API Responses **en HTTP brut** (`net/http`), sans SDK : la montée ne le touche pas. Le point 3 de la spec se prouve par les tests existants de `openaitext` et de `llmgateway`, qui doivent rester verts sans modification.
- Délégation : seul `live.NewClientDelegationParam()` (mode `client`, pdr-0050) et `AcknowledgementDelayMs` sont utilisés. Aucun type renommé par la v4 (choix d'outil de délégation `responses`, Decisions) n'apparaît dans le code. Les modes `responses` et `decisions` restent refusés par `New`.
- Sideband : `Live.Sideband.Connect`, événements `session.commentary.append` / `session.instructions.append` avec `DelegationID = param.Null[string]()` ; inchangés en v4.2.0 d'après [ma-openai-go-v4-migration].
- Le `BaseURL` de `openailive.Options` n'est renseigné que par les tests (faux serveurs `httptest` en `http://127.0.0.1`) ; la production n'en passe pas (défaut du SDK, HTTPS). La v4 refuse toute requête authentifiée en HTTP, loopback compris, sauf `option.WithUnsafeAllowHTTP()`.
- Les tests d'acceptation Go utilisent un `port.LiveProvider` factice (`acceptance/fake_live_test.go`) : ils ne passent pas par le SDK.
- `VOICE_MODEL` est obligatoire dans `ConfigFromEnv` (`config.go:202`, aucun défaut Go) ; seul `docker-compose.yaml:55` porte le défaut `gpt-live-1`. `.env.template` ne le mentionne pas : **il ne change pas** (décision du plan, revue P8).
- Chemins appelés par le SDK : `POST /live/sessions` (création), `POST /live/sessions/{id}/hangup`, WebSocket `/live/sessions/{id}/attach` (sideband) — revue P1.
- Mesure de la revue (copies jetables, 2026-12-05) : corps et trames émis identiques entre v3.90.0 et v4.2.0 ; en-têtes différents seulement par `User-Agent` et `X-Stainless-Package-Version` ; `MaxRetries: 2` inchangé ; sideband v4.2.0 sans reconnexion automatique (`ReasonConnectionLost`, `Close`/`Abort` inchangés).
- La voix `brise` n'est pas dans l'enum `BuiltInVoice` de la v4 : le code passe déjà par `Voice.OfString` (inchangé).

## Où
| Pile | Paquet / module | Couche | Fichiers créés ou modifiés |
|---|---|---|---|
| Go | `backend/orchestrator` | adaptateur sortant `openailive` | `provider.go`, `sideband.go` (imports `/v4`) ; `export_test.go` (nouveau, option de test) ; `provider_test.go` (faux serveurs) |
| Go | `backend/orchestrator` | module | `go.mod`, `go.sum` (`github.com/openai/openai-go/v4` **v4.2.0**, dernière version publiée au 2026-12-05 ; `/v3` retiré) |
| Go | `backend/orchestrator/acceptance` | acceptation | `voice_model_default_test.go` (nouveau) ; `overlap_helpers_test.go` (`composeVarRe` généralisé en `composeDefault(t, name)` partagé, revue P8) |
| Config | racine | — | `docker-compose.yaml` : `VOICE_MODEL: ${VOICE_MODEL:-gpt-live-1.1}` (session principale : fichier partagé) |
| Docs | `product/`, `knowledge/` | — | pdr-0097 (contrainte, modèle) ; historique de pdr-0094 (SDK) ; `architecture/stack.md:58`, `backend.md:34`, `agents-protocols.md:99`, `security.md` ; notes [ma-openai-go-v4-migration], `ma-backend-sdk-go`, `rt-gpt-live-*` si un fait change |

## Contrats
- **Aucun port ne change** (`port.LiveProvider`, `port.Sideband`, `port.LlmText`). La migration reste confinée à l'adaptateur (adr-0003, hexagonal).
- **Configuration** : `VOICE_MODEL` reste injecté et obligatoire ; seul le défaut du compose change. `VOICE_MODEL=gpt-live-1` continue de fonctionner : le modèle est une chaîne passée telle quelle (`live.MediaSessionConfigModel(p.model)`).
- **HTTP en test seulement** (revue P3, faisabilité vérifiée par la revue sur copie jetable, 31 tests verts sous `-race`, sideband `ws://` compris) :
  - champ `allowLoopbackHTTP bool` **non exporté dans `Options`**, jamais dans une variable de paquet (tests parallèles) ;
  - dans `New` : `if opts.allowLoopbackHTTP { reqOpts = append(reqOpts, option.WithUnsafeAllowHTTP()) }` ;
  - `export_test.go` en `package openailive` : `func AllowLoopbackHTTPForTest(o Options) Options` ; `testOptions` l'enveloppe ;
  - aucune variable d'environnement ne l'active ; `bootstrap` ne peut pas l'atteindre ; le SDK limite l'exception au loopback ;
  - le test rouge de T11 est la **garde de comportement de la production** : la règle HTTPS de production ne change pas, seuls les faux serveurs reçoivent l'exception. C'est ainsi que se lit le point 4 de la spec (« adapter les faux serveurs, pas la règle »).
  - **Option écartée** : `httptest.NewTLSServer` + `option.WithHTTPClient(srv.Client())`. Elle est viable (la v4 garde le client HTTP configuré en HTTPS, `option/unsafe_http.go` ; seul le chemin HTTP de bouclage l'ignore), mais demande aussi un point d'injection réservé aux tests et la réécriture de tous les faux serveurs (`sidebandServer`, `reactiveServer`, `createSessionBody`, `TestHangup*`, `TestCreateSession*`).
- **Forme JSON** (revue P1) : chaque corps ou trame est décodé **en entier** et comparé par `reflect.DeepEqual` à un littéral de référence écrit **sous v3** (une lecture de clés dans une `map` ne voit ni une clé ajoutée ni une clé retirée) : la v4 omet un booléen facultatif non renseigné et envoie un objet requis vide ([ma-openai-go-v4-migration], « Même code, autre JSON »). Toute différence est soit corrigée dans l'adaptateur, soit justifiée dans `status.md` (champ sans effet), jamais masquée en retirant une assertion.

## Ordre de passage
1. **Acceptation** (T01, contrôle de configuration et non scénario Gherkin, revue P8) : défaut `VOICE_MODEL` lu dans `docker-compose.yaml` par `composeDefault` ; rouge (`gpt-live-1`).
2. **T10** caractérisation sous v3 (verts dès l'écriture, prouvés par mutation, y compris par **ajout** d'un champ) et compteurs d'appels des tests de fuite de clé.
3. **T11** montée v4.2.0 : test d'abord « une base `http://127.0.0.1` sans l'option de test échoue avant d'atteindre le serveur » (rouge sous v3 : la requête arrive) ; puis imports, `go mod tidy`, option de test, faux serveurs. T10 reste vert sans retouche d'assertion.
4. **T12** défaut du compose (session principale), T01 au vert.
5. **T15** journal des types sideband inconnus (`Debug` à T15, passé en `Info` par la revue de code R1 : le logger de production est au niveau Info).
6. **T13** docs : PDR contrainte, `product/architecture/`, `knowledge/`.

## Essai réel (Vérification)
- Bloqué par **Q-97** (forme des instructions vocales pour `gpt-live-1.1`, décision du porteur) : l'unique essai payant n'a lieu qu'après la réponse. Q-97 est remontée **dès Définir** (`status.md` § Questions, `progress.md`), pas à la Vérification (revue P4). Si Q-97 est tranchée « option 2 », la restructuration de `config/voice-instructions.fr.md` devient T14 (garde : `voice_instructions_test.go`, `voice_instructions_guard_test.go`) **avant** l'essai.
- Si Q-97 reste ouverte à la Vérification (revue P4, convention de `progress.md`) : `gate --full` et `app-smoke` sont faits ; clôture « Terminée ⚠️ (essai réel en attente de Q-97 ; dette 021 : Flutter 3.50.1 et flutter_webrtc 1.7.0 jamais essayés en réel) » ; **essai obligatoire avant la publication de 025**. `status.md` et pdr-0097 notent que `main` aura `gpt-live-1.1` par défaut sans validation réelle, avec le repli `VOICE_MODEL=gpt-live-1` (servi jusqu'au 2027-06-01) ; l'hypothèse ⚠️ de pdr-0092 reste ouverte. Critère d'acceptation de la spec amendé en conséquence.
- Observabilité de l'essai (revue P6, T15) : un type d'événement sideband inconnu est journalisé en `Info` (revue de code R1 ; `Debug` à T15, invisible au niveau de production) (type seul, une fois par type et par session), pour diagnostiquer un événement renommé ou ajouté par `gpt-live-1.1`.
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
- `go mod tidy` (revue P7, mesuré sur copie) : `go.sum` 34 → 62 lignes (empreintes `aws-sdk-go-v2`, `smithy-go` du paquet `bedrock`, non liées au binaire) ; `tidwall/gjson` 1.19.0 → 1.20.6, `tidwall/pretty` 1.2.1 → 1.3.0 (indirectes) → consignés dans `status.md` et la PDR ; contrôles : `grep -c openai-go/v3 go.mod go.sum` = 0, `go list -deps ./cmd/orchestrator | grep -c aws` = 0. Dockerfile (`golang:1.27.4`) et CI (`go-version-file`) compatibles avec `go 1.26.0` exigé par la v4 : rien à changer.
- Deux tests de fuite de clé (`TestCreateSessionErrorHidesKey`, `TestHangupErrorDoesNotLeakKey`) resteraient verts sous v4 sans rien prouver (refus HTTPS avant le serveur) → compteur d'appels `== 1` ajouté **avant** la montée (revue P2).
- La v4 change le JSON envoyé sans changer le code (booléens omis, objets vides) → caractérisation T10 écrite sous v3, avant la montée.
- Un faux serveur en HTTP fait échouer tous les tests de l'adaptateur → option de test non exportée ; test qui prouve que la production refuse l'HTTP.
- L'option de test fuit en production → champ non exporté, posé uniquement par `export_test.go` ; vérifié par la revue de code (grep `WithUnsafeAllowHTTP` hors `_test.go` : un seul site, conditionné au champ).
- `gpt-live-1.1` réagit autrement aux instructions écrites pour `gpt-live-1` → Q-97 avant l'essai réel ; seuils `VOICE_OVERLAP_*` et `VOICE_RECOVERY_WINDOW` : Q-xx non bloquante à la clôture.
- Coexistence `/v3` et `/v4` (ADK Go) → sans objet : le backend n'utilise pas ADK ; `go.sum` ne doit plus contenir `openai-go/v3` (`go mod tidy`).
