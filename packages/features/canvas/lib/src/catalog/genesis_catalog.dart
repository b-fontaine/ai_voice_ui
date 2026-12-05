import 'package:a2ui_core/a2ui_core.dart' show A2uiProtocolVersion;
import 'package:a2ui_flutter/a2ui_flutter.dart'
    show CatalogImplementation, ComponentImplementation;
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;

import 'action_bar.dart';
import 'crash_list.dart';
import 'key_indicator.dart';
import 'release_checklist.dart';
import 'review_sentiment.dart';
import 'trend_chart.dart';

/// Catalogue fermé `genesis` (pdr-0053) en A2UI 1.0 : les 6 composants du
/// contrat `genesis/v2`, dans l'ordre de `GenesisContract.components`, liés
/// par `{"@path"}`.
///
/// Le catalogue déclare `protocolVersion` 1.0 : le moteur n'y crée que des
/// surfaces 1.0 (`isCatalogVersionCompatible`).
///
/// [catalogId] vient de la configuration de l'app (`GENESIS_CATALOG_ID`).
CatalogImplementation genesisCatalog({
  String catalogId = GenesisContract.defaultCatalogId,
}) => CatalogImplementation(
  id: catalogId,
  protocolVersion: A2uiProtocolVersion.v1_0,
  components: _components(A2uiProtocolVersion.v1_0),
);

/// Catalogue `genesis` en A2UI v0.9 (contrat `genesis/v1`, liaison
/// `{"path"}`), pour relire les journaux enregistrés avant la spec 024 (C3).
///
/// Il ne déclare pas de `protocolVersion` : pour le moteur, il est antérieur à
/// 1.0 et ne sert que des surfaces v0.9. Son identifiant est fixe
/// (`GenesisContract.legacyCatalogId`) : les journaux v0.9 le portent tel quel.
CatalogImplementation genesisCatalogV09() => CatalogImplementation(
  id: GenesisContract.legacyCatalogId,
  components: _components(A2uiProtocolVersion.v0_9),
);

/// Les 6 composants du contrat, dans l'ordre de `GenesisContract.components`,
/// pour la version [version].
List<ComponentImplementation> _components(A2uiProtocolVersion version) =>
    <ComponentImplementation>[
      keyIndicatorItem(version),
      trendChartItem(version),
      reviewSentimentItem(version),
      releaseChecklistItem(version),
      actionBarItem(version),
      crashListItem(version),
    ];
