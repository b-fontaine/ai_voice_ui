import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/app.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:genesis_canvas/pages/genesis_canvas/genesis_canvas.dart'
    show GenesisCanvasPage;
import 'package:shared_core/shared_core.dart' show AppClock;
import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

/// Taille de l'écran de la démo (six zones, budget de la spec 007).
void _demoScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Au démarrage en mode vivant, la page demande la remise à vide du backend
/// (pdr-0064, D6). Sous le banc de test, toute requête HTTP reçoit un 400 : on
/// laisse la réponse arriver (horloge réelle), puis on avance l'horloge du
/// test au-delà du délai de la requête pour qu'aucun minuteur du client ne
/// survive au test.
Future<void> _settleStartupReset(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump(const GenesisConfig().canvasResetTimeout * 2);
}

/// Faux paquet d'assets : frontière plateforme.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.text);

  final String text;

  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(text.codeUnits));
}

/// Horloge fausse (frontière « temps ») qui compte ses lectures.
class _CountingClock implements AppClock {
  int reads = 0;

  @override
  int nowUnixMs() => 1761800000000 + (++reads) * 1000;
}

/// Fil A2UI des scénarios de test (A2UI 1.0, spec 024).
const A2uiMessages _wire = A2uiMessages();

/// Une ligne de scénario JSONL pour [message], à l'instant 0.
String _line(Map<String, Object?> message) =>
    '${jsonEncode(<String, Object?>{'t_ms': 0, 'message': message})}\n';

void main() {
  testWidgets(
    "l'horloge fournie remplace celle de l'app (panneau du protocole)",
    (tester) async {
      _demoScreen(tester);
      final clock = _CountingClock();
      await tester.pumpWidget(
        GenesisCanvasApp(
          config: const GenesisConfig(scenario: 'demo'),
          errorSink: StringBuffer(),
          exitHandler: (_) {},
          clock: clock,
          replayDelay: (_) async {},
          assetBundle: _FakeBundle(_line(_wire.createSurface('kpi'))),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(clock.reads, greaterThan(0));
    },
  );

  testWidgets('les réglages du rejeu de la configuration arrivent à la page', (
    tester,
  ) async {
    _demoScreen(tester);
    await tester.pumpWidget(
      GenesisCanvasApp(
        errorSink: StringBuffer(),
        config: const GenesisConfig(
          replayMaxGap: Duration(seconds: 1),
          replayTick: Duration(milliseconds: 50),
          replayJournalMaxEntries: 42,
          replayDefaultSpeed: 2,
          replayCaptureAt: 0.25,
        ),
      ),
    );
    await _settleStartupReset(tester);

    final settings = tester
        .widget<GenesisCanvasPage>(find.byType(GenesisCanvasPage))
        .settings;
    expect(settings.replayMaxGap, const Duration(seconds: 1));
    expect(settings.replayTick, const Duration(milliseconds: 50));
    expect(settings.replayJournalMaxEntries, 42);
    expect(settings.replayDefaultSpeed, 2.0);
    expect(settings.replayCaptureAt, 0.25);
  });

  testWidgets('capture à mi-parcours sans createSurface : erreur et code 1', (
    tester,
  ) async {
    _demoScreen(tester);
    final errors = StringBuffer();
    final exitCodes = <int>[];
    await tester.pumpWidget(
      GenesisCanvasApp(
        config: const GenesisConfig(
          scenario: 'demo',
          snapshotPath: '/nonexistent/capture.png',
          replayCaptureAt: 0.5,
        ),
        errorSink: errors,
        exitHandler: exitCodes.add,
        replayDelay: (_) async {},
        assetBundle: _FakeBundle(_line(_wire.deleteSurface('kpi'))),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(exitCodes, <int>[1]);
    expect(errors.toString(), contains('Capture impossible'));
  });

  testWidgets("l'app démarre et affiche l'orbe et le canevas vide", (
    tester,
  ) async {
    _demoScreen(tester);
    await tester.pumpWidget(GenesisCanvasApp(errorSink: StringBuffer()));
    await _settleStartupReset(tester);

    expect(find.byKey(const Key('voice-orb')), findsOneWidget);
    expect(find.byKey(const Key('canvas-board')), findsOneWidget);
  });

  testWidgets('chaque montage a son propre graphe : remontage sans état '
      'résiduel, même avec une autre configuration', (tester) async {
    _demoScreen(tester);
    await tester.pumpWidget(
      GenesisCanvasApp(
        errorSink: StringBuffer(),
        config: GenesisConfig(backendUrl: Uri.parse('http://127.0.0.1:1')),
      ),
    );
    await _settleStartupReset(tester);
    expect(find.byKey(const Key('start-button')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    await tester.pumpWidget(
      GenesisCanvasApp(
        errorSink: StringBuffer(),
        config: GenesisConfig(backendUrl: Uri.parse('http://127.0.0.1:2')),
      ),
    );
    await _settleStartupReset(tester);
    expect(find.byKey(const Key('start-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
