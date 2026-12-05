import 'package:flutter_test/flutter_test.dart';

import '../support/acte4_harness.dart';
import 'je_place_le_curseur_au_milieu.dart';

/// Usage: je rejoue le journal jusqu'à la moitié
///
/// Acte 4 sur le journal du scénario : « Lecture », « Pause », puis un appui
/// au milieu du curseur (un seul seek). Le gate repasse sur les messages
/// rejoués jusqu'à ce point (pdr-0066 : mêmes verdicts).
Future<void> jeRejoueLeJournalJusquaLaMoitie(WidgetTester tester) async {
  await Acte4Harness.press(tester, ReplayKeys.play);
  await Acte4Harness.press(tester, ReplayKeys.play);
  await jePlaceLeCurseurAuMilieu(tester);
  await Acte4Harness.settle(tester);
  Acte4Harness.ensureSemantics(tester);
  try {
    expect(
      Acte4Harness.position(tester),
      closeTo(50, 5),
      reason: 'le curseur du rejeu doit être au milieu du journal',
    );
  } finally {
    Acte4Harness.releaseSemantics();
  }
}
