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
    ? const A2uiWirePolicy.recorded(<GenesisWire>[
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
