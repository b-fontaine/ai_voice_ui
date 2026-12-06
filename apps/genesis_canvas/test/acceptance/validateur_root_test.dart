// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:flutter_test/flutter_test.dart';

import './step/un_faux_backend_local.dart';
import './step/lapp_lancee_sur_ce_backend.dart';
import './step/lapp_est_fermee_et_le_faux_backend_arrete.dart';
import './step/le_serveur_emet_un_createsurface_v10_puis_un_updatecomponents_composant_root.dart';
import './step/aucune_surface_nest_affichee.dart';
import './step/je_clique_sur_le_bouton_du_panneau_protocole.dart';
import './step/le_panneau_protocole_affiche_un_message.dart';
import './step/le_panneau_protocole_affiche_le_code_de_refus.dart';
import './step/aucune_erreur_nest_signalee.dart';
import './step/la_surface_est_affichee.dart';
import './step/aucun_message_nest_refuse.dart';

void main() {
  group('''Un updateComponents sans composant root est refusé par le validateur et le refus se voit au panneau du protocole''', () {
    Future<void> bddSetUp(WidgetTester tester) async {
      await unFauxBackendLocal(tester);
      await lappLanceeSurCeBackend(tester);
    }

    Future<void> bddTearDown(WidgetTester tester) async {
      await lappEstFermeeEtLeFauxBackendArrete(tester);
    }

    testWidgets(
      '''RT-01 Un updateComponents sans composant root est refusé, la surface est retirée et le refus se voit au panneau''',
      (tester) async {
        try {
          await bddSetUp(tester);
          await leServeurEmetUnCreatesurfaceV10PuisUnUpdatecomponentsComposantRoot(
            tester,
            'sans',
          );
          await aucuneSurfaceNestAffichee(tester);
          await jeCliqueSurLeBoutonDuPanneauProtocole(tester);
          await lePanneauProtocoleAfficheUnMessage(tester, 'refusé');
          await lePanneauProtocoleAfficheLeCodeDeRefus(tester, 'missing_root');
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['RT-01', 'FR-05'],
    );
    testWidgets(
      '''RT-02 Un updateComponents avec composant root reste accepté''',
      (tester) async {
        try {
          await bddSetUp(tester);
          await leServeurEmetUnCreatesurfaceV10PuisUnUpdatecomponentsComposantRoot(
            tester,
            'avec',
          );
          await laSurfaceEstAffichee(tester, 'crashes');
          await jeCliqueSurLeBoutonDuPanneauProtocole(tester);
          await lePanneauProtocoleAfficheUnMessage(tester, 'accepté');
          await aucunMessageNestRefuse(tester);
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['RT-02', 'FR-05'],
    );
  });
}
