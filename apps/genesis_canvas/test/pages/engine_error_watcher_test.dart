import 'package:a2ui_core/a2ui_core.dart' show AgentToRendererMessage;
import 'package:feature_canvas/feature_canvas.dart'
    show GenesisEngine, genesisCatalog;
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/pages/genesis_canvas/engine_error_watcher.dart';

/// `updateDataModel` d'une surface que le moteur ne connaît pas : refusé.
AgentToRendererMessage _unknownSurface() =>
    AgentToRendererMessage.fromJson(<String, dynamic>{
      'version': 'v0.9',
      'updateDataModel': <String, dynamic>{
        'surfaceId': 'inconnue',
        'path': '/inconnue',
        'value': 1,
      },
    });

void main() {
  late GenesisEngine engine;
  late StringBuffer sink;

  setUp(() {
    engine = GenesisEngine(catalogs: [genesisCatalog()]);
    sink = StringBuffer();
    addTearDown(engine.dispose);
  });

  test('compte les erreurs du moteur et écrit une ligne par erreur', () async {
    final watcher = EngineErrorWatcher(engine: engine, errorSink: sink);

    engine.apply(_unknownSurface());
    await Future<void>.delayed(Duration.zero);

    expect(watcher.count, 1);
    final List<String> lines = sink.toString().trim().split('\n');
    expect(lines, hasLength(1));
    expect(lines.single, startsWith('Erreur du moteur A2UI : {'));
    expect(lines.single, contains('"code"'));
    await watcher.dispose();
  });

  test('dispose() désabonne : plus rien n\'est compté ni écrit', () async {
    final watcher = EngineErrorWatcher(engine: engine, errorSink: sink);
    await watcher.dispose();

    engine.apply(_unknownSurface());
    await Future<void>.delayed(Duration.zero);

    expect(watcher.count, 0);
    expect(sink.toString(), isEmpty);
  });
}
