import 'dart:async';
import 'dart:convert';

import 'package:a2ui_flutter/a2ui_flutter.dart' show CatalogImplementation;
import 'package:feature_canvas/feature_canvas.dart';
import 'package:feature_voice_session/feature_voice_session.dart';
import 'package:shared_core/shared_core.dart' show ReplayedMessage;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genesis_canvas/app/bootstrap/snapshot_service.dart';
import 'package:genesis_canvas/app/config/genesis_config.dart';
import 'package:genesis_canvas/app/di/injection.dart';
import 'package:genesis_canvas/app/scenario/a2ui_wire_policy_of.dart';
import 'package:genesis_canvas/pages/genesis_canvas/genesis_canvas.dart';
import 'package:genesis_canvas/pages/genesis_canvas/genesis_canvas_page_settings.dart';
import 'package:genesis_canvas/widgets/top_bar/top_bar.dart';
import 'package:entity_catalog/entity_catalog.dart' show GenesisContract;
import 'package:material_ui/material_ui.dart'
    show Material, MaterialApp, MaterialType, ThemeData;
import 'package:shared_design_system/shared_design_system.dart'
    show sceneMaterialTheme;
import 'package:get_it/get_it.dart';
import 'package:shared_backend_channel/shared_backend_channel.dart';
import 'package:testing_backend_fakes/testing_backend_fakes.dart';
import 'package:testing_voice_fakes/testing_voice_fakes.dart';

import 'page_settings.dart';
import 'replay_rig.dart' show withOverlay;

const rigCatalog = GenesisContract.defaultCatalogId;

/// Étapes de `_GenesisCanvasPageState._shutdown` bornées par
/// `sessionCloseTimeout` : l'arrêt de la session (`stop`) puis sa libération
/// (`dispose`). À tenir à jour avec la page.
const int _boundedShutdownSteps = 2;

/// Faux client de remise à vide du backend (frontière réseau) : il consigne
/// l'appel dans le journal commun des faux.
class FakeResetClient implements CanvasResetClient {
  FakeResetClient(this.journal);

  final List<String> journal;
  CanvasResetResult result = CanvasResetResult.done;

  /// Résultats rendus dans l'ordre, un par appel ; vide : [result].
  final List<CanvasResetResult> script = <CanvasResetResult>[];
  int calls = 0;

  /// Armé au montage de la page en mode vivant : le premier appel est celui du
  /// démarrage (pdr-0064, D6). Il est compté à part dans [startupCalls] pour
  /// que `calls`, le journal et `script` ne décrivent que les remises à vide
  /// demandées ensuite par les tests.
  bool startupArmed = false;
  int startupCalls = 0;
  CanvasResetResult startupResult = CanvasResetResult.done;

  @override
  Future<CanvasResetResult> reset() {
    if (startupArmed) {
      startupArmed = false;
      startupCalls++;
      return Future<CanvasResetResult>.value(startupResult);
    }
    calls++;
    journal.add('client.reset');
    return Future<CanvasResetResult>.value(
      script.isEmpty ? result : script.removeAt(0),
    );
  }
}

/// Faux client d'action du backend (frontière réseau) : il consigne les appels
/// et rend les résultats scriptés, puis `accepted`.
class FakeActionClient implements CanvasActionClient {
  final List<String> calls = <String>[];
  final List<CanvasActionResult> script = <CanvasActionResult>[];

  @override
  Future<CanvasActionResult> send({
    required String action,
    required String surface,
  }) {
    calls.add('$action@$surface');
    return Future<CanvasActionResult>.value(
      script.isEmpty ? CanvasActionResult.accepted : script.removeAt(0),
    );
  }
}

/// Banc : la page, la vraie `VoiceSession` (et son `VoiceSessionBloc`) sur les
/// faux de frontière (transport WebRTC, relais, canal, client de remise à
/// vide). Les enveloppes sont poussées par le faux canal ; la fermeture
/// s'observe par le journal des faux (`relay.delete`, `t1.stop`, `t1.dispose`)
/// et par la fin du flux `status` de la session.
class PageRig {
  PageRig(
    WidgetTester tester, {
    GenesisConfig? config,
    bool stopNeverEnds = false,
  }) : getIt = GetIt.asNewInstance() {
    final cfg = config ?? const GenesisConfig();
    configureDependencies(getIt, config: cfg, errorSink: errors);
    settings = pageSettingsOf(cfg);
    harness = VoiceHarness(closeTimeout: cfg.sessionCloseTimeout);
    resetClient = FakeResetClient(harness.events);
    if (stopNeverEnds) {
      // Le transport ne rend jamais la main sur `stop` (frontière WebRTC).
      harness.onNewTransport = (transport) =>
          transport.stopHook = () => Completer<void>().future;
    }
    getIt.unregister<VoiceSession>();
    getIt.registerFactory<VoiceSession>(() {
      resolved++;
      return harness.session;
    });
    getIt.unregister<CanvasResetClient>();
    getIt.registerSingleton<CanvasResetClient>(resetClient);
    getIt.unregister<CanvasActionClient>();
    getIt.registerSingleton<CanvasActionClient>(actionClient);
    addTearDown(() async {
      for (final controller in harness.channel.controllers) {
        await controller.close();
      }
      // Le démontage de la page lance sa fermeture ordonnée, et la fin du
      // canal la libération de la session : deux chaînes bornées par des
      // délais. Depuis Flutter 3.50, les minuteries en attente sont vérifiées
      // après les `addTearDown` : on laisse ces chaînes aller à leur terme.
      await drain(tester);
      if (stopNeverEnds) {
        // `stop`, puis `dispose` qui l'attend, ne finissent qu'à l'expiration
        // de leur délai : on le fait expirer, étape par étape.
        for (var step = 0; step < _boundedShutdownSteps; step++) {
          await tester.pump(cfg.sessionCloseTimeout);
          await drain(tester);
        }
      }
      await getIt.reset();
    });
  }

  final GetIt getIt;
  late final GenesisCanvasPageSettings settings;
  late final VoiceHarness harness;
  late final FakeResetClient resetClient;
  final FakeActionClient actionClient = FakeActionClient();
  int resolved = 0;
  final StringBuffer errors = StringBuffer();

  /// Journal commun des faux (relais, canal, transport, client de remise à
  /// vide) et des observateurs que les tests y ajoutent.
  List<String> get journal => harness.events;

  /// Démarre la session par les frontières (le bouton Démarrer est inactif en
  /// mode scénario) puis vide le journal : seule la suite est observée.
  Future<void> start(WidgetTester tester) async {
    unawaited(harness.session.start());
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
    expect(harness.session.current, isA<Active>());
    journal.clear();
  }

  /// Pousse un message A2UI par le faux canal WSS.
  void receive(Map<String, Object?> a2uiMessage) =>
      harness.channel.emit(envelopeOf(AppChannelTypes.a2ui, a2uiMessage));

  /// Pousse une enveloppe du backend (`plan`, `agent.activity`, `a2ui`…) sous
  /// sa forme JSON, comme le fait le faux backend.
  void receiveEnvelope(Map<String, Object?> envelope) =>
      harness.channel.emit(AppChannelEnvelope.parse(jsonEncode(envelope)));

  /// Monte la page à la taille de l'écran de la démo. [themed] : sous le
  /// `MaterialApp` et le thème de l'app (SceneTheme installé), comme en prod.
  /// [fontFamily] et [fontFamilyFallback] (polices chargées par
  /// `loadRealFonts`, par exemple [realFontFamily] et [realFontFallback]) :
  /// police du texte du thème, pour les tests de lisibilité en polices
  /// réelles ; ils imposent [themed].
  Future<void> mount(
    WidgetTester tester, {
    Stream<ReplayedMessage>? replay,
    Size size = const Size(1920, 1080),
    bool themed = false,
    String? fontFamily,
    List<String>? fontFamilyFallback,
    String? snapshotPath,
    void Function(int code)? onExit,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    resetClient.startupArmed = replay == null;
    final page = GenesisCanvasPage(
      getIt: getIt,
      catalogs: <CatalogImplementation>[
        genesisCatalog(catalogId: rigCatalog),
        genesisCatalogV09(),
      ],
      wirePolicy: a2uiWirePolicyOf(
        const GenesisConfig(catalogId: rigCatalog),
        recorded: replay != null,
      ),
      replay: replay,
      snapshotFactory: (exitHandler) => SnapshotService(
        path: snapshotPath,
        exitHandler: exitHandler,
        errorSink: errors,
      ),
      exitHandler: onExit ?? (_) {},
      errorSink: errors,
      settings: settings,
    );
    final ThemeData theme = fontFamily == null
        ? sceneMaterialTheme()
        : _withFont(sceneMaterialTheme(), fontFamily, fontFamilyFallback);
    await tester.pumpWidget(
      themed || fontFamily != null
          ? MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: Material(type: MaterialType.transparency, child: page),
            )
          : Directionality(
              textDirection: TextDirection.ltr,
              child: withOverlay(page),
            ),
    );
    // Bornés : l'orbe au repos pulse sans fin (jamais `pumpAndSettle`).
    await tester.pump(const Duration(milliseconds: 50));
  }

  BuildContext get context => find.byType(TopBar).evaluate().first;
}

/// Le thème de l'app avec la police [family] (et son repli) sur tous les
/// styles de texte de Material.
ThemeData _withFont(ThemeData base, String family, List<String>? fallback) =>
    base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: family,
        fontFamilyFallback: fallback,
      ),
    );

/// Laisse la chaîne de fermeture avancer : la fermeture d'un Bloc dont un
/// `emit.forEach` est en cours demande un tour de la boucle d'événements
/// RÉELLE, que `pump` seul (zone FakeAsync) ne donne pas.
Future<void> drain(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

/// Les enveloppes de l'acte 1 du contrat, telles que le backend les émet :
/// `plan`, activité au travail, douze messages `a2ui` (quatre surfaces en
/// trois temps, avec agent et tâche), activité terminée. Lues dans
/// `contracts/a2ui/genesis/v2/examples` (E/S réelle, hors zone FakeAsync).
Future<List<Map<String, Object?>>> act1Envelopes(WidgetTester tester) async {
  final surfaces = (await tester.runAsync(
    () => ContractFixtures.act1Surfaces(catalogId: rigCatalog),
  ))!;
  Map<String, Object?> envelope(
    String type,
    Map<String, Object?> data, {
    String? agent,
    String? task,
  }) => <String, Object?>{
    'v': 1,
    'type': type,
    'session': 's1',
    't_ms': 10,
    'data': data,
    'agent': ?agent,
    'task': ?task,
  };
  Map<String, Object?> activity(Act1Surface s, String state) => envelope(
    'agent.activity',
    <String, Object?>{
      'agent': s.agent,
      'task': s.task,
      'state': state,
      'label': s.agent,
    },
    agent: s.agent,
    task: s.task,
  );
  final seen = <String>{};
  final distinct = [
    for (final s in surfaces)
      if (seen.add(s.agent)) s,
  ];
  return <Map<String, Object?>>[
    envelope('plan', <String, Object?>{
      'delegation': 'deleg_1',
      'selected': ContractFixtures.act1Agents,
      'idle': <String>[],
    }),
    for (final s in distinct) activity(s, 'working'),
    for (final s in surfaces)
      for (final message in s.messages)
        envelope('a2ui', message, agent: s.agent, task: s.task),
    for (final s in distinct) activity(s, 'completed'),
  ];
}
