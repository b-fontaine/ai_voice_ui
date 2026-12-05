import 'dart:convert';

import '../a2ui/a2ui_decoder.dart';

/// Attente injectable entre deux messages (remplaçable dans les tests).
typedef ReplayDelay = Future<void> Function(Duration duration);

/// Un message rejoué : le JSON `message` **brut** de la ligne. Le gate du
/// canevas le décode puis le valide, comme en direct (pdr-0096 D3).
typedef ReplayedMessage = ({Map<String, Object?> raw});

/// Ligne de rejeu invalide : JSON illisible, `t_ms` absent ou décroissant,
/// message absent, refusé par le décodeur A2UI (version non admise, corps),
/// ou de version différente de celle de la première ligne (journal mixte).
class A2uiReplayFormatException implements Exception {
  const A2uiReplayFormatException(this.lineNumber, this.message);

  /// Numéro de ligne (à partir de 1) dans le flux source.
  final int lineNumber;
  final String message;

  @override
  String toString() =>
      'A2uiReplayFormatException(ligne $lineNumber) : $message';
}

/// Rejoue un JSONL de messages A2UI.
///
/// Chaque ligne est `{"t_ms": <délai depuis le début>, "message": {…}}`.
/// Les messages sont émis dans l'ordre, après avoir attendu l'écart entre
/// leur `t_ms` et celui du message précédent.
///
/// Un journal est d'une seule version, prise parmi [admittedVersions] : la
/// première ligne la fixe, toute ligne d'une autre version est refusée
/// (spec 024, P3).
class A2uiReplaySource {
  A2uiReplaySource({
    required this.lines,
    ReplayDelay? delay,
    this.admittedVersions = const <String>{A2uiDecoder.version},
  }) : delay = delay ?? _realDelay;

  /// Lignes JSONL à rejouer.
  final Stream<String> lines;

  /// Versions A2UI qu'un journal peut porter (par défaut
  /// [A2uiDecoder.version] seule).
  final Set<String> admittedVersions;

  /// Attente entre deux messages.
  final ReplayDelay delay;

  static Future<void> _realDelay(Duration duration) =>
      Future<void>.delayed(duration);

  /// Flux des messages bruts, à consommer une seule fois. Chaque ligne est
  /// décodée par [A2uiDecoder] à titre de contrôle seulement : un fichier de
  /// scénario invalide échoue vite ; le message décodé n'est pas transmis.
  Stream<ReplayedMessage> entries() async* {
    var lineNumber = 0;
    var previousMs = 0;
    Set<String>? journalVersion;
    await for (final raw in lines) {
      lineNumber++;
      if (raw.trim().isEmpty) continue;
      final entry = _parse(raw, lineNumber, journalVersion ?? admittedVersions);
      // Admise par le décodeur, donc un `String` de [admittedVersions].
      journalVersion ??= <String>{entry.raw['version']! as String};
      if (entry.tMs < previousMs) {
        throw A2uiReplayFormatException(
          lineNumber,
          't_ms décroissant (${entry.tMs} après $previousMs)',
        );
      }
      final wait = entry.tMs - previousMs;
      if (wait > 0) await delay(Duration(milliseconds: wait));
      previousMs = entry.tMs;
      yield (raw: entry.raw);
    }
  }

  /// Lit la ligne [raw] ; son message doit porter l'une des versions
  /// [admitted] (celle du journal dès la deuxième ligne).
  static ({int tMs, Map<String, Object?> raw}) _parse(
    String raw,
    int lineNumber,
    Set<String> admitted,
  ) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      throw A2uiReplayFormatException(
        lineNumber,
        'JSON invalide : ${e.message}',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw A2uiReplayFormatException(lineNumber, 'objet JSON attendu');
    }
    final tMs = decoded['t_ms'];
    if (tMs is! int || tMs < 0) {
      throw A2uiReplayFormatException(
        lineNumber,
        't_ms manquant ou invalide (entier >= 0 attendu)',
      );
    }
    final message = decoded['message'];
    if (message is! Map<String, dynamic>) {
      throw A2uiReplayFormatException(lineNumber, 'message manquant');
    }
    try {
      A2uiDecoder.decode(message, admitted: admitted);
    } on A2uiDecodeException catch (e) {
      throw A2uiReplayFormatException(lineNumber, e.message);
    }
    return (tMs: tMs, raw: Map<String, Object?>.from(message));
  }
}
