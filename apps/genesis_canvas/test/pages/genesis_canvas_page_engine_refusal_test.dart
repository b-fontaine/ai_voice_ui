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
/// Cas réel, sans injection hors gate : un `updateComponents` avec un composant
/// orphelin, non atteignable depuis `root`. `GenesisMessageValidator` (portage
/// du Go) ne contrôle pas l'accessibilité depuis la racine ; `a2ui_core` en
/// `ValidationConfig.strict` le refuse (« not reachable from 'root' »).
///
/// Un `updateComponents` sans `root` est au contraire refusé par le validateur
/// (`missing_root`, spec 026) : le moteur ne le reçoit pas.
void main() {
  Map<String, Object?> create(String id) => <String, Object?>{
    'version': _wire.version,
    'createSurface': <String, Object?>{
      'surfaceId': id,
      'catalogId': rigCatalog,
    },
  };

  Map<String, Object?> componentsWithOrphan(String id) => <String, Object?>{
    'version': _wire.version,
    'updateComponents': <String, Object?>{
      'surfaceId': id,
      'components': <Object?>[
        <String, Object?>{
          'id': 'root',
          'component': 'KeyIndicator',
          'data': _wire.binding('/$id'),
        },
        <String, Object?>{
          'id': 'orphelin',
          'component': 'KeyIndicator',
          'data': _wire.binding('/$id'),
        },
      ],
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

  testWidgets('composant orphelin accepté par le validateur, refusé par le '
      'moteur : le canevas '
      'garde le squelette, une ligne d\'erreur, « accepté » au panneau', (
    tester,
  ) async {
    final rig = PageRig(tester);
    await rig.mount(tester);
    await rig.start(tester);

    rig.receive(create('kpi'));
    await pumpMessages(tester);
    expect(rig.errors.toString(), isEmpty);

    rig.receive(componentsWithOrphan('kpi'));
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
    expect(lines.single, contains("not reachable from 'root'"));

    // Le canevas ne change pas : la cellule reste au squelette, jamais vide.
    final canvas = rig.context.read<CanvasBloc>().state;
    expect(canvas.surfaceIds, <String>['kpi']);
    expect(find.byKey(const Key('surface-kpi')), findsOneWidget);
    expect(find.byKey(const Key('skeleton-kpi')), findsOneWidget);
  });

  testWidgets('sans root : refusé par le validateur, le moteur ne reçoit rien, '
      'surface retirée par la compensation', (tester) async {
    final rig = PageRig(tester);
    await rig.mount(tester);
    await rig.start(tester);

    rig.receive(create('kpi'));
    await pumpMessages(tester);
    expect(find.byKey(const Key('skeleton-kpi')), findsOneWidget);
    rig.receive(componentsWithoutRoot('kpi'));
    await pumpMessages(tester);

    final feed = rig.context.read<ProtocolFeedBloc>().state;
    expect(feed.entries.map((e) => e.accepted), <bool>[true, false]);
    expect(feed.entries.last.rejectionCode, 'missing_root');

    // Aucune ligne du moteur : le message refusé ne lui est pas transmis.
    expect(rig.errors.toString(), isNot(contains('Erreur du moteur A2UI')));

    // Compensation (pdr-0056) : la surface est retirée.
    expect(find.byKey(const Key('surface-kpi')), findsNothing);
    expect(find.byKey(const Key('skeleton-kpi')), findsNothing);
  });
}
