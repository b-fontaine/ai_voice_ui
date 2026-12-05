import 'dart:convert';

import 'package:a2ui_flutter/a2ui_flutter.dart' show A2uiSurface;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:genesis_canvas/app/app.dart';
import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

/// Faux paquet d'assets : frontière plateforme, contenu par chemin.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final text = assets[key];
    if (text == null) throw FlutterError('asset absent : $key');
    return ByteData.sublistView(Uint8List.fromList(text.codeUnits));
  }
}

/// Fil A2UI du scénario de test (A2UI 1.0, spec 024).
const A2uiMessages _wire = A2uiMessages();

final String _replay = <String>[
  for (final Map<String, Object?> m in <Map<String, Object?>>[
    _wire.createSurface('kpi'),
    _wire.updateComponents('kpi'),
    _wire.updateDataModel('kpi', <String, Object?>{
      'label': 'Sessions sans crash',
      'value': '99,57 %',
      'trend': '-0,36 pt',
      'threshold': '99,50 %',
      'status': 'risk',
      'statusLabel': 'Risque',
    }),
  ])
    jsonEncode(<String, Object?>{'t_ms': 0, 'message': m}),
  '',
].join('\n');

void main() {
  testWidgets('le texte rendu dans la surface est lisible sur le fond sombre', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      GenesisCanvasApp(
        config: const GenesisConfig(scenario: 'demo'),
        exitHandler: (_) {},
        assetBundle: _FakeBundle(<String, String>{
          'assets/replays/demo.jsonl': _replay,
        }),
        replayDelay: (_) async {},
      ),
    );
    await tester.pump();
    await tester.pump();

    final text = find.descendant(
      of: find.byType(A2uiSurface),
      // La valeur (texte principal du KPI) ; le libellé est volontairement
      // en gris secondaire.
      matching: find.text('99,57 %'),
    );
    expect(text, findsOneWidget);

    // Style effectif : style explicite du Text fusionné avec le
    // DefaultTextStyle hérité du contexte.
    final context = tester.element(text);
    final widget = tester.widget<Text>(text);
    final effective = DefaultTextStyle.of(context).style.merge(widget.style);
    expect(effective.color, isNotNull);
    expect(effective.color!.computeLuminance(), greaterThan(0.5));
  });
}
