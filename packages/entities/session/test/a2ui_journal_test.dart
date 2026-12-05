import 'package:entity_session/entity_session.dart';
import 'package:test/test.dart';
import 'package:testing_a2ui_messages/testing_a2ui_messages.dart';

/// Fil A2UI des messages de test (A2UI 1.0, spec 024).
const A2uiMessages _wire = A2uiMessages();

Map<String, Object?> _delete(String id) => <String, Object?>{
  'version': _wire.version,
  'deleteSurface': <String, Object?>{'surfaceId': id},
};

Map<String, Object?> _create(String id) => <String, Object?>{
  'version': _wire.version,
  'createSurface': <String, Object?>{
    'surfaceId': id,
    'catalogId': 'https://a2ui.org/specification/v0_9/basic_catalog.json',
  },
};

A2uiEnvelopeReceived _event(
  Map<String, Object?> raw, {
  String? agent,
  String? task,
}) => A2uiEnvelopeReceived(raw: raw, agent: agent, task: task);

void main() {
  test('enregistre dans l\'ordre, seq depuis 0, avec agent et tâche', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(_create('a'), agent: 'x', task: 't1'), 1000);
    journal.append(_event(_delete('a')), 1500);

    expect(journal.length, 2);
    expect(journal.entries.map((JournalEntry e) => e.seq), <int>[0, 1]);
    expect(journal.entries.first.agent, 'x');
    expect(journal.entries.first.task, 't1');
    expect(journal.entries.last.agent, isNull);
  });

  test('t0 est fixé au premier ajout, tMs relatif', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(_create('a')), 5000);
    journal.append(_event(_delete('a')), 5750);

    expect(journal.entries.map((JournalEntry e) => e.tMs), <int>[0, 750]);
  });

  test('tMs reste croissant si l\'horloge recule', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(_create('a')), 5000);
    journal.append(_event(_delete('a')), 5400);
    journal.append(_event(_delete('b')), 5100);
    journal.append(_event(_delete('c')), 5600);

    expect(journal.entries.map((JournalEntry e) => e.tMs), <int>[
      0,
      400,
      400,
      600,
    ]);
  });

  test('raw est une copie profonde non modifiable', () {
    final Map<String, Object?> raw = _delete('a');
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(raw), 0);

    (raw['deleteSurface']! as Map<String, Object?>)['surfaceId'] = 'zzz';
    final Map<String, Object?> stored = journal.entries.single.raw;

    expect(
      (stored['deleteSurface']! as Map<String, Object?>)['surfaceId'],
      'a',
    );
    expect(() => stored['x'] = 1, throwsUnsupportedError);
    expect(
      () => (stored['deleteSurface']! as Map<String, Object?>)['x'] = 1,
      throwsUnsupportedError,
    );
  });

  test('entries est une vue non modifiable', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(_create('a')), 0);

    expect(() => journal.entries.clear(), throwsUnsupportedError);
  });

  test('toString n\'expose ni raw ni message', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(_delete('secret-surface')), 0);

    final String text = journal.entries.single.toString();
    expect(text, isNot(contains('secret-surface')));
    expect(text, isNot(contains('deleteSurface')));
  });

  test('plafond : n\'évince pas, cesse d\'enregistrer et expose isFull', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 2);
    expect(journal.isFull, isFalse);
    journal.append(_event(_create('a')), 0);
    journal.append(_event(_delete('a')), 10);
    expect(journal.isFull, isTrue);
    journal.append(_event(_delete('b')), 20);

    expect(journal.length, 2);
    expect(journal.entries.first.seq, 0);
    expect(
      (journal.entries.last.raw['deleteSurface']!
          as Map<String, Object?>)['surfaceId'],
      'a',
    );
  });

  test('clear vide le journal et remet t0 et seq à zéro', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 2);
    journal.append(_event(_create('a')), 1000);
    journal.append(_event(_delete('a')), 2000);
    journal.clear();

    expect(journal.length, 0);
    expect(journal.isFull, isFalse);
    expect(journal.hasCreateSurface, isFalse);

    journal.append(_event(_create('b')), 9000);
    journal.append(_event(_delete('b')), 9100);
    expect(journal.entries.map((JournalEntry e) => e.seq), <int>[0, 1]);
    expect(journal.entries.map((JournalEntry e) => e.tMs), <int>[0, 100]);
  });

  test('hasCreateSurface exige un createSurface', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    expect(journal.hasCreateSurface, isFalse);
    journal.append(_event(_delete('a')), 0);
    expect(journal.hasCreateSurface, isFalse);
    journal.append(_event(_create('a')), 10);
    expect(journal.hasCreateSurface, isTrue);
  });

  test('hasCreateSurface compte un createSurface que le moteur refuse', () {
    // Le journal garde aussi les messages refusés (pdr-0066 D1) : un
    // createSurface de version inconnue reste un createSurface.
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(
      _event(<String, Object?>{..._create('a'), 'version': 'v0.8'}),
      0,
    );
    expect(journal.hasCreateSurface, isTrue);
  });

  test('toEnvelope rend le brut gelé, l\'agent et la tâche', () {
    final A2uiJournal journal = A2uiJournal(maxEntries: 10);
    journal.append(_event(_create('a'), agent: 'x', task: 't'), 0);
    final JournalEntry entry = journal.entries.single;

    final A2uiEnvelopeReceived envelope = entry.toEnvelope();

    expect(
      envelope,
      A2uiEnvelopeReceived(raw: _create('a'), agent: 'x', task: 't'),
    );
    expect(envelope.raw, same(entry.raw));
    expect(() => envelope.raw['x'] = 1, throwsUnsupportedError);
  });
}
