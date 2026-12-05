import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_backend_channel/shared_backend_channel.dart'
    show CanvasResetClient, CanvasResetResult;

import '../support/page_settings.dart';
import '../support/replay_rig.dart' show withOverlay;

import 'package:genesis_canvas/app/bootstrap/snapshot_service.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:a2ui_flutter/a2ui_flutter.dart'
    show CatalogImplementation, ComponentImplementation;
import 'package:genesis_canvas/app/di/injection.dart';
import 'package:genesis_canvas/app/scenario/scenario_player.dart';
import 'package:genesis_canvas/pages/genesis_canvas/genesis_canvas.dart';
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;
import 'package:feature_canvas/feature_canvas.dart' show genesisCatalogV09;
import 'package:shared_core/shared_core.dart' show ReplayedMessage;
import 'package:get_it/get_it.dart';
import 'package:testing_real_fonts/testing_real_fonts.dart';

/// Faux paquet d'assets : frontière plateforme, contenu par chemin.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.assets);

  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) async {
    final text = assets[key];
    if (text == null) throw FlutterError('asset absent : $key');
    return ByteData.sublistView(Uint8List.fromList(text.codeUnits));
  }
}

class _DoneResetClient implements CanvasResetClient {
  @override
  Future<CanvasResetResult> reset() async => CanvasResetResult.done;
}

const _catalog = GenesisContract.defaultCatalogId;

// Composant hors catalogue fermé : le gate A2UI le refuse (le moteur ne le voit
// jamais) ; le code fermé est consigné, jamais le contenu.
const _unknownComponent =
    '''
{"t_ms": 0, "message": {"version":"v0.9","createSurface":{"surfaceId":"s","catalogId":"$_catalog"}}}
{"t_ms": 0, "message": {"version":"v0.9","updateComponents":{"surfaceId":"s","components":[{"id":"root","component":"Inconnu"}]}}}
''';

// Rejeu conforme au contrat. Avec un catalogue vide injecté, le gate l'accepte
// mais le moteur A2UI le refuse et signale l'erreur par `onError`, sans lever
// d'exception.
const _valid =
    '''
{"t_ms": 0, "message": {"version":"v0.9","createSurface":{"surfaceId":"kpi","catalogId":"$_catalog"}}}
{"t_ms": 0, "message": {"version":"v0.9","updateComponents":{"surfaceId":"kpi","components":[{"id":"root","component":"KeyIndicator","data":{"path":"/kpi"}}]}}}
{"t_ms": 0, "message": {"version":"v0.9","updateDataModel":{"surfaceId":"kpi","path":"/kpi","value":{"label":"ok","value":"1","trend":"0","threshold":"1","status":"ok","statusLabel":"OK"}}}}
''';

// Accepté par le validateur du client, refusé par le moteur A2UI (pdr-0096
// D5) : aucun composant `root`. Le validateur (portage du Go) ne contrôle pas
// la racine du graphe ; `a2ui_core` en `strict` la refuse.
const _withoutRoot =
    '''
{"t_ms": 0, "message": {"version":"v0.9","createSurface":{"surfaceId":"kpi","catalogId":"$_catalog"}}}
{"t_ms": 0, "message": {"version":"v0.9","updateComponents":{"surfaceId":"kpi","components":[{"id":"main","component":"KeyIndicator","data":{"path":"/kpi"}}]}}}
''';

void main() {
  late List<int> exitCodes;
  late StringBuffer errors;
  late Directory dir;

  /// Graphe réel de l'app (aucune E/S à la résolution), propre à chaque test.
  GetIt newGetIt() {
    final getIt = GetIt.asNewInstance();
    configureDependencies(
      getIt,
      config: const GenesisConfig(),
      errorSink: StringBuffer(),
    );
    // Frontière réseau : en mode vivant, la page demande la remise à vide du
    // backend au démarrage (pdr-0064, D6) ; le banc de test répondrait 400.
    getIt.unregister<CanvasResetClient>();
    getIt.registerSingleton<CanvasResetClient>(_DoneResetClient());
    addTearDown(getIt.reset);
    return getIt;
  }

  setUp(() {
    exitCodes = <int>[];
    errors = StringBuffer();
    dir = Directory.systemTemp.createTempSync('genesis_page_test');
    addTearDown(() => dir.deleteSync(recursive: true));
  });

  Future<void> launch(
    WidgetTester tester,
    String? jsonl, {
    bool capture = true,
    String scenario = 'demo',
    bool withReplay = true,
    CatalogImplementation? catalog,
    GenesisConfig config = const GenesisConfig(),
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: withOverlay(
          GenesisCanvasPage(
            getIt: newGetIt(),
            catalog: catalog ?? genesisCatalogV09(catalogId: _catalog),
            replay: withReplay
                ? ScenarioPlayer(
                    bundle: _FakeBundle(<String, String>{
                      'assets/replays/demo.jsonl': ?jsonl,
                    }),
                    admittedVersions: const <String>{'1.0', 'v0.9'},
                  ).entries(scenario)
                : null,
            snapshotFactory: (exitHandler) => SnapshotService(
              path: capture ? '${dir.path}/out.png' : null,
              exitHandler: exitHandler,
              errorSink: errors,
            ),
            exitHandler: exitCodes.add,
            errorSink: errors,
            settings: pageSettingsOf(config),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(
      const Duration(milliseconds: 100),
      EnginePhase.sendSemanticsUpdate,
      const Duration(seconds: 30),
    );
    // La capture PNG s'achève dans la boucle d'événements réelle.
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (exitCodes.isEmpty && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
  }

  // Un seul catalogue par construction (paramètre `catalog`, pdr-0007) : son
  // identifiant est la seule source de celui du validateur.
  test('une seule source du catalogue : catalogId vient du catalogue', () {
    GenesisCanvasPage page(CatalogImplementation catalog) => GenesisCanvasPage(
      getIt: GetIt.asNewInstance(),
      catalog: catalog,
      snapshotFactory: (exitHandler) => SnapshotService(
        path: null,
        exitHandler: exitHandler,
        errorSink: errors,
      ),
      exitHandler: exitCodes.add,
      errorSink: errors,
      settings: pageSettingsOf(),
    );

    expect(page(genesisCatalogV09(catalogId: _catalog)).catalogId, _catalog);
    expect(
      page(genesisCatalogV09(catalogId: '$_catalog-bis')).catalogId,
      '$_catalog-bis',
    );
  });

  testWidgets('erreur du moteur pendant le rejeu : message et sortie 1', (
    tester,
  ) async {
    await launch(
      tester,
      _valid,
      catalog: CatalogImplementation(
        id: _catalog,
        components: const <ComponentImplementation>[],
      ),
    );

    expect(exitCodes, <int>[1]);
    expect(errors.toString(), contains('Erreur du moteur A2UI'));
  });

  testWidgets('accepté par le validateur, refusé par le moteur, en capture : '
      'une ligne d\'erreur du moteur, aucun refus, sortie 1', (tester) async {
    await launch(tester, _withoutRoot);

    expect(exitCodes, <int>[1]);
    final List<String> lines = errors
        .toString()
        .split('\n')
        .where((String l) => l.isNotEmpty)
        .toList();
    expect(lines, hasLength(1));
    expect(lines.single, startsWith('Erreur du moteur A2UI : '));
  });

  testWidgets('message refusé pendant le rejeu : code fermé seul et sortie 1', (
    tester,
  ) async {
    await launch(tester, _unknownComponent);

    expect(exitCodes, <int>[1]);
    expect(errors.toString(), contains('component_not_allowed'));
    expect(errors.toString(), isNot(contains('Inconnu')));
  });

  testWidgets('repères de zone : « AGENTS A2A » et « CATALOGUE · n / 6 '
      'utilisés » seuls, ni « CANEVAS » ni « release-3-4 »', (tester) async {
    await launch(tester, _valid);

    expect(findTextIgnoringCase('AGENTS A2A'), findsOneWidget);
    expect(findTextIgnoringCase('CATALOGUE ·'), findsOneWidget);
    expect(find.text('1 / 6 utilisés'), findsOneWidget);
    expect(find.text('CANEVAS'), findsNothing);
    expect(find.textContaining('CANEVAS'), findsNothing);
    expect(find.textContaining('release-3-4'), findsNothing);
  });

  testWidgets('rejeu conforme : PNG écrit et sortie 0', (tester) async {
    await launch(tester, _valid);

    expect(exitCodes, <int>[0]);
    expect(errors.toString(), isEmpty);
  });

  testWidgets('scénario absent avec capture : message et sortie 1', (
    tester,
  ) async {
    await launch(tester, null);

    expect(exitCodes, <int>[1]);
    expect(errors.toString(), contains('impossible'));
  });

  testWidgets('scénario absent sans capture : message, aucune sortie', (
    tester,
  ) async {
    await launch(tester, null, capture: false);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(exitCodes, isEmpty);
    expect(errors.toString(), contains('impossible'));
  });

  testWidgets('rejeu valide sans capture : aucune sortie', (tester) async {
    await launch(tester, _valid, capture: false);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();

    expect(exitCodes, isEmpty);
    expect(errors.toString(), isEmpty);
  });

  testWidgets('journal plein : une seule ligne, le nombre sans le contenu', (
    tester,
  ) async {
    await launch(
      tester,
      _valid,
      config: const GenesisConfig(replayJournalMaxEntries: 1),
    );

    expect(
      errors.toString(),
      'Rejeu : journal plein (1 messages), la suite n\'est pas enregistrée\n',
    );
    expect(errors.toString(), isNot(contains('kpi')));
  });

  testWidgets('capture active sans scénario : PNG non vide et sortie 0', (
    tester,
  ) async {
    await launch(tester, null, withReplay: false);

    expect(exitCodes, <int>[0]);
    expect(errors.toString(), isEmpty);
    final png = File('${dir.path}/out.png');
    expect(png.existsSync(), isTrue);
    expect(png.lengthSync(), greaterThan(0));
  });

  testWidgets('page démontée avant la capture : message et sortie 1', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final messages = StreamController<ReplayedMessage>();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: withOverlay(
          GenesisCanvasPage(
            getIt: newGetIt(),
            catalog: genesisCatalogV09(catalogId: _catalog),
            replay: messages.stream,
            snapshotFactory: (exitHandler) => SnapshotService(
              path: '${dir.path}/out.png',
              exitHandler: exitHandler,
              errorSink: errors,
            ),
            exitHandler: exitCodes.add,
            errorSink: errors,
            settings: pageSettingsOf(),
          ),
        ),
      ),
    );
    unawaited(messages.close());
    // Laisse le statut `completed` arriver, puis démonte avant la fin de
    // l'attente de stabilisation.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpWidget(const SizedBox());
    // Le démontage du nœud de focus de la page (raccourcis, 014) programme une
    // frame de plus : la boucle d'attente de la capture en consomme une par
    // `pump` dans ce banc, sans quoi elle attendrait la suivante.
    await tester.pump();
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (exitCodes.isEmpty && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });

    expect(exitCodes, <int>[1]);
    expect(errors.toString(), contains('démontée'));
  });
}
