import 'package:a2ui_core/a2ui_core.dart'
    show AgentToRendererMessage, BasicCatalog;
import 'package:entity_catalog/entity_catalog.dart' show GenesisWire;
import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

/// Catalogue de base A2UI 1.0 (`basicCatalog()` de `a2ui_flutter`).
const String testCatalogId = BasicCatalog.v1_0Id;

/// Fil A2UI 1.0 sur le catalogue de base (liaison `@path`).
const A2uiMessages _wire = A2uiMessages(
  GenesisWire(version: '1.0', catalogId: testCatalogId, bindingKey: '@path'),
);

AgentToRendererMessage _decoded(Map<String, Object?> raw) =>
    AgentToRendererMessage.fromJson(raw);

/// Messages A2UI 1.0 minimaux, décodés depuis leur forme JSON.
AgentToRendererMessage createSurface(String id) =>
    _decoded(_wire.createSurface(id));

AgentToRendererMessage updateComponents(String id, String text) => _decoded(
  _wire.updateComponents(
    id,
    components: <Map<String, Object?>>[
      <String, Object?>{'id': 'root', 'component': 'Text', 'text': text},
    ],
  ),
);

/// Composant dont le texte est lié au modèle de données.
AgentToRendererMessage updateBoundComponents(String id, String path) =>
    _decoded(
      _wire.updateComponents(
        id,
        components: <Map<String, Object?>>[
          <String, Object?>{
            'id': 'root',
            'component': 'Text',
            'text': _wire.binding(path),
          },
        ],
      ),
    );

AgentToRendererMessage updateDataModel(String id, String path, Object value) =>
    _decoded(_wire.updateDataModel(id, value, path: path));

AgentToRendererMessage deleteSurface(String id) =>
    _decoded(_wire.deleteSurface(id));

/// Composant `root` d'un type que le catalogue ne déclare pas : le moteur
/// (`ValidationConfig.strict`) refuse le message.
AgentToRendererMessage updateUnknownComponent(String id) =>
    _decoded(_wire.updateComponents(id, component: 'Inconnu'));

/// `createSurface` sur un catalogue que le moteur ne connaît pas.
AgentToRendererMessage createSurfaceOnUnknownCatalog(String id) => _decoded(
  _wire.createSurface(
    id,
    catalogId: 'https://example.invalid/catalogue-inconnu',
  ),
);
