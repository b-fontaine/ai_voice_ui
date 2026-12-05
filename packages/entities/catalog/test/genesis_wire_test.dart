import 'package:entity_catalog/entity_catalog.dart';
import 'package:test/test.dart';

void main() {
  test('GenesisWire.v10 : version "1.0", catalogue v2, liaison @path', () {
    expect(GenesisWire.v10.version, '1.0');
    expect(GenesisWire.v10.catalogId, GenesisContract.defaultCatalogId);
    expect(GenesisWire.v10.bindingKey, '@path');
  });

  test(
    'GenesisWire.legacyV09 : version "v0.9", catalogue v1, liaison path',
    () {
      expect(GenesisWire.legacyV09.version, 'v0.9');
      expect(GenesisWire.legacyV09.catalogId, GenesisContract.legacyCatalogId);
      expect(GenesisWire.legacyV09.bindingKey, 'path');
    },
  );

  test('égalité par valeur', () {
    const GenesisWire same = GenesisWire(
      version: '1.0',
      catalogId: GenesisContract.defaultCatalogId,
      bindingKey: '@path',
    );
    expect(same, GenesisWire.v10);
    expect(same.hashCode, GenesisWire.v10.hashCode);
    expect(GenesisWire.v10, isNot(GenesisWire.legacyV09));
    expect(
      const GenesisWire(
        version: 'v0.9',
        catalogId: 'urn:x',
        bindingKey: 'path',
      ),
      isNot(GenesisWire.legacyV09),
    );
  });
}
