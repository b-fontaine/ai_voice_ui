/// Messages A2UI bruts au format du fil de Genesis Canvas, partagés par les
/// tests (spec 024, P7) : la version, le catalogue et la clé de liaison
/// viennent d'une [GenesisWire] au lieu d'être écrits en dur dans chaque test.
library;

import 'package:entity_catalog/entity_catalog.dart';

/// Fabrique de messages A2UI bruts (`Map` JSON) pour une forme du fil.
///
/// Par défaut [GenesisWire.v10] (A2UI 1.0, catalogue `genesis` v2, liaison
/// `@path`) ; [GenesisWire.legacyV09] pour les tests qui rejouent
/// volontairement un journal v0.9. Chaque appel rend une copie neuve et
/// modifiable : un test peut y ajouter une clé hors contrat.
final class A2uiMessages {
  const A2uiMessages([this.wire = GenesisWire.v10]);

  /// Forme du fil : version, catalogue par défaut et clé de liaison.
  final GenesisWire wire;

  /// Valeur du champ `version` de chaque enveloppe.
  String get version => wire.version;

  /// `createSurface` ; [catalogId] remplace le catalogue de [wire].
  Map<String, Object?> createSurface(
    String surfaceId, {
    String? catalogId,
    bool sendDataModel = false,
  }) => _envelope('createSurface', <String, Object?>{
    'surfaceId': surfaceId,
    'catalogId': catalogId ?? wire.catalogId,
    'sendDataModel': sendDataModel,
  });

  /// Objet de liaison d'un composant : `{"@path": path}` en 1.0,
  /// `{"path": path}` en v0.9.
  Map<String, Object?> binding(String path) => <String, Object?>{
    wire.bindingKey: path,
  };

  /// `updateComponents` : par défaut un seul composant `root` de type
  /// [component] lié à `/<surfaceId>` ; [components] remplace cette liste.
  Map<String, Object?> updateComponents(
    String surfaceId, {
    String component = 'KeyIndicator',
    List<Map<String, Object?>>? components,
  }) => _envelope('updateComponents', <String, Object?>{
    'surfaceId': surfaceId,
    'components':
        components ??
        <Object?>[
          <String, Object?>{
            'id': 'root',
            'component': component,
            'data': binding('/$surfaceId'),
          },
        ],
  });

  /// `updateDataModel` de [value] (toujours présente) à [path], par défaut
  /// l'objet entier `/<surfaceId>`.
  Map<String, Object?> updateDataModel(
    String surfaceId,
    Object? value, {
    String? path,
  }) => _envelope('updateDataModel', <String, Object?>{
    'surfaceId': surfaceId,
    'path': path ?? '/$surfaceId',
    'value': value,
  });

  /// `deleteSurface`.
  Map<String, Object?> deleteSurface(String surfaceId) =>
      _envelope('deleteSurface', <String, Object?>{'surfaceId': surfaceId});

  Map<String, Object?> _envelope(String operation, Map<String, Object?> body) =>
      <String, Object?>{'version': wire.version, operation: body};
}
