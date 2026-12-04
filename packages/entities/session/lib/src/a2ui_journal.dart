import 'dart:collection' show UnmodifiableListView;
import 'dart:math' as math;

import 'session_event.dart' show A2uiEnvelopeReceived;

/// Une enveloppe A2UI enregistrée, avec sa date relative au premier message.
///
/// Seul [raw] est conservé, gelé : le décodage A2UI a lieu dans le gate du
/// canevas, à chaque passage (pdr-0096 D3).
///
/// Le contenu peut provenir d'un modèle de langage : il n'apparaît jamais
/// dans [toString], donc ni dans les logs ni dans un `errorSink`.
final class JournalEntry {
  JournalEntry({
    required this.seq,
    required this.tMs,
    required Map<String, Object?> raw,
    this.agent,
    this.task,
  }) : raw = _freezeMap(raw);

  /// Rang d'enregistrement, croissant depuis 0.
  final int seq;

  /// Millisecondes écoulées depuis le premier message du journal.
  final int tMs;

  /// Enveloppe brute : copie profonde non modifiable.
  final Map<String, Object?> raw;

  final String? agent;
  final String? task;

  /// Reconstruit l'enveloppe à injecter, avec le brut gelé : le gate le
  /// décode tel quel à chaque passage (le moteur ne modifie jamais un message
  /// décodé).
  A2uiEnvelopeReceived toEnvelope() =>
      A2uiEnvelopeReceived(raw: raw, agent: agent, task: task);

  @override
  String toString() => 'JournalEntry(seq: $seq, tMs: $tMs)';
}

Map<String, Object?> _freezeMap(Map<Object?, Object?> source) =>
    Map<String, Object?>.unmodifiable(<String, Object?>{
      for (final MapEntry<Object?, Object?> e in source.entries)
        e.key! as String: _freeze(e.value),
    });

Object? _freeze(Object? value) => switch (value) {
  final Map<Object?, Object?> m => _freezeMap(m),
  final List<Object?> l => List<Object?>.unmodifiable(l.map(_freeze)),
  _ => value,
};

/// Journal en mémoire des enveloppes A2UI reçues en direct, pour le rejeu.
///
/// Jamais sérialisé, écrit sur disque ni journalisé. Au plafond
/// [maxEntries], le journal cesse d'enregistrer au lieu d'évincer les plus
/// anciennes entrées, afin qu'un rejeu ne soit jamais tronqué en son début.
final class A2uiJournal {
  A2uiJournal({required this.maxEntries});

  final int maxEntries;

  final List<JournalEntry> _entries = <JournalEntry>[];
  late final UnmodifiableListView<JournalEntry> _view =
      UnmodifiableListView<JournalEntry>(_entries);
  int? _t0;
  bool _hasCreateSurface = false;

  /// Vue non modifiable des entrées, dans l'ordre d'enregistrement.
  List<JournalEntry> get entries => _view;

  int get length => _entries.length;

  bool get isFull => _entries.length >= maxEntries;

  /// Vrai si une entrée au moins crée une surface (journal « jouable »),
  /// lu sur le brut : un `createSurface` refusé compte aussi, car le journal
  /// garde les messages refusés (pdr-0066 D1).
  bool get hasCreateSurface => _hasCreateSurface;

  /// Enregistre [event] à l'instant [nowMs]. Le premier ajout fixe t0 ;
  /// `tMs` ne décroît jamais, même si l'horloge recule. Sans effet si plein.
  void append(A2uiEnvelopeReceived event, int nowMs) {
    if (isFull) return;
    final int t0 = _t0 ??= nowMs;
    final int previous = _entries.isEmpty ? 0 : _entries.last.tMs;
    _entries.add(
      JournalEntry(
        seq: _entries.length,
        tMs: math.max(previous, nowMs - t0),
        raw: event.raw,
        agent: event.agent,
        task: event.task,
      ),
    );
    if (event.raw.containsKey('createSurface')) _hasCreateSurface = true;
  }

  /// Vide le journal et remet t0 à zéro.
  void clear() {
    _entries.clear();
    _t0 = null;
    _hasCreateSurface = false;
  }
}
