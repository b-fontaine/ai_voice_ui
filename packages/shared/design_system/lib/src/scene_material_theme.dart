import 'package:material_ui/material_ui.dart';

import 'scene_fonts.dart';
import 'scene_theme.dart';
import 'scene_weight.dart';

/// Taille minimale de texte de la scène (px logiques, RG-09).
const double _minFontSize = 24;

/// Thème Material de la scène (app et Widgetbook, un seul thème) : sombre, avec le [SceneTheme] installé comme extension
/// (RG-09, D6) et un plancher de 24 px sur tous les styles de texte de Material
/// (NFR-05 : lisible à distance), pour que même un `Text` sans style explicite
/// respecte la taille minimale. Les styles de Material sans taille propre
/// (avant localisation) prennent ce plancher.
///
/// Famille par défaut de tout le `textTheme` : Space Grotesk, avec le repli
/// DejaVu Sans pour les glyphes absents (✓ ▲ ▶ ↺ ◆ ★). Les graisses passent
/// par [sceneWeight] (`fontWeight` et axe `wght` ensemble). Les boutons
/// Material (texte, rempli, contour, élevé) prennent le style `button` du
/// [SceneTheme].
ThemeData sceneMaterialTheme() {
  const scene = SceneTheme.dark();
  final base = ThemeData(
    brightness: Brightness.dark,
    extensions: const <ThemeExtension<dynamic>>[scene],
  );
  return base.copyWith(
    scaffoldBackgroundColor: scene.background,
    textTheme: _withMinimumSize(base.textTheme, _minFontSize),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(textStyle: scene.button),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(textStyle: scene.button),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(textStyle: scene.button),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(textStyle: scene.button),
    ),
  );
}

TextTheme _withMinimumSize(TextTheme theme, double minimum) {
  TextStyle? floor(TextStyle? style) {
    if (style == null) return null;
    final size = style.fontSize;
    final sized = size == null || size < minimum
        ? style.copyWith(fontSize: minimum)
        : style;
    return sized
        .copyWith(
          fontFamily: SceneFonts.sans,
          fontFamilyFallback: SceneFonts.fallbackList,
        )
        .withSceneWeight((style.fontWeight ?? FontWeight.w400).value);
  }

  return theme.copyWith(
    displayLarge: floor(theme.displayLarge),
    displayMedium: floor(theme.displayMedium),
    displaySmall: floor(theme.displaySmall),
    headlineLarge: floor(theme.headlineLarge),
    headlineMedium: floor(theme.headlineMedium),
    headlineSmall: floor(theme.headlineSmall),
    titleLarge: floor(theme.titleLarge),
    titleMedium: floor(theme.titleMedium),
    titleSmall: floor(theme.titleSmall),
    bodyLarge: floor(theme.bodyLarge),
    bodyMedium: floor(theme.bodyMedium),
    bodySmall: floor(theme.bodySmall),
    labelLarge: floor(theme.labelLarge),
    labelMedium: floor(theme.labelMedium),
    labelSmall: floor(theme.labelSmall),
  );
}
