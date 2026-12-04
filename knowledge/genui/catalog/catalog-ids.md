---
id: genui-catalog-ids
title: Catalogues — catalogId, catalogue basique, catalogue dérivé (a2ui_core)
tags: [genui, a2ui, a2ui_core, catalog]
status: verified
updated: 2026-12-04
sources: [https://github.com/google/A2UI/blob/main/specification/v0_9_1/docs/a2ui_protocol.md, https://a2ui.org/concepts/catalogs/, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-custom-catalog-item, genui-a2ui-messages, genui-a2ui-security, genui-a2ui-v1-rc, genui-migration-to-a2ui-packages]
---
# Le `catalogId` est un contrat nommé entre agent et renderer

En A2UI, chaque surface est créée avec un `catalogId` : une chaîne au format URI par convention, qui n'a pas besoin d'être résolvable. Agent et client doivent s'accorder sur des ids partagés. La spec recommande (« should ») qu'une définition de catalogue porte `$id` et `catalogId` avec la même URI.

- **Catalogue basique v0.9 :** `https://a2ui.org/specification/v0_9/catalogs/basic/catalog.json` (`BasicCatalog.v0_9Id`) ; v1.0 : `BasicCatalog.v1_0Id`.
- Composants de base : Text, Image, Icon, Video, AudioPlayer, Row, Column, List, Card, Tabs, Divider, Modal, Button, CheckBox, TextField, DateTimeInput, ChoicePicker, Slider.
- Fonctions de base (14) : required, regex, length, numeric, email, formatString, formatNumber, formatCurrency, formatDate, pluralize, openUrl, and, or, not.

```dart
import 'package:a2ui_flutter/v0_9/basic_catalog.dart' as v0_9;

final base = v0_9.basicCatalog(openUrl: launchUrl, locale: 'fr-FR');
final appCatalog = base.derive(
  catalogId: 'https://example.com/a2ui/catalogs/rdv/v1', // id fictif
  addComponents: [appointmentCard, invoiceTable],
);
final processor = MessageProcessor<ComponentImplementation>(catalogs: [appCatalog, base]);
```

- `CatalogImplementation` (= `Catalog<ComponentImplementation, FunctionImplementation>`) exige un `id`. `derive` garde fonctions, `protocolVersion`, `themeSchema` et `definitions` du parent, remplace les composants de même nom, mais **pas** les `instructions`.
- En v0.9, **une surface n'utilise qu'un catalogue** : un catalogue maison bâti sur le basique doit donc en garder les fonctions et définitions (ce que fait `derive`). En v1.0, une surface puise dans plusieurs catalogues.
- Le client annonce ses catalogues par `processor.getRendererCapabilities(CapabilitiesOptions(versions: [A2uiProtocolVersion.v0_9])).toJson()`, soit `{"v0.9": {"supportedCatalogIds": [...]}}`.
- `processor.addCatalog(...)` ajoute un catalogue après construction (depuis `a2ui_core` 0.9.0) ; un id déjà présent est refusé.
- Versionner l'id (`…/v1`, `…/v2`) à chaque changement de schéma incompatible (opinion).

⚠️ Pièges
- Un `catalogId` inconnu sur `createSurface` est refusé (`A2uiCatalogError`, `CATALOG_NOT_FOUND` sur le fil) ; un `catalogId` absent en v0.9 fait échouer `AgentToRendererMessage.fromJson`. La surface n'est pas créée : enregistrer chaque id que l'agent peut envoyer, alias compris (un alias = un `derive(catalogId: alias)` de plus).
- Un catalogue `protocolVersion: v1_0` refuse un `createSurface` v0.9, et un catalogue sans `protocolVersion` refuse un v1.0 : un catalogue par version de protocole utilisée.
- L'ancien alias `https://a2ui.org/specification/v0_9/basic_catalog.json` n'est plus enregistré.
- `locale` vaut `en-US` par défaut : passer celle de l'app.
- Pendant une transition v0.9 → v1.0, construire les capacités de chaque version à partir des seuls catalogues de cette version (guide de migration).

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `Catalog(items, catalogId:, catalogIdAliases:)`, `BasicCatalogItems.asCatalog().copyWith(newItems:)` (gardait l'id basique sauf `catalogId:`), `basicCatalogId`, `controller.clientCapabilities`.
- Un `catalogId` inconnu recevait un catalogue vide et la surface était créée (`FallbackWidget`).
