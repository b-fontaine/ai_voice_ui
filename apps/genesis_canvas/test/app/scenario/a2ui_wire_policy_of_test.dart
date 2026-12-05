import 'package:entity_catalog/entity_catalog.dart';
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:genesis_canvas/app/scenario/a2ui_wire_policy_of.dart';

/// La politique de version du gate suit la source (spec 024, C3).
void main() {
  test('source vivante : A2UI 1.0 seul, catalogue de la configuration', () {
    const GenesisConfig config = GenesisConfig(
      catalogId: 'https://exemple.test/catalogs/genesis/v2',
    );

    expect(
      a2uiWirePolicyOf(config, recorded: false),
      const A2uiWirePolicy.live(
        GenesisWire(
          version: '1.0',
          catalogId: 'https://exemple.test/catalogs/genesis/v2',
          bindingKey: '@path',
        ),
      ),
    );
  });

  test('sans configuration du catalogue : genesis v2 par défaut', () {
    expect(
      a2uiWirePolicyOf(const GenesisConfig(), recorded: false),
      const A2uiWirePolicy.live(GenesisWire.v10),
    );
  });

  test('scénario embarqué : journal enregistré, 1.0 ou v0.9 verrouillé par '
      'son premier message', () {
    expect(
      a2uiWirePolicyOf(const GenesisConfig(), recorded: true),
      const A2uiWirePolicy.recorded(<GenesisWire>[
        GenesisWire.v10,
        GenesisWire.legacyV09,
      ]),
    );
  });
}
