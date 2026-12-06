# 026 — Plan technique

## Où
| Pile | Paquet / module | Couche ou slice | Fichiers créés ou modifiés |
|---|---|---|---|
| Contrat | `contracts/a2ui/genesis/v2/invalid/`, `v1/invalid/` | fixtures | `update_without_root.jsonl`, `expected.json` (×2) |
| Go | `backend/orchestrator/internal/app/a2ui` | domaine (validateur) | `validator.go` (`CodeMissingRoot`, contrôle en fin de `validateComponents`), `validator_test.go`, `invalid_fixtures_test.go` (déjà piloté par `expected.json`) |
| Go | `backend/orchestrator/acceptance` | acceptation (tag `acceptance`) | un test : agent qui émet un `updateComponents` sans `root` → refus `missing_root`, `deleteSurface` de compensation |
| Flutter | `packages/entities/catalog` | entité (validateur) | `validated_envelope.dart` (`ValidationCodes.missingRoot`), `genesis_message_validator.dart` (`_validateComponents`), tests `genesis_message_validator_test.dart`, `parity_invalid_fixtures_test.dart` |
| Flutter | `apps/genesis_canvas/test/acceptance` | acceptation | `validateur_root.feature` + steps (RT-01, RT-02) |

Pas de nouvelle couche, pas de changement de DI, de Bloc ni d'API publique (un code de plus dans `ValidationCodes`).

## Contrats
- Code fermé `missing_root` ajouté aux deux listes (Go, Dart) ; aucun texte brut du fournisseur renvoyé, détail fixe sans valeur reçue.
- Ordre des contrôles : boucle existante sur les composants, puis seulement si elle réussit, `root` absent → `missing_root`. En Go, `Operation.RootPresent` devient toujours vrai sur un succès : le champ est conservé (sans lecteur ailleurs) ou retiré si aucun test ne le lit ; Dart n'a pas d'équivalent.
- Le registre Go et la compensation côté client sont inchangés : un refus du validateur suit déjà le chemin commun (pdr-0056).

## Références
- `product/architecture/agents-protocols.md` (validation côté client, codes fermés), `frontend-screen.md`, `quality.md` : mis à jour à la clôture (le premier l'est par la mise à jour documentaire de Définir).
- Notes `knowledge/` : [genui-migration-to-a2ui-packages] (cas T14), [genui-a2ui-security], [genui-custom-catalog-item].
- `a2ui_core` 0.10.0, `component_model.dart` `checkComponentsUpdate` : le moteur exige `root` après fusion du lot ; le validateur est plus strict (pdr-0102 D1).

## Risques
- Un producteur envoie un delta sans `root` → aucun ne le fait (32 messages vérifiés par script) ; test existant de tous les exemples/journaux en `strict` + un test de non-régression sur les fixtures valides du contrat.
- Dérive Go/Dart → fixture partagée lue par les deux piles via `expected.json`.
- Message accepté par le validateur puis refusé par le moteur pour une autre raison → hors périmètre (pdr-0096 D5).
