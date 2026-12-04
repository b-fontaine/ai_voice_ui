---
id: ds-widgetbook-4-args-addons
title: Widgetbook 4.0 bêta — Args typés, addons, ThemeAddon<T> et material_ui
tags: [widgetbook, args, addons, theme, material-ui, design-system]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/api/archives/widgetbook-4.0.0-beta.15.tar.gz, https://pub.dev/api/archives/material_ui-1.12.0.tar.gz, https://github.com/widgetbook/widgetbook/pull/2070, https://github.com/widgetbook/widgetbook/blob/v4/packages/widgetbook/CHANGELOG.md, https://github.com/widgetbook/widgetbook/blob/v4/packages/widgetbook/lib/src/core/args/enum_arg.dart, https://github.com/widgetbook/widgetbook/blob/v4/docs/args/enum.mdx, https://raw.githubusercontent.com/widgetbook/widgetbook/refs/heads/v4/docs/assets/guides/v4-migration/prompt.md, https://github.com/widgetbook/widgetbook/blob/v4/packages/widgetbook/lib/src/core/addons/locale_addon.dart, https://github.com/widgetbook/widgetbook/blob/v4/docs/addons/overview.mdx, https://github.com/widgetbook/widgetbook/blob/v4/packages/widgetbook/lib/src/core/addons/viewport_addon/viewports/macos_viewports.dart, https://github.com/widgetbook/widgetbook/blob/v4/packages/widgetbook/lib/src/core/addons/theme_addon/theme_addon.dart, https://github.com/widgetbook/widgetbook/issues/2044, https://pub.dev/api/archives/widgetbook-4.0.0-beta.14.tar.gz]
links: [ds-widgetbook-4-stories, ds-widgetbook-4-risks, ds-material-ui-decoupling, adr-0004-ds-visual-base-m3, ds-tokens-theme-extension, ds-widgetbook-addons, ds-widgetbook-4-spike]
---
# Les knobs deviennent des Args typés ; le thème material_ui passe par `ThemeAddon<T>`

Signatures relevées dans le code de 4.0.0-beta.14 (2026-10-28) ; `lib/src/core/args` et `lib/src/core/addons` identiques dans l'archive beta.15 (diff du 2026-12-04).

## Args
- `BoolArg(bool value, {String? name})` et `StringArg(String value, {String? name})`.
- `IntArg(int value, {String? name, style = const InputIntArgStyle()})`, ou `style: SliderIntArgStyle(min:, max:, divisions:)`.
- `EnumArg<T extends Enum>(T value, {name, required values, labelBuilder = enumLabelBuilder, style = const DropdownSingleArgStyle()})`.
- `SingleArg(value, {required values, ...})`.
- Styles de choix : `DropdownSingleArgStyle` (défaut) et `SegmentedSingleArgStyle`, sous-classes scellées de `SingleArgStyle`.
- Chaque type a sa variante `Nullable*` (`NullableBoolArg`, `NullableStringArg`, `NullableEnumArg`…). Les knobs `orNull` deviennent des args nullables.

## Addons de beta.14 et beta.15
- **Présents :** Alignment, Builder, Grid, Locale, TextScale, TimeDilation, Zoom, Semantics, Theme (Material et Cupertino), Viewport.
- **Supprimés :** `DeviceFrameAddon` (→ `ViewportAddon`/`ViewportMode`), `InspectorAddon` et `AccessibilityAddon` (dès alpha.3).
- **Renommés :** `LocalizationAddon` → `LocaleAddon`. Pour les addons maison, `Addon.buildUseCase` → `Addon.apply` (alpha.4).
- **Signatures :** `ThemeAddon<T>(Map<String, T> themes, ThemeBuilder<T> builder)`, `MaterialThemeAddon(Map<String, ThemeData> themes)`, `LocaleAddon(locales, [delegates = const []])` (assert : `locales` non vide), `TextScaleAddon([double scale = 1])`, `GridAddon([int dimension = 50])`, `SemanticsAddon([bool enabled = false])`, `AlignmentAddon([Alignment alignment = Alignment.center])` et `ZoomAddon([double ratio = 1])`.
- À chaque addon correspond un Mode : `MaterialThemeMode(name, theme)`, `LocaleMode`, `TextScaleMode(double)`, `SemanticsMode(bool)`, `ViewportMode(ViewportData)`…
- **Ordre :** le premier addon de la liste est le plus externe. `ViewportAddon` vient avant tous les autres, `SemanticsAddon` (expérimental) après tous les autres.
- **Viewports desktop :** `MacosViewports.desktop`, `WindowsViewports.desktop` et `LinuxViewports.desktop` (1920x1080), `MacosViewports.macbookPro` (1770x970), tous en pixelRatio 2. `Viewports.all` couvre iOS, Android, macOS, Windows, Linux, et inclut `Viewports.none`.

## material_ui : #2044, corrigée sur `v4` mais non publiée
En beta.15, `MaterialThemeAddon` est encore typé contre `package:flutter/material.dart` (`material_theme_addon.dart`) et refuse un `ThemeData` de `material_ui` ([[adr-0004-ds-visual-base-m3]]). La PR #2070 (fusionnée le 2026-11-18, « Unreleased ») migre `MaterialThemeAddon`, `materialAppBuilder` et `Config.lightTheme`/`darkTheme` vers `material_ui` et supprime `CupertinoThemeAddon` ([[ds-widgetbook-4-risks]]). D'ici là : `ThemeAddon<T>` générique avec un builder maison, comme l'exemple officiel (`ThemeAddon<AppThemeData>({...}, (context, theme, child) => AppTheme(data: theme, child: child))`). Esquisse (opinion ; `Theme`, `ThemeData`, `MaterialApp`, `Material` existent dans `material_ui` 1.12.0) :
```dart
import 'package:material_ui/material_ui.dart' as m;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

final addons = [
  ViewportAddon(Viewports.all),
  ThemeAddon<m.ThemeData>(
    {'Light': DsTheme.light(), 'Dark': DsTheme.dark()},
    (context, theme, child) => m.Theme(data: theme, child: child),
  ),
  LocaleAddon(AppLocalizations.supportedLocales, AppLocalizations.localizationsDelegates),
  AlignmentAddon(),
  SemanticsAddon(), // toujours en dernier
];
```

## ⚠️ Pièges
- **`appBuilder` obligatoire avec material_ui jusqu'à beta.15** (constaté par le spike) : l'`appBuilder` par défaut crée un `MaterialApp` de `flutter/material`. Fournir `m.MaterialApp(home: m.Material(child: child))` ([[ds-widgetbook-4-spike]]).
- **Collision `ThemeMode` :** `package:widgetbook/widgetbook.dart` exporte `ThemeMode<T>` (le Mode de `ThemeAddon`), homonyme de l'enum Flutter qu'utilise `Config.themeMode`. Si un fichier importe les deux, utiliser `hide` ou un préfixe. Déduit des exports, non testé par compilation.
- `AlignAddon` est un addon **maison** de l'exemple officiel. L'addon du package s'appelle `AlignmentAddon`.
- Le prompt de migration officiel écrit `BooleanArg`, `SegmentedArgStyle` et `SingleArg([...])`, qui n'existent ni en beta.14 ni en beta.15 ([[ds-widgetbook-4-risks]]).
- **Non publié (branche `v4`) :** `Arg.value` passe en lecture seule (`update(context, value)`, #2087) ; un arg maison qui l'écrit cassera à la bêta suivante.
- **Non vérifié :** le contrôle UI de `TextScaleAddon`, ainsi que `CupertinoThemeAddon`, `TimeDilationAddon`, les args et addons personnalisés.
