# 020 — Plan technique

Fonctionnalité **documentaire** : cycle réduit comme un spike (dev-loop § 2 bis), soit Définir → Revue du plan → Consigner (tâches T05 à T31) → Vérification → Clôture. Ni Gherkin ni TDD, puisqu'aucun comportement ne change. La revue du plan (mode PLAN, À AMENDER, P1 à P8) est intégrée ci-dessous.

## Où
| Zone | Fichiers créés ou modifiés | Qui écrit |
|---|---|---|
| `knowledge/<domaine>/**/*.md` | notes corrigées ; notes nouvelles (voir Contrats) | un sous-agent par tâche T10 à T18b, limité aux dossiers de **sa** tâche |
| `knowledge/<domaine>/index.yaml` | `summary` et `tags` des notes touchées ; entrées des notes nouvelles ; `description` du domaine | le sous-agent de la tâche (les tâches qui partagent un index tournent en série, voir Ordre) |
| `knowledge/tags.yaml` | régénéré par `kb_lint.py --write-tags` | **session principale seulement**, après chaque tâche ou paire |
| `knowledge/index.yaml` | descriptions de domaine, `keywords`, `why` des `entrypoints` (15 = maximum toléré : on remplace, on n'ajoute pas), `tasks` | **session principale seulement** (T30) |
| `knowledge/decisions/adr-*.md` | ADR `proposée` seulement si la synthèse T20 recommande de changer une pratique réutilisable ; jamais de bandeau ni de reconfirmation écrite par la boucle | session principale (T20) via `kb-curate` |
| `product/` | `Q-xx` pour une pratique propre au produit remise en cause (T20) ; ligne de [p-rm-beyond] « Passage à A2UI v1.0 » → 024 (T91). Ce second point sort du « Hors périmètre » de la spec ; il est demandé par pdr-0092 § Conséquences (« à noter par 020 ou 024 ») | session principale via `product-curate` |
| `specs/020-*/`, `specs/progress.md` | état, journal, audit, liste des notes touchées, verdicts pour le porteur | session principale |

Aucun fichier sous `apps/`, `packages/`, `testing/`, `backend/`, `spikes/` ; ni `AGENTS.md`, `CLAUDE.md`, `.claude/`, `tools/loop/`.

## Ordre et protocole (P1)
1. **T05** (session principale) : balayage de départ, compté par domaine dans `status.md` (base de T31).
2. **T10, puis T12, seules** : elles créent les ids nouveaux (`genui-migration-to-a2ui-packages`, `genui-a2ui-v09-to-v10`, éventuellement `genui-a2ui-flutter-architecture`). **Puis T11** (même index `genui`). **Puis T16 avant T13** (T16 crée ou remplit le propriétaire des faits `openai-go` v4). Ensuite les autres tâches, **deux à la fois au plus**, sur des dossiers et des index distincts : (T13 ∥ T15), (T14 ∥ T17), (T18a ∥ T18b). T13 et T14 partagent `realtime-voice/index.yaml` : jamais ensemble.
3. **Les sous-agents ne touchent ni `knowledge/tags.yaml` ni `--write-tags`, ni `knowledge/index.yaml`.** La seule erreur `kb_lint` tolérée à la fin d'une tâche est `tags.yaml désynchronisé`. Un lien (`links:` ou `[id]`) ne vise qu'un id qui existe déjà.
4. **Après chaque tâche ou paire**, la session principale lance `python3 -I knowledge/_tools/kb_lint.py --write-tags`, puis `kb_lint` à 0 erreur, puis committe `docs(020): Txx …` avec `git add -- knowledge/<dossiers de la tâche> knowledge/tags.yaml specs/020-post-talk-knowledge-refresh`.
5. **Reprise** : `Tâche en cours` et `Fichiers touchés` tenus dans `status.md` ; la « pile » de reprise d'une tâche documentaire est `kb_lint` (vert → commit ; rouge → `git restore` des fichiers listés, tâche reprise), pas `gate.sh --unit`.

## Recherche de balayage commune (P2)
Chaque tâche la lance sur ses dossiers **avant** (constat) et **après** (reste : uniquement des relevés datés, bandeaux ou historiques) :

```sh
grep -rnE 'genui|genui_a2a|SurfaceController|CatalogItem|GenUi[A-Z]|A2uiMessageProcessor|gpt-live-1([^.0-9]|$)|openai-go/v3|openai-go v3|v1\.0 RC|release candidate|3\.47|Dart 3\.13|firebase_ai`? 5\.1|flutter_webrtc`? 1\.6|beta\.14|a2ui_core`? 0\.[1-3]\b' <dossiers>
```

et la liste de ses notes à `updated` < 2026-11-01 dont le sujet est un modèle, un SDK, un paquet ou un protocole (spec § A) : `grep -rLE '^updated: 2026-1[12]' <dossiers> --include='*.md'`.

## Contrats
- **Ids stables.** Une note corrigée garde son `id` et son chemin, même si le titre change (`genui-a2ui-v1-rc` devient « A2UI v1.0 » ; `genui-a2ui-messages` reste la référence du fil v0.9, en usage jusqu'à 024). `product/` cite ces ids des dizaines de fois (rt-gpt-live-delegation 61, genui-overview 49, genui-a2ui-security 48, genui-a2ui-messages 46) et `product_lint` les vérifie.
- **Réécrire ou geler une note `genui-*` (P3).**
  - Le concept a un équivalent dans `a2ui_*` (table du guide de migration) → la note est **réécrite en place** pour `a2ui_*` ; elle garde au plus 5 lignes « `genui` 0.10.4 (historique du dépôt jusqu'à 022) ».
  - Pas d'équivalent (`genui_a2a`, `Conversation`/`Transport` s'ils n'en ont pas, `PromptBuilder` face à `a2ui_agent`…) → **bandeau** « ⚠️ `genui` arrêté (pub.dev, relevé le 2026-12-04) ; équivalent : [id] ou aucun », contenu intact.
  - `genui-migration-from-0-7` et `genui-migration-0-10` sont des relevés datés : bandeau seulement.
  - Si `genui-architecture` dépasse 60 lignes en absorbant `MessageProcessor`, `A2uiSurface`, `ComponentImplementation` → créer `genui-a2ui-flutter-architecture` et garder `genui-architecture` comme renvoi court.
  - Chaque sous-agent consigne son tri (réécrite / bandeau / lien seul / inchangée) dans son compte rendu.
- **Bandeau ou lien seul** : ne change pas `updated` et ne compte pas comme « note modifiée » pour le critère 1 de la spec.
- **Notes nouvelles (minimum)** :
  - `genui-migration-to-a2ui-packages` (`genui/migration/to-a2ui-packages.md`, T10) ;
  - `genui-a2ui-v09-to-v10` (`genui/a2ui/v09-to-v10.md`, T12) ;
  - propriétaire unique des faits `openai-go` v4 (T16) : [ma-backend-sdk-go] ou une note nouvelle `ma-openai-go-v4-migration` ; `rt-gpt-live-*` y renvoient au lieu de recopier ;
  - `ma-best-practices-review-2026-12` (`multi-agent/architecture/best-practices-review-2026-12.md`, T20, `status: opinion`, datée).
- **Relevés datés intouchés** : notes `proj-*`, ADR, notes de spike et passages « Historique » restent tels quels ; une note de spike reçoit au plus une ligne « ⚠️ dépassé le 2026-12-04, voir [id] ». Les ADR ne reçoivent rien : leurs conditions « Réexaminer si » sont traitées par T20.
- **Notes datées 2026-12-04 par 021 (P4)** : 021 n'a revu que le socle (lignes † et sections Flutter, Go, bloc, DI, Widgetbook, a2a-go). Le reste de ces notes est dans la portée de 020 au même titre que les autres (ex. [ma-package-versions] garde `genui` 0.10.4, `a2ui_core` 0.3.0, `firebase_ai` 5.1.0, `mcp_dart` 2.4.3 ; [ma-backend-sdk-go] garde `openai-go/v3` et go-sdk v1.8.0). La date `updated` ne prouve rien : T31 contrôle le contenu. [ma-package-versions] garde sa sémantique « versions publiées et relevées » ; les versions **visées** par 022 à 024 restent dans leurs specs.
- **Statut et sources (P7)** : un fait relu ce jour sur la source officielle → `verified`, l'URL dans `sources`. Non relu → la note écrit exactement « non vérifié le 2026-12-04 » (clé de recherche de T31) et garde son statut d'avant ou passe à `sourced`. Jamais de fait tiré de `research.md` seul ; `research.md` et la PR #9 ne figurent jamais dans `sources`.
  - **Sources de repli officielles** si WebFetch échoue : `dart pub cache add <paquet> --version <v>` puis lecture du CHANGELOG et du code dans `~/.pub-cache/hosted/pub.dev/<paquet>-<v>/` ; `go mod download -json <module>@<v>` lancé depuis le scratchpad (hors du dépôt), lecture dans le cache de modules (ex. `MIGRATION_4.0.0.md` d'`openai-go/v4`). La source citée est alors l'archive publiée du paquet ou du module (URL pub.dev ou pkg.go.dev de la version).
  - **PR #9** (`migrate-to-a2ui`, vise `a2ui_core` 0.6.0 / `a2ui_flutter` 0.2.0) : piste seulement. Chacun de ses quatre pièges est revérifié dans le code d'`a2ui_core` 0.10.0 / `a2ui_flutter` 0.6.0 (cité par fichier du paquet), ou écrit « non vérifié le 2026-12-04 ».
- **Portabilité** (`_conventions.md`) : les notes ne citent ni pdr, ni AGENTS.md, ni Genesis Canvas ; ce qui est propre au produit va en `Q-xx` ou dans `progress.md`.
- **Bonnes pratiques (T20, P6)** : la synthèse recommande, ne tranche pas.
  - Pratique réutilisable à changer → ADR `proposée` (`kb-curate`) ; pratique propre à Genesis Canvas → `Q-xx` non bloquante (`product-curate`) ; proposition qui touche une règle d'AGENTS.md § 2 → listée pour le porteur dans `progress.md` (la boucle ne modifie pas AGENTS.md).
  - L'épinglage exact est **déjà tranché** (pdr-0092 décision 6 : la politique de pdr-0010 est conservée) : « tient (pdr-0092) » dans `progress.md`, pas de `Q-xx`.
  - Conditions « Réexaminer si » d'adr-0001 à adr-0008 et de pdr-0018 relues : une condition remplie donne une proposition au porteur, jamais une reconfirmation écrite par la boucle.
  - Verdict explicite sur l'adaptateur maison autour de `MessageProcessor` (attendu par la spec 022), recopié dans `progress.md`.
  - Au-delà de 60 lignes, la note devient une table de verdicts (une ligne par point, avec liens).

## Références
- Spec : `spec.md` ; relevé de départ : `research.md` (piste à revérifier) ; constats de 021 : `specs/021-flutter-3-50-dependency-bump/research.md` ; besoins de 022 à 024 : `specs/022-*/spec.md`, `specs/023-*/spec.md`, `specs/024-*/spec.md`.
- Décisions : pdr-0092 (périmètre, ordre, décision 6 épinglage), pdr-0010, pdr-0018, pdr-0093 à pdr-0095, adr-0001 à adr-0008.
- Base : `knowledge/_conventions.md`, `knowledge/_tools/kb_lint.py` (erreur à 80 lignes, avertissement à 60 ; 5 à 15 entrypoints ; `tags.yaml` synchronisé) ; notes [genui-overview], [genui-architecture], [genui-migration-0-10], [genui-a2ui-v1-rc], [ma-package-versions], [ma-backend-sdk-go], [rt-gpt-live-overview], [ma-target-architecture], [proto-protocol-map].
- Procédures : skills `kb-curate`, `product-curate`.

## Risques
- **Volume** (environ 150 notes candidates dans 10 domaines) → une tâche par domaine ou demi-domaine ; tri consigné ; une note sans fait daté n'est pas réécrite.
- **Note sans propriétaire** → recherche de balayage commune sur des dossiers attribués exhaustivement (tableau de `tasks.md`) ; T31 la relance sur tout `knowledge/`.
- **Collision d'écriture, lint au rouge** → Ordre et protocole ci-dessus.
- **Faits effacés encore utiles au code actuel** (`genui` 0.10.4 jusqu'à 022) → règle réécrire / bandeau.
- **Fait tiré du relevé sans relecture** → Statut et sources ; T31 vérifie que chaque note réécrite cite une URL officielle.
- **Renvois cassés** → ids stables ; `kb_lint`, `product_lint` ; T31 vérifie aussi les `[id]` cités dans `specs/022-*` à `specs/025-*` (non couverts par `product_lint`).
- **Note > 60 lignes** (avertissement ; erreur à 80 ; `multi-agent/backend/stack-options.md` est déjà à 60) → scinder.
- **Pages officielles inaccessibles** → sources de repli ; sinon « non vérifié le 2026-12-04 » ; une page indisponible ne compte pas d'échec.
