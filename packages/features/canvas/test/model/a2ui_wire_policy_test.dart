import 'package:entity_catalog/entity_catalog.dart';
import 'package:feature_canvas/feature_canvas.dart';
import 'package:flutter_test/flutter_test.dart';

/// Invariants de la politique de version du fil A2UI (spec 024, C3).
void main() {
  group('A2uiWirePolicy.recorded', () {
    test('refuse une liste vide de formes admises', () {
      expect(
        () => A2uiWirePolicy.recorded(const <GenesisWire>[]),
        throwsArgumentError,
      );
    });

    test('refuse deux formes de même version', () {
      expect(
        () => A2uiWirePolicy.recorded(const <GenesisWire>[
          GenesisWire.v10,
          GenesisWire(
            version: '1.0',
            catalogId: 'https://exemple.test/catalogs/genesis/v2',
            bindingKey: '@path',
          ),
        ]),
        throwsArgumentError,
      );
    });

    test('garde une copie non modifiable des formes admises', () {
      final List<GenesisWire> source = <GenesisWire>[GenesisWire.v10];
      final RecordedWirePolicy policy =
          A2uiWirePolicy.recorded(source) as RecordedWirePolicy;

      source.add(GenesisWire.legacyV09);

      expect(policy.admitted, <GenesisWire>[GenesisWire.v10]);
      expect(
        () => policy.admitted.add(GenesisWire.legacyV09),
        throwsUnsupportedError,
      );
    });

    test('versions : celles des formes admises', () {
      expect(
        A2uiWirePolicy.recorded(const <GenesisWire>[
          GenesisWire.v10,
          GenesisWire.legacyV09,
        ]).versions,
        <String>{GenesisWire.v10.version, GenesisWire.legacyV09.version},
      );
    });
  });

  test('A2uiWirePolicy.live : versions, la seule forme admise', () {
    expect(const A2uiWirePolicy.live(GenesisWire.v10).versions, <String>{
      GenesisWire.v10.version,
    });
  });
}
