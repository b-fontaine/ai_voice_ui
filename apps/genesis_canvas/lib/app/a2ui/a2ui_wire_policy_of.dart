import 'package:a2ui_flutter/a2ui_flutter.dart' show CatalogImplementation;
import 'package:entity_catalog/entity_catalog.dart';
import 'package:feature_canvas/feature_canvas.dart';

import '../config/genesis_config.dart';

/// Politique de version du fil A2UI selon la source (spec 024, C3).
///
/// Source vivante ([recorded] faux, rejeu de l'acte 4 compris) : exactement
/// A2UI 1.0 sur le catalogue de la configuration ([GenesisConfig.catalogId],
/// `genesis` v2 par défaut). Scénario embarqué ([recorded] vrai, mode
/// capture, rejeu compris) : journal enregistré en A2UI 1.0 ou v0.9 (contrat
/// `genesis` v1), sur les catalogues du contrat avec lesquels il a été dérivé.
A2uiWirePolicy a2uiWirePolicyOf(
  GenesisConfig config, {
  required bool recorded,
}) => recorded
    ? A2uiWirePolicy.recorded(const <GenesisWire>[
        GenesisWire.v10,
        GenesisWire.legacyV09,
      ])
    : A2uiWirePolicy.live(
        GenesisWire(
          version: GenesisWire.v10.version,
          catalogId: config.catalogId,
          bindingKey: GenesisWire.v10.bindingKey,
        ),
      );

/// Catalogues du moteur pour [policy] : un par forme admise, sous l'id de
/// catalogue que le validateur exige de cette forme (une seule source de
/// l'id). Une forme A2UI 1.0 donne `genesis` v2 ([genesisCatalog]) ; la forme
/// héritée [GenesisWire.legacyV09], `genesis` v1 ([genesisCatalogV09]).
List<CatalogImplementation> genesisCatalogsOf(A2uiWirePolicy policy) =>
    <CatalogImplementation>[
      for (final GenesisWire wire in switch (policy) {
        LiveWirePolicy(:final GenesisWire wire) => <GenesisWire>[wire],
        RecordedWirePolicy(:final List<GenesisWire> admitted) => admitted,
      })
        _catalogOf(wire),
    ];

CatalogImplementation _catalogOf(GenesisWire wire) {
  if (wire.version == GenesisWire.v10.version) {
    return genesisCatalog(catalogId: wire.catalogId);
  }
  if (wire == GenesisWire.legacyV09) return genesisCatalogV09();
  throw ArgumentError.value(wire, 'wire', 'aucun catalogue genesis');
}
