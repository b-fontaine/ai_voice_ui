import 'package:feature_protocol_feed/feature_protocol_feed.dart'
    show ProtocolOperation;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/keys.dart';
import '../support/session_harness.dart';
import '../support/wire_harness.dart';

/// Usage: le panneau protocole affiche des messages de version {'1.0'}
///
/// Le panneau montre le corps de chaque opération, sans la clé `version` :
/// chaque `createSurface` et chaque `updateComponents` qu'il retient doit
/// porter les marques de [version] ([WireMarks] : catalogue cité, clé de la
/// liaison `data`), et aucun les marques d'une autre version. Le panneau est
/// déplié : ses entrées visibles sont aussi contrôlées.
Future<void> lePanneauProtocoleAfficheDesMessagesDeVersion(
  WidgetTester tester,
  String version,
) async {
  final expected = WireMarks.of(version);
  final other = WireMarks.of(version == '1.0' ? 'v0.9' : '1.0');
  await SessionHarness.waitFor(
    tester,
    find.byWidgetPredicate((widget) {
      final key = widget.key;
      return key is ValueKey<String> && key.value.startsWith('protocol-json-');
    }),
    'le panneau protocole déplié ne montre aucun message',
  );
  final entries = WireHarness.panelEntries(tester);
  final marked = entries
      .where(
        (e) =>
            e.operation == ProtocolOperation.createSurface ||
            e.operation == ProtocolOperation.updateComponents,
      )
      .toList();
  expect(
    marked.map((e) => e.operation).toSet(),
    containsAll(<ProtocolOperation>[
      ProtocolOperation.createSurface,
      ProtocolOperation.updateComponents,
    ]),
    reason:
        'le panneau doit retenir au moins un createSurface et un '
        'updateComponents pour montrer la version du fil',
  );
  final wrong = <String>[
    for (final e in marked)
      if (WireMarks.versionOf(e) != version)
        '#${e.index} ${e.operation.name} · ${e.surfaceId} '
            '(version lue : ${WireMarks.versionOf(e) ?? 'aucune'}) : ${e.json}',
  ];
  expect(
    wrong,
    isEmpty,
    reason:
        'le panneau protocole doit montrer des messages de version '
        '« $version » (catalogue ${expected.catalogId}, liaison '
        '${expected.binding}…), or ces messages ne le sont pas :\n'
        '${wrong.join('\n')}',
  );
  final visible = find
      .descendant(
        of: find.byKey(AcceptanceKeys.protocolPanel),
        matching: find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('protocol-json-');
        }),
      )
      .evaluate()
      .map((element) => (element.widget as Text).data ?? '')
      .toList();
  final shownWrong = visible
      .where(
        (json) =>
            json.contains(other.binding) ||
            (json.contains('"catalogId":') &&
                !json.contains('"catalogId":"${expected.catalogId}"')),
      )
      .toList();
  expect(
    shownWrong,
    isEmpty,
    reason:
        'des entrées visibles du panneau ne sont pas de version « $version » : '
        '$shownWrong',
  );
}
