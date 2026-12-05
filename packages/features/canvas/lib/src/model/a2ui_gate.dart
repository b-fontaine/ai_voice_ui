import 'dart:async';

import 'package:a2ui_core/a2ui_core.dart' as a2ui;
import 'package:entity_catalog/entity_catalog.dart';
import 'package:entity_session/entity_session.dart';
import 'package:shared_core/shared_core.dart'
    show A2uiDecodeException, A2uiDecoder, ReplayedMessage;

import 'canvas_event.dart';

/// Point de passage unique des messages A2UI avant le moteur (A2 du plan 007).
///
/// Il possède UNE instance de [GenesisMessageValidator] (à état par session),
/// appliquée au flux unique de `SessionEvent`, en direct comme en rejeu
/// (voir [replayEvents]). Pour chaque `A2uiEnvelopeReceived`, dans cet ordre
/// (pdr-0096 D3) : décodage du brut par le moteur (sans état), validation du
/// brut (un refus du décodeur y devient `bad_operation`, après les règles sans
/// état), puis transmission du seul message décodé et accepté. Ensuite :
///
/// - les [validatedBranch] reçoivent TOUS les messages avec leur verdict
///   (panneau du protocole, étagère), y compris les `ignored` ;
/// - [accepted] ne reçoit que les messages `accepted`, plus les
///   `deleteSurface` locaux de compensation, en [A2uiMessageReceived], et
///   les remises à vide ([reset]) en [CanvasResetRequested] ; c'est le flux du
///   `CanvasBloc`. La remise à vide y est placée au point exact où le
///   validateur repart de zéro : l'ordre remise à vide / messages tient à la
///   structure, pas au nombre de microtâches.
///
/// Un message refusé est signalé à [onRejected] avec son code fermé : jamais
/// son contenu (il vient d'un modèle de langage).
///
/// [accepted] est à abonné unique et met en mémoire tant qu'il n'est pas
/// écouté (aucun message perdu si le Bloc s'abonne un peu plus tard) ;
/// un Bloc s'abonne quelques tours de boucle après son `add` : il prend donc
/// une [validatedBranch], à abonné unique, qui garde en mémoire ce qui arrive
/// avant son écoute.
/// La fin et les erreurs de la source sont relayées à [accepted] (le Bloc en
/// déduit « rejeu terminé » ou « rejeu impossible »).
///
/// Forme du fil : A2UI v0.9 (version et liaison de
/// [GenesisWire.legacyV09]) avec le `catalogId` reçu, celui de la
/// configuration. La politique de version qui suit la source (A2UI 1.0 en
/// direct, version verrouillée pour un journal enregistré) arrive avec la
/// tâche T23 de la spec 024.
class A2uiGate {
  A2uiGate({required String catalogId, void Function(String code)? onRejected})
    : this._(
        GenesisWire(
          version: GenesisWire.legacyV09.version,
          catalogId: catalogId,
          bindingKey: GenesisWire.legacyV09.bindingKey,
        ),
        onRejected,
      );

  A2uiGate._(this._wire, this.onRejected)
    : _validator = GenesisMessageValidator(
        wire: _wire,
        writableSubPaths: GenesisContract.writableSubPaths,
      );

  /// Reçoit le code de refus (valeur de [ValidationCodes]).
  final void Function(String code)? onRejected;

  /// Forme du fil : version décodée et validée, version des compensations.
  final GenesisWire _wire;

  final GenesisMessageValidator _validator;
  final StreamController<CanvasCommand> _accepted =
      StreamController<CanvasCommand>();
  final List<StreamController<ValidatedEnvelope>> _branches =
      <StreamController<ValidatedEnvelope>>[];
  StreamSubscription<SessionEvent>? _subscription;
  bool _disposed = false;

  /// Nouvelle branche des messages A2UI avec leur verdict, à abonné unique : les messages validés
  /// depuis cet appel sont mis en mémoire jusqu'à son écoute (aucun n'est
  /// perdu si le consommateur s'abonne un peu plus tard) ; elle se termine
  /// avec le gate. Déjà terminée si le gate est fermé.
  Stream<ValidatedEnvelope> validatedBranch() {
    final StreamController<ValidatedEnvelope> branch =
        StreamController<ValidatedEnvelope>();
    if (_disposed) {
      unawaited(branch.close());
    } else {
      _branches.add(branch);
    }
    return branch.stream;
  }

  /// Commandes à appliquer au canevas, dans l'ordre : messages acceptés,
  /// compensations et remises à vide.
  Stream<CanvasCommand> get accepted => _accepted.stream;

  /// Adapte un flux de rejeu (des bruts) au flux unique de `SessionEvent`.
  /// `raw` est le JSON **brut** du message, tel qu'il a été lu (sans agent ni
  /// tâche), transmis sans copie : le gate décode tel quel ce brut gelé, puis
  /// le valide, comme en direct.
  static Stream<SessionEvent> replayEvents(Stream<ReplayedMessage> replay) =>
      replay.map((entry) => A2uiEnvelopeReceived(raw: entry.raw));

  /// Branche la source (une seule fois). Les événements qui ne sont pas des
  /// messages A2UI sont ignorés.
  void attach(Stream<SessionEvent> events) {
    if (_subscription != null) {
      throw StateError('A2uiGate.attach appelé deux fois.');
    }
    if (_disposed) return;
    _subscription = events.listen(
      _onEvent,
      onError: (Object error, StackTrace stack) {
        if (!_accepted.isClosed) _accepted.addError(error, stack);
      },
      onDone: () => unawaited(_closeStreams()),
    );
  }

  /// Remet le validateur à zéro (remise à vide de la scène), puis pousse
  /// [CanvasResetRequested] dans [accepted], au même point du flux.
  ///
  /// Rend `true` si la remise à vide du canevas est ainsi transmise ; `false`
  /// si [accepted] est déjà fermé (source terminée) ou le gate libéré : c'est
  /// alors à l'appelant de vider le canevas lui-même.
  bool reset() {
    _validator.reset();
    if (_disposed || _accepted.isClosed) return false;
    _accepted.add(const CanvasResetRequested());
    return true;
  }

  void _onEvent(SessionEvent event) {
    if (event is! A2uiEnvelopeReceived || _disposed) return;
    final a2ui.AgentToRendererMessage? decoded = _decode(event.raw);
    final ValidatedEnvelope envelope = _validator.check(
      event.raw,
      agent: event.agent,
      task: event.task,
      decodable: decoded != null,
    );
    for (final StreamController<ValidatedEnvelope> branch in _branches) {
      if (!branch.isClosed) branch.add(envelope);
    }
    switch (envelope.verdict) {
      case ValidationAccepted():
        // Accepté implique décodable (pdr-0096 D4).
        _accepted.add(A2uiMessageReceived(decoded!));
      case ValidationRejected(:final code):
        onRejected?.call(code);
      case ValidationIgnored():
        break;
    }
    for (final String surfaceId in envelope.compensations) {
      _accepted.add(
        A2uiMessageReceived(
          a2ui.DeleteSurfaceMessage(
            version: _wire.version,
            surfaceId: surfaceId,
          ),
        ),
      );
    }
  }

  /// Décode [raw] tel quel, sans copie : `a2ui_core` ne modifie jamais un
  /// message décodé (le data model copie toute valeur reçue, `DataModel._own`),
  /// donc le brut gelé du journal se décode et s'applique directement.
  /// `null` si le moteur refuse le message : le gate ne choisit lui-même
  /// aucun code, le validateur s'en charge.
  a2ui.AgentToRendererMessage? _decode(Map<String, Object?> raw) {
    try {
      return A2uiDecoder.decode(raw, admitted: <String>{_wire.version});
    } on A2uiDecodeException {
      return null;
    }
  }

  Future<void> _closeStreams() async {
    final Future<void> accepted = _accepted.isClosed
        ? Future<void>.value()
        : _accepted.close();
    // Sans abonné, la fin d'un flux à abonné unique n'est jamais notifiée :
    // les branches se ferment sans être attendues.
    for (final StreamController<ValidatedEnvelope> branch in _branches) {
      if (!branch.isClosed) unawaited(branch.close());
    }
    _branches.clear();
    if (_accepted.hasListener) await accepted;
  }

  /// Se désabonne de la source et ferme les flux. Idempotent.
  Future<void> dispose() async {
    _disposed = true;
    final StreamSubscription<SessionEvent>? subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    await _closeStreams();
  }
}
