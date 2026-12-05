import 'dart:async';
import 'dart:io' as io;

import 'package:a2ui_flutter/a2ui_flutter.dart' show CatalogImplementation;
import 'package:entity_catalog/entity_catalog.dart' show GenesisWire;
import 'package:feature_canvas/feature_canvas.dart'
    show
        A2uiWirePolicy,
        LiveWirePolicy,
        RecordedWirePolicy,
        genesisCatalog,
        genesisCatalogV09;
import 'package:feature_voice_session/feature_voice_session.dart'
    show VoiceTransport;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:get_it/get_it.dart';
import 'package:shared_design_system/shared_design_system.dart'
    show sceneMaterialTheme;
import 'package:shared_core/shared_core.dart'
    show AppClock, ExitHandler, ReplayDelay, ReplayedMessage;

import '../pages/genesis_canvas/genesis_canvas.dart';
import '../pages/genesis_canvas/genesis_canvas_page_settings.dart';
import 'bootstrap/snapshot_service.dart';
import 'config/genesis_config.dart';
import 'di/injection.dart';
import 'scenario/a2ui_wire_policy_of.dart';
import 'scenario/scenario_player.dart';

/// Racine de l'application : couche `app`, qui assemble la configuration, les
/// assets et la plateforme, puis les passe à la page par constructeur.
///
/// Chaque instance crée son propre graphe `GetIt` (aucune variable globale,
/// aucun état résiduel d'un montage à l'autre) et le libère à sa fermeture,
/// une fois la page fermée.
///
/// Fonction de sortie (`exit` de `dart:io`), destination des erreurs
/// (`stderr`), paquet d'assets (`rootBundle`), attente du rejeu (réelle) et
/// fabrique de transport voix (WebRTC réel) sont des frontières par défaut,
/// remplaçables par les tests.
class GenesisCanvasApp extends StatefulWidget {
  const GenesisCanvasApp({
    super.key,
    this.config = const GenesisConfig(),
    this.exitHandler,
    this.errorSink,
    this.assetBundle,
    this.replayDelay,
    this.clock,
    this.voiceTransportFactory,
  });

  final GenesisConfig config;
  final ExitHandler? exitHandler;
  final StringSink? errorSink;
  final AssetBundle? assetBundle;

  /// Attente entre deux messages du rejeu ; `null` : délai réel.
  final ReplayDelay? replayDelay;

  /// Horloge de l'app (frontière « temps ») ; `null` : horloge système.
  final AppClock? clock;

  /// Un transport voix NEUF par démarrage de session ; `null` : WebRTC réel.
  final VoiceTransport Function()? voiceTransportFactory;

  @override
  State<GenesisCanvasApp> createState() => _GenesisCanvasAppState();
}

class _GenesisCanvasAppState extends State<GenesisCanvasApp> {
  late final GetIt _getIt = GetIt.asNewInstance();
  late final Stream<ReplayedMessage>? _replay;
  // Politique de version du fil A2UI : elle suit la source (spec 024, C3).
  late final A2uiWirePolicy _wirePolicy = a2uiWirePolicyOf(
    widget.config,
    recorded: widget.config.scenario != null,
  );
  late final StringSink _errorSink = widget.errorSink ?? io.stderr;
  Future<void>? _pageClosing;

  @override
  void initState() {
    super.initState();
    configureDependencies(
      _getIt,
      config: widget.config,
      errorSink: _errorSink,
      clock: widget.clock,
      voiceTransportFactory: widget.voiceTransportFactory,
    );
    final scenario = widget.config.scenario;
    _replay = scenario == null
        ? null
        : ScenarioPlayer(
            bundle: widget.assetBundle ?? rootBundle,
            // Les versions admises du journal sont celles de sa politique
            // (A2UI 1.0 ou v0.9, C3).
            admittedVersions: switch (_wirePolicy) {
              RecordedWirePolicy(:final admitted) => <String>{
                for (final GenesisWire wire in admitted) wire.version,
              },
              LiveWirePolicy(:final wire) => <String>{wire.version},
            },
            delay: widget.replayDelay,
          ).entries(scenario);
  }

  @override
  void dispose() {
    // La page (descendante) est déjà démontée et a lancé sa fermeture : le
    // graphe n'est libéré qu'après elle.
    final closing = _pageClosing ?? Future<void>.value();
    unawaited(closing.whenComplete(_getIt.reset));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sink = _errorSink;
    final config = widget.config;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: sceneMaterialTheme(),
      // `Material` transparent : fournit le style de texte du thème (sinon
      // repli rouge souligné) sans changer le fond de la page.
      home: Material(
        type: MaterialType.transparency,
        child: GenesisCanvasPage(
          getIt: _getIt,
          // Un catalogue par version A2UI (spec 024, P4) : `genesis` en 1.0
          // sous l'identifiant de la configuration, et en v0.9 (journaux
          // enregistrés) sous l'identifiant hérité `genesis` v1.
          catalogs: <CatalogImplementation>[
            genesisCatalog(catalogId: config.catalogId),
            genesisCatalogV09(),
          ],
          wirePolicy: _wirePolicy,
          replay: _replay,
          onClosing: (closing) => _pageClosing = closing,
          snapshotFactory: (exitHandler) => SnapshotService(
            path: widget.config.snapshotPath,
            exitHandler: exitHandler,
            errorSink: sink,
          ),
          exitHandler: widget.exitHandler ?? io.exit,
          errorSink: sink,
          settings: GenesisCanvasPageSettings(
            orbAttack: config.orbAttack,
            orbRelease: config.orbRelease,
            orbSilenceTimeout: config.orbSilenceTimeout,
            orbSpeakingThreshold: config.orbSpeakingThreshold,
            interruptResumeSilence: config.interruptResumeSilence,
            interruptMaxDuration: config.interruptMaxDuration,
            interruptStopSpan: config.interruptStopSpan,
            sessionCloseTimeout: config.sessionCloseTimeout,
            exitCloseTimeout: config.exitCloseTimeout,
            canvasResetRetries: config.canvasResetRetries,
            canvasResetRetryInterval: config.canvasResetRetryInterval,
            canvasActionRetries: config.canvasActionRetries,
            canvasActionRetryInterval: config.canvasActionRetryInterval,
            canvasActionMaxDuration: config.canvasActionMaxDuration,
            replayMaxGap: config.replayMaxGap,
            replayTick: config.replayTick,
            replayJournalMaxEntries: config.replayJournalMaxEntries,
            replayDefaultSpeed: config.replayDefaultSpeed,
            replayCaptureAt: config.replayCaptureAt,
            protocolExpandedAtStart: config.protocolExpandedAtStart,
          ),
        ),
      ),
    );
  }
}
