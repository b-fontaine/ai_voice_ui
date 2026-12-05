import 'package:feature_canvas/feature_canvas.dart' show CanvasBloc;
import 'package:feature_protocol_feed/feature_protocol_feed.dart'
    show ProtocolFeedBloc;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart' show ReadContext;
import 'package:flutter_test/flutter_test.dart';

import '../support/page_rig.dart';

import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

/// Fil A2UI des messages de test (A2UI 1.0, spec 024).
const A2uiMessages _wire = A2uiMessages();

/// Message accepté par le validateur du client puis refusé par le moteur
/// A2UI (spec 022, points 4 et 5 ; pdr-0096 D5).
///
/// Cas réel, sans injection hors gate : un `updateComponents` dont aucun
/// composant ne porte l'id `root`. `GenesisMessageValidator` (portage du Go)
/// ne contrôle pas la racine du graphe ; `a2ui_core` en `ValidationConfig.
/// strict` le refuse (`Missing root component`).
void main() {
  Map<String, Object?> create(String id) => <String, Object?>{
    'version': _wire.version,
    'createSurface': <String, Object?>{
      'surfaceId': id,
      'catalogId': rigCatalog,
    },
  };

  Map<String, Object?> componentsWithoutRoot(String id) => <String, Object?>{
    'version': _wire.version,
    'updateComponents': <String, Object?>{
      'surfaceId': id,
      'components': <Object?>[
        <String, Object?>{
          'id': 'main',
          'component': 'KeyIndicator',
          'data': _wire.binding('/$id'),
        },
      ],
    },
  };

  Future<void> pumpMessages(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  testWidgets('accepté par le validateur, refusé par le moteur : le canevas '
      'garde le squelette, une ligne d\'erreur, « accepté » au panneau', (
    tester,
  ) async {
    final rig = PageRig(tester);
    await rig.mount(tester);
    await rig.start(tester);

    rig.receive(create('kpi'));
    await pumpMessages(tester);
    expect(rig.errors.toString(), isEmpty);

    rig.receive(componentsWithoutRoot('kpi'));
    await pumpMessages(tester);

    // Le panneau montre les deux messages « acceptés » (le validateur les a
    // laissés passer) : pas de compensation (pdr-0096 D5).
    final feed = rig.context.read<ProtocolFeedBloc>().state;
    expect(feed.entries, hasLength(2));
    expect(feed.entries.map((e) => e.accepted), <bool>[true, true]);
    expect(find.text('refusé'), findsNothing);

    // Une seule ligne sur `errorSink`, celle de l'observateur du moteur.
    final List<String> lines = rig.errors
        .toString()
        .split('\n')
        .where((String l) => l.isNotEmpty)
        .toList();
    expect(lines, hasLength(1));
    expect(lines.single, startsWith('Erreur du moteur A2UI : '));

    // Le canevas ne change pas : la cellule reste au squelette, jamais vide.
    final canvas = rig.context.read<CanvasBloc>().state;
    expect(canvas.surfaceIds, <String>['kpi']);
    expect(find.byKey(const Key('surface-kpi')), findsOneWidget);
    expect(find.byKey(const Key('skeleton-kpi')), findsOneWidget);
  });
}
