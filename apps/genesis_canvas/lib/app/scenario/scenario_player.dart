import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;
import 'package:shared_core/shared_core.dart';

/// Rejoue un scénario embarqué : lit l'asset `assets/replays/<scénario>.jsonl` et
/// expose chaque message A2UI dans un flux, dans l'ordre, par sa ligne brute
/// (`raw`), que le gate du canevas décode puis valide.
///
/// Le paquet d'assets et l'attente sont injectés (frontières remplaçables),
/// ainsi que les versions A2UI qu'un scénario peut porter (une seule par
/// scénario, voir `A2uiReplaySource`).
class ScenarioPlayer {
  ScenarioPlayer({
    required this.bundle,
    required this.admittedVersions,
    this.delay,
  });

  final AssetBundle bundle;

  /// Versions A2UI admises pour un scénario embarqué.
  final Set<String> admittedVersions;

  final ReplayDelay? delay;

  /// Flux des messages (bruts et décodés) de [scenario], paresseux : la lecture démarre à
  /// l'abonnement et s'arrête à l'annulation. Les erreurs de lecture
  /// (asset absent, ligne invalide) sont des erreurs du flux.
  Stream<ReplayedMessage> entries(String scenario) async* {
    final text = await bundle.loadString(
      'assets/replays/$scenario.jsonl',
      cache: false,
    );
    final lines = Stream<String>.fromIterable(
      const LineSplitter().convert(text),
    );
    yield* A2uiReplaySource(
      lines: lines,
      delay: delay,
      admittedVersions: admittedVersions,
    ).entries();
  }
}
