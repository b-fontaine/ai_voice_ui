// Génère les assets de rejeu `apps/genesis_canvas/assets/replays/act1-replay.jsonl`
// `act2-replay.jsonl`, `act3-replay.jsonl` et `crashlist-replay.jsonl` à partir des exemples du contrat (artefacts dérivés,
// A5d), ainsi que `act1-replay-v09.jsonl` (`--contract v1`, spec 024, C4).
//
//   dart run tool/gen_replay.dart [--scenario act1|act2|act3|crashlist] [--out <fichier>]
//       [--contract v2|v1] [--catalog-id <id>]
//
// `--contract` choisit le contrat `contracts/a2ui/genesis/<v>` et donc la
// version A2UI des messages : `v2` (A2UI 1.0, défaut) ou `v1` (A2UI v0.9,
// journaux enregistrés). Sans `--catalog-id`, l'identifiant de catalogue est
// celui du contrat choisi.
//
// `--scenario` vaut `act1` par défaut. `act2` : l'acte 1, les
// `updateDataModel` du tour de transformation, puis la création de la Barre
// d'actions. `act3` : l'acte 2 puis le résultat de « Bloquer la release ».
// `crashlist` : l'acte 1 puis la surface `crashes` (liste des crashs, 012).

// Sans `--out`, écrit sur la sortie standard.
import 'dart:io';

import 'package:testing_backend_fakes/testing_backend_fakes.dart';

Future<void> main(List<String> args) async {
  String? out;
  var scenario = 'act1';
  String? catalogId;
  var contract = GenesisContractDir.v2;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--out':
        out = args[++i];
      case '--scenario':
        scenario = args[++i];
      case '--catalog-id':
        catalogId = args[++i];
      case '--contract':
        final name = args[++i];
        final chosen = GenesisContractDir.byDir(name);
        if (chosen == null) {
          stderr.writeln('Contrat inconnu : $name (v2 ou v1)');
          exitCode = 64;
          return;
        }
        contract = chosen;
      default:
        stderr.writeln('Option inconnue : ${args[i]}');
        exitCode = 64;
        return;
    }
  }
  final String content;
  switch (scenario) {
    case 'act1':
      content = await ContractFixtures.act1ReplayJsonl(
        catalogId: catalogId,
        contract: contract,
      );
    case 'act2':
      content = await ContractFixtures.act2ReplayJsonl(
        catalogId: catalogId,
        contract: contract,
      );
    case 'act3':
      content = await ContractFixtures.act3ReplayJsonl(
        catalogId: catalogId,
        contract: contract,
      );
    case 'crashlist':
      content = await ContractFixtures.crashlistReplayJsonl(
        catalogId: catalogId,
        contract: contract,
      );
    default:
      stderr.writeln(
        'Scénario inconnu : $scenario (act1, act2, act3 ou crashlist)',
      );
      exitCode = 64;
      return;
  }
  if (out == null) {
    stdout.write(content);
  } else {
    File(out).writeAsStringSync(content);
  }
}
