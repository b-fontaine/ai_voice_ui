import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:flutter/widgets.dart' show ValueKey;
import 'package:flutter_test/flutter_test.dart';

import '../support/keys.dart';

/// Usage: aucune surface n'est affichée
///
/// Ni cellule, ni squelette, ni moteur : un message refusé ne laisse rien.
Future<void> aucuneSurfaceNestAffichee(WidgetTester tester) async {
  for (final id in AcceptanceKeys.act1Surfaces) {
    expect(
      find.byKey(AcceptanceKeys.surface(id)),
      findsNothing,
      reason: 'la surface $id ne doit pas être affichée',
    );
    expect(find.byKey(AcceptanceKeys.skeleton(id)), findsNothing);
  }
  // Contrôle générique : aucune cellule ni squelette, quel que soit l'id.
  expect(
    find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          RegExp(r'^(surface|skeleton)-')
              .hasMatch((w.key! as ValueKey<String>).value),
    ),
    findsNothing,
    reason: 'aucune cellule ni squelette ne doit être affiché',
  );
  expect(find.byType(A2uiSurface), findsNothing);
}
