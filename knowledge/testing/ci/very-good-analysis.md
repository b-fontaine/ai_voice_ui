---
id: test-very-good-analysis
title: Lints stricts — very_good_analysis
tags: [lint, analysis, very_good_analysis, ci]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/very_good_analysis, https://pub.dev/packages/very_good_analysis/changelog]
links: [test-coverage-ci, test-tdd-red-green-refactor, arch-analyzer-plugins, ds-material-ui-decoupling, arch-flutter-3-50-upgrade]
---
# Lints stricts partagés : very_good_analysis

Version relevée le 2026-12-04 : **very_good_analysis 11.1.0** (2026-12-01), qui exige **Dart ^3.14.0** (Flutter 3.50). Sur Dart 3.13, rester en 11.0.0.

Règles 11.0.0 → 11.1.0 (CHANGELOG) : ajout de `future_sync_value`, `unnecessary_this_alias` et **`migrate_design_widgets`** (signale tout import de `flutter/material.dart` ou `flutter/cupertino.dart`, sans correction par le lint d'après le CHANGELOG : migration [[ds-material-ui-decoupling]], ou `migrate_design_widgets: false`) ; retrait de `use_late_for_private_fields_and_variables` ; `no_runtimeType_toString` renommée `no_runtimetype_tostring` (casse seulement).

```yaml
# analysis_options.yaml
include: package:very_good_analysis/analysis_options.yaml   # suit la dernière version
# ou figé : package:very_good_analysis/analysis_options.11.1.0.yaml
analyzer:
  exclude: ["**/*.g.dart", "**/*.freezed.dart"]
linter:
  rules:
    public_member_api_docs: false   # app, pas une lib publique
```

## Désactivation
- **Projet entier :** `rule: false` sous `linter: rules:`.
- **Fichier :** `// ignore_for_file: rule`.
- **Ligne :** `// ignore: rule` placé au-dessus de la ligne.

## Recommandations (opinion)
- Une majeure de very_good_analysis peut ajouter des lints : en CI, inclure le **fichier versionné**, et monter de version via une PR dédiée.
- Garder `public_member_api_docs` dans les packages partagés (`voice_test_kit`, contrats d'agents) et le couper dans l'app.
- Les tests sont analysés aussi : les lints imposent des types explicites, ce qui aide la lisibilité des fakes.

## ⚠️ Pièges
- L'option `analyzer: exclude` ci-dessus est de la config Dart standard, pas propre à very_good_analysis.
- Le fichier versionné doit exister dans la version installée : la 11.1.0 embarque `analysis_options.<x.y.z>.yaml` de 1.0.0 à 11.1.0, et `analysis_options.yaml` y inclut `analysis_options.11.1.0.yaml`.
- Monter en 11.1.0 sans migrer vers `material_ui` fait signaler presque chaque fichier Flutter (`migrate_design_widgets`).
