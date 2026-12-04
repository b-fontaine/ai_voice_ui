import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testing_real_fonts/testing_real_fonts.dart';

/// Chargement des polices depuis le corps d'un `testWidgets` : chaque police
/// chargée émet une notification `fontsChange`, livrée par la zone racine.
/// Depuis Flutter 3.50, les rappels de trame encore en attente sont vérifiés
/// après le corps du test : une notification livrée trop tard (sur l'arbre de
/// fin de test) le fait échouer. La variante pour `testWidgets` rend la main
/// une fois toutes les notifications livrées.
void main() {
  testWidgets('toutes les notifications sont livrées avant de rendre la main', (
    tester,
  ) async {
    var notifications = 0;
    void count() => notifications++;
    PaintingBinding.instance.systemFonts.addListener(count);
    addTearDown(
      () => PaintingBinding.instance.systemFonts.removeListener(count),
    );

    await loadRealFontsInTest(tester, alsoAs: const <String>['Roboto']);

    expect(
      notifications,
      realFontFiles.length + 1 + sceneFontFiles.length,
      reason: 'une notification par police chargée, alias compris',
    );
  });

  testWidgets(
    'sans les polices de l\'app : une notification par police réelle',
    (tester) async {
      var notifications = 0;
      void count() => notifications++;
      PaintingBinding.instance.systemFonts.addListener(count);
      addTearDown(
        () => PaintingBinding.instance.systemFonts.removeListener(count),
      );

      await loadRealFontsInTest(tester, sceneFonts: false);

      expect(notifications, realFontFiles.length);
    },
  );

  testWidgets('le texte monté ensuite est rendu en police réelle, sans rappel '
      'de trame en attente après une trame', (tester) async {
    await loadRealFontsInTest(tester);
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Text(
            'iiii',
            style: TextStyle(fontFamily: realFontFamily, fontSize: 20),
          ),
        ),
      ),
    );

    // Ahem donnerait 4 × 20 px ; Noto Sans dessine des « i » bien plus étroits.
    expect(tester.getSize(find.text('iiii')).width, lessThan(40));
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });
}
