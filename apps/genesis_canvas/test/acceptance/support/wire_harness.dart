import 'package:feature_protocol_feed/feature_protocol_feed.dart'
    show ProtocolEntry, ProtocolFeedBloc, ProtocolOperation;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'acte4_harness.dart';
import 'client_a2ui_messages.dart';
import 'harness.dart';
import 'keys.dart';

/// Marques d'une version du fil A2UI telles que le panneau du protocole les
/// montre. Le panneau affiche le corps de chaque opération, sans la clé
/// `version` (`ProtocolFeedBloc._compactJson`) : la version s'y lit au
/// catalogue cité par `createSurface` et à la clé de la liaison `data` des
/// composants (spec 024, `plan.md` § Contrats et choix C1).
final class WireMarks {
  const WireMarks({required this.catalogId, required this.bindingKey});

  /// `catalogId` que porte un `createSurface` de cette version.
  final String catalogId;

  /// Clé de la liaison au modèle de données (`path` en v0.9, `@path` en 1.0).
  final String bindingKey;

  /// Liaison écrite telle que le JSON compact du panneau la montre.
  String get binding => '"data":{"$bindingKey":';

  static WireMarks of(String version) => switch (version) {
    '1.0' => WireMarks(
      catalogId: ClientA2uiMessages.genesisCatalogId('v2'),
      bindingKey: '@path',
    ),
    'v0.9' => WireMarks(
      catalogId: ClientA2uiMessages.genesisCatalogId('v1'),
      bindingKey: 'path',
    ),
    _ => throw ArgumentError.value(version, 'version', 'version inconnue'),
  };

  /// Version dont [entry] porte les marques, ou `null` si l'entrée n'en
  /// porte aucune (`updateDataModel`, `deleteSurface`).
  static String? versionOf(ProtocolEntry entry) {
    for (final String version in const <String>['1.0', 'v0.9']) {
      final WireMarks marks = WireMarks.of(version);
      final bool matches = switch (entry.operation) {
        ProtocolOperation.createSurface => entry.json.contains(
          '"catalogId":"${marks.catalogId}"',
        ),
        ProtocolOperation.updateComponents => entry.json.contains(
          marks.binding,
        ),
        _ => false,
      };
      if (matches) return version;
    }
    return null;
  }
}

/// État partagé entre les étapes des scénarios du fil A2UI v1.0 (spec 024,
/// W-01 à W-04).
class WireHarness {
  WireHarness._();

  /// Sortie d'erreurs de l'app en mode scénario : « Message A2UI refusé :
  /// <code> » à chaque refus, « Rejeu impossible : … » si l'asset manque.
  static StringBuffer errors = StringBuffer();

  /// Scénario embarqué en cours (W-02), pour le relancer après la référence.
  static String? scenario;

  /// Lance l'app réelle sur le scénario embarqué [name], erreurs captées.
  static Future<void> launchScenario(WidgetTester tester, String name) async {
    errors = StringBuffer();
    scenario = name;
    await Harness.launch(tester, scenario: name, errorSink: errors);
  }

  /// Démonte l'app courante puis lance [name] (le même `State` serait sinon
  /// réutilisé avec l'ancien scénario).
  static Future<void> relaunchScenario(WidgetTester tester, String name) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await launchScenario(tester, name);
  }

  /// Joue le scénario jusqu'au bout (rejeu sans attente, frontière « temps »).
  static Future<void> playToEnd(WidgetTester tester) async {
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 30),
    );
  }

  /// Entrées que retient le panneau du protocole (toutes, pas seulement les
  /// dernières montrées), lues sur le Bloc qui le nourrit.
  static List<ProtocolEntry> panelEntries(WidgetTester tester) {
    final Finder panel = find.byKey(AcceptanceKeys.protocolPanel);
    expect(panel, findsOneWidget, reason: 'panneau du protocole introuvable');
    return BlocProvider.of<ProtocolFeedBloc>(tester.element(panel))
        .state
        .entries;
  }

  /// Photographie des quatre cellules de l'acte 1 : textes, squelette, état
  /// neutre (le panneau du protocole est exclu : son JSON dépend de la
  /// version du fil).
  static Map<String, Object?> act1Cells(WidgetTester tester) {
    final Map<String, Object?> surfaces =
        Acte4Harness.snapshot(tester)['surfaces']! as Map<String, Object?>;
    return <String, Object?>{
      for (final String id in AcceptanceKeys.act1Surfaces)
        if (surfaces[id] case final Map<String, Object?> cell)
          id: <String, Object?>{
            'texts': cell['texts'],
            'skeleton': cell['skeleton'],
            'neutral': cell['neutral'],
          },
    };
  }
}
