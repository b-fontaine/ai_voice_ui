import 'genesis_contract.dart';

/// Forme du fil A2UI attendue par le validateur : `version` exacte de
/// l'enveloppe, `catalogId` exigé par `createSurface` et clé de la liaison de
/// donnée d'un composant (`{"@path": …}` en 1.0, `{"path": …}` en v0.9).
///
/// Valeur immuable, égalité par valeur. [v10] est le fil émis et lu en direct
/// (spec 024, C1) ; [legacyV09] ne sert qu'à relire les journaux enregistrés
/// en v0.9 (C3).
final class GenesisWire {
  const GenesisWire({
    required this.version,
    required this.catalogId,
    required this.bindingKey,
  });

  /// A2UI 1.0, catalogue `genesis` v2, liaison `@path`.
  static const GenesisWire v10 = GenesisWire(
    version: '1.0',
    catalogId: GenesisContract.defaultCatalogId,
    bindingKey: '@path',
  );

  /// A2UI v0.9 (journaux enregistrés), catalogue `genesis` v1, liaison `path`.
  static const GenesisWire legacyV09 = GenesisWire(
    version: 'v0.9',
    catalogId: GenesisContract.legacyCatalogId,
    bindingKey: 'path',
  );

  /// Valeur exacte du champ `version` de chaque enveloppe.
  final String version;

  /// Identifiant de catalogue exigé par `createSurface`.
  final String catalogId;

  /// Unique clé de l'objet de liaison `data` d'un composant.
  final String bindingKey;

  @override
  bool operator ==(Object other) =>
      other is GenesisWire &&
      other.version == version &&
      other.catalogId == catalogId &&
      other.bindingKey == bindingKey;

  @override
  int get hashCode => Object.hash(version, catalogId, bindingKey);

  @override
  String toString() =>
      'GenesisWire(version: $version, catalogId: $catalogId, '
      'bindingKey: $bindingKey)';
}
