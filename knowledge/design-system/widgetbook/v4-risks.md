---
id: ds-widgetbook-4-risks
title: Widgetbook 4.0 bêta — risques (cadence, doc, migration IA, issues ouvertes)
tags: [widgetbook, beta, risks, migration, bloc, design-system]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/api/packages/widgetbook, https://pub.dev/packages/widgetbook/versions/4.0.0-beta.15/changelog, https://docs.widgetbook.io/~v4/llms.txt, https://docs.widgetbook.io/~v4/whats-new-in-v4, https://docs.widgetbook.io/~v4/v4-migration, https://raw.githubusercontent.com/widgetbook/widgetbook/refs/heads/v4/docs/assets/guides/v4-migration/prompt.md, https://github.com/widgetbook/widgetbook/blob/v4/packages/widgetbook/CHANGELOG.md, https://github.com/widgetbook/widgetbook/pull/2070, https://github.com/widgetbook/widgetbook/pull/2069, https://github.com/widgetbook/widgetbook/issues/1984, https://github.com/widgetbook/widgetbook/issues/1797, https://github.com/widgetbook/widgetbook/issues/2044]
links: [adr-0008-ds-widgetbook-4-beta, ds-widgetbook-versions, ds-widgetbook-4-setup, ds-widgetbook-4-args-addons, ds-widgetbook-4-testing, bloc-providers-selector, ds-widgetbook-publish-web, ds-widgetbook-4-spike, ds-material-ui-decoupling]
---
# La v4 est une bêta active sans date de GA : épingler, relire, contourner

Relevé le 2026-12-04 (pub.dev, GitHub, docs.widgetbook.io).

## Cadence et état
- Bêtas : beta.1 (2026-02-25) à beta.4 (06-13), beta.6 à beta.8 (22-25 juin), beta.9 (07-02), beta.10 (07-08), beta.11 (08-01), beta.12 (08-25), beta.13 (08-28), beta.14 (09-11), **beta.15 (11-02)**. beta.5 sautée pour aligner `widgetbook` et `widgetbook_cli`.
- **Pas de 4.0 stable** : `latest` reste 3.25.0. La page whats-new dit encore « currently in beta and may be unstable » et promet la tarification Cloud « before general availability ». Aucune date de GA.
- Développement sur la branche `v4` (commits jusqu'au 2026-11-26). La doc v4 avertit que l'API peut casser entre versions mineures.

## Changements non publiés (« Unreleased » du CHANGELOG `v4`, 2026-12-04)
Ils arriveront avec la prochaine bêta ; plusieurs sont **cassants** :
- minimum Dart 3.13 / Flutter 3.47 (#2068) ; `build` 5.x autorisé (#2073) ;
- **migration vers `material_ui`** (#2070, ferme #2044) : `MaterialThemeAddon`, `materialAppBuilder`, `Config.lightTheme`/`darkTheme` prennent ses types ; un projet resté sur `flutter/material` passe son `appBuilder` et `ThemeAddon<ThemeData>` ;
- `CupertinoThemeAddon`, `CupertinoThemeMode`, `cupertinoAppBuilder` supprimés (#2071) ;
- `Arg.value` en lecture seule, écrire par `update(context, value)` (#2087) ; `Field.onChanged` supprimé (#2086) ;
- format sémantique des snapshots conservé sous Flutter 3.50 (#2069) ; `--dart-define=WIDGETBOOK_SNAPSHOTS=false` (#2084) : [[ds-widgetbook-4-testing]].

## Guide de migration assisté par IA
Le guide v4 propose un prompt (`docs/assets/guides/v4-migration/prompt.md`, inchangé depuis le 2026-06-23) à compléter de 3 à 5 stories écrites à la main ; voie manuelle : `widgetbook init`. Toujours **en partie périmé** au 2026-12-04 :
- `Config(scenarios: …)` au lieu de `scenarioConfig: ScenarioConfig(definitions: …)` (beta.4) ;
- `BooleanArg`, `SegmentedArgStyle`, `SingleArg([...])` au lieu de `BoolArg`, `SegmentedSingleArgStyle`, `SingleArg(value, values:)` ;
- `LocaleAddon(supportedLocales, localizationsDelegates)` : les delegates sont un positionnel **optionnel**.

## Issues (état GitHub au 2026-12-04, sans étiquette v4 : tri à la main)
- **#1984** (ouverte ; non reproduite par le spike en beta.14 web, [[ds-widgetbook-4-spike]]) : un `BlocProvider` injecté par `setup` peut garder l'état de la story sœur précédente. Impact pour une app en Bloc ([[bloc-providers-selector]]).
- **#1797** (ouverte) : stratégie d'URL « path » non supportée ; la stratégie hash marche ([[ds-widgetbook-publish-web]]).
- **#2044** (fermée le 2026-11-19 par #2070, **non publiée**) : en beta.15, `MaterialThemeAddon` refuse encore un `ThemeData` de `material_ui` ; contournement `ThemeAddon<T>` ([[ds-widgetbook-4-args-addons]]).
- #2041 (fermée, corrigée par #2079, non publiée) : borne de `NullableDoubleArg`. #2043 (fermée sans correctif) : `TimeDilationAddon` ralentit aussi l'UI de Widgetbook, documenté (#2081).
- #1747 (ouverte, vise 3.19.0) : `MaterialThemeAddon` casse hover/pressed ; pertinence en v4 non confirmée.

## Mesures (opinion)
- Épingler exactement la bêta retenue (`4.0.0-beta.15` au 2026-12-04, [[ds-widgetbook-versions]]) ; montée dans une PR dédiée, après lecture du CHANGELOG ([[adr-0008-ds-widgetbook-4-beta]]).
- **Bêta suivante :** prévoir la migration `material_ui` (le contournement `appBuilder` + `ThemeAddon<m.ThemeData>` devient inutile, [[ds-material-ui-decoupling]]) et la réécriture des args maison qui écrivaient `Arg.value`.
- Relire toute sortie d'agent tirée du prompt de migration : les signatures font foi ([[ds-widgetbook-4-args-addons]]).
- #1984 : Bloc frais par story, créé dans le widget hôte plutôt que via `setup`, fakes aux frontières.
- #1797 : publier en stratégie hash ; pas de liens profonds « path ».
- Repli : la 3.25.0 stable ([[ds-widgetbook-versions]]).
