import 'package:a2ui_flutter/a2ui_flutter.dart' show CatalogImplementation;
import 'package:entity_catalog/entity_catalog.dart';
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/a2ui/a2ui_wire_policy_of.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';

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
      A2uiWirePolicy.recorded(const <GenesisWire>[
        GenesisWire.v10,
        GenesisWire.legacyV09,
      ]),
    );
  });

  // Une seule source de l'id du catalogue : la politique (revue 024, R2).
  group('genesisCatalogsOf', () {
    const String otherId = 'https://exemple.test/catalogs/genesis/v2';

    test('source vivante : un seul catalogue, celui de la configuration', () {
      final List<CatalogImplementation> catalogs = genesisCatalogsOf(
        a2uiWirePolicyOf(
          const GenesisConfig(catalogId: otherId),
          recorded: false,
        ),
      );

      expect(catalogs.map((CatalogImplementation c) => c.id).toList(), <String>[
        otherId,
      ]);
    });

    test('scénario embarqué : les catalogues des formes admises, quel que '
        'soit le catalogue de la configuration', () {
      final RecordedWirePolicy policy = a2uiWirePolicyOf(
        const GenesisConfig(catalogId: otherId),
        recorded: true,
      ) as RecordedWirePolicy;

      expect(
        genesisCatalogsOf(policy)
            .map((CatalogImplementation c) => c.id)
            .toList(),
        policy.admitted.map((GenesisWire w) => w.catalogId).toList(),
      );
    });
  });
}
