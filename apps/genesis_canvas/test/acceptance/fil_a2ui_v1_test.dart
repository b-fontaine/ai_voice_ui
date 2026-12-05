// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

import 'package:flutter_test/flutter_test.dart';

import './step/lapp_est_fermee_et_le_faux_backend_arrete.dart';
import './step/un_faux_backend_local.dart';
import './step/lapp_lancee_sur_ce_backend.dart';
import './step/le_serveur_emet_les_surfaces_de_lacte1.dart';
import './step/je_clique_sur_le_bouton_du_panneau_protocole.dart';
import './step/le_panneau_protocole_affiche_des_messages_de_version.dart';
import './step/aucun_message_nest_refuse.dart';
import './step/aucune_erreur_nest_signalee.dart';
import './step/lapp_lancee_sur_le_scenario_embarque.dart';
import './step/le_scenario_est_entierement_joue.dart';
import './step/les_quatre_cellules_de_lacte1_sont_affichees_comme_avec_le_scenario.dart';
import './step/je_rejoue_le_journal_jusqua_la_moitie.dart';
import './step/le_serveur_emet_un_createsurface_de_version_sur_le_catalogue_genesis.dart';
import './step/aucune_surface_nest_affichee.dart';
import './step/le_panneau_protocole_affiche_un_message.dart';
import './step/le_panneau_protocole_affiche_le_code_de_refus.dart';
import './step/le_serveur_emet_un_createsurface_de_version_avec_des_composants_en_ligne.dart';

void main() {
  group('''L'app parle A2UI v1.0 en direct et rejoue encore les journaux enregistrés en v0.9''', () {
    Future<void> bddTearDown(WidgetTester tester) async {
      await lappEstFermeeEtLeFauxBackendArrete(tester);
    }

    testWidgets(
      '''W-01 Le panneau du protocole montre des messages de version « 1.0 » pendant l'acte 1''',
      (tester) async {
        try {
          await unFauxBackendLocal(tester);
          await lappLanceeSurCeBackend(tester);
          await leServeurEmetLesSurfacesDeLacte1(tester);
          await jeCliqueSurLeBoutonDuPanneauProtocole(tester);
          await lePanneauProtocoleAfficheDesMessagesDeVersion(tester, '1.0');
          await aucunMessageNestRefuse(tester);
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['W-01', 'FR-05'],
    );
    testWidgets(
      '''W-02 Un scénario enregistré en v0.9 se rejoue à l'identique, rejeu de l'acte 4 compris''',
      (tester) async {
        try {
          await lappLanceeSurLeScenarioEmbarque(tester, 'act1-replay-v09');
          await leScenarioEstEntierementJoue(tester);
          await lesQuatreCellulesDeLacte1SontAfficheesCommeAvecLeScenario(
            tester,
            'act1-replay',
          );
          await aucunMessageNestRefuse(tester);
          await jeRejoueLeJournalJusquaLaMoitie(tester);
          await aucunMessageNestRefuse(tester);
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['W-02', 'FR-09'],
    );
    testWidgets(
      '''W-03 Un createSurface v1.0 qui vise le catalogue genesis v1 est refusé en direct''',
      (tester) async {
        try {
          await unFauxBackendLocal(tester);
          await lappLanceeSurCeBackend(tester);
          await leServeurEmetUnCreatesurfaceDeVersionSurLeCatalogueGenesis(
            tester,
            '1.0',
            'v1',
          );
          await aucuneSurfaceNestAffichee(tester);
          await jeCliqueSurLeBoutonDuPanneauProtocole(tester);
          await lePanneauProtocoleAfficheUnMessage(tester, 'refusé');
          await lePanneauProtocoleAfficheLeCodeDeRefus(tester, 'bad_catalog');
          await aucuneErreurNestSignalee(tester);
        } finally {
          await bddTearDown(tester);
        }
      },
      tags: ['W-03', 'FR-05'],
    );
    testWidgets(
      '''W-04 Un createSurface v1.0 qui porte ses composants en ligne est refusé''',
      (tester) async {
        try {
          await unFauxBackendLocal(tester);
          await lappLanceeSurCeBackend(tester);
          await leServeurEmetUnCreatesurfaceDeVersionAvecDesComposantsEnLigne(
            tester,
            '1.0',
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
      tags: ['W-04', 'FR-05'],
    );
  });
}
