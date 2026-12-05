// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:flutter_test/flutter_test.dart';

import './step/un_faux_backend_local.dart';
import './step/lapp_lancee_sur_ce_backend.dart';
import './step/lapp_est_fermee_et_le_faux_backend_arrete.dart';
import './step/le_serveur_emet_un_createsurface_de_version.dart';
import './step/aucune_surface_nest_affichee.dart';
import './step/je_clique_sur_le_bouton_du_panneau_protocole.dart';
import './step/le_panneau_protocole_affiche_un_message.dart';
import './step/le_panneau_protocole_affiche_le_code_de_refus.dart';
import './step/aucune_erreur_nest_signalee.dart';
import './step/le_serveur_emet_un_createsurface_v10_avec_le_champ_inconnu.dart';

void main() {
  group('''Le moteur de rendu refuse ce qui n'est pas de l'A2UI v1.0 en direct, et le refus se voit au panneau du protocole''', () {
    Future<void> bddSetUp(WidgetTester tester) async {
      await unFauxBackendLocal(tester);
      await lappLanceeSurCeBackend(tester);
    }

    Future<void> bddTearDown(WidgetTester tester) async {
      await lappEstFermeeEtLeFauxBackendArrete(tester);
    }

    testWidgets(
      '''E-01 Un message A2UI de version « v0.9 » reçu en direct est refusé et le refus se voit au panneau''',
      (tester) async {
        try {
          await bddSetUp(tester);
          await leServeurEmetUnCreatesurfaceDeVersion(tester, 'v0.9');
          await aucuneSurfaceNestAffichee(tester);
          await jeCliqueSurLeBoutonDuPanneauProtocole(tester);
          await lePanneauProtocoleAfficheUnMessage(tester, 'refusé');
          await lePanneauProtocoleAfficheLeCodeDeRefus(tester, 'bad_version');
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['E-01', 'FR-05'],
    );
    testWidgets(
      '''E-02 Un createSurface avec un champ inconnu est refusé et le refus se voit au panneau''',
      (tester) async {
        try {
          await bddSetUp(tester);
          await leServeurEmetUnCreatesurfaceV10AvecLeChampInconnu(
            tester,
            'extra',
          );
          await aucuneSurfaceNestAffichee(tester);
          await jeCliqueSurLeBoutonDuPanneauProtocole(tester);
          await lePanneauProtocoleAfficheUnMessage(tester, 'refusé');
          await lePanneauProtocoleAfficheLeCodeDeRefus(tester, 'bad_operation');
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['E-02', 'FR-05'],
    );
  });
}
