import 'dart:async';

import 'package:a2ui_core/a2ui_core.dart' as a2ui;
import 'package:entity_catalog/entity_catalog.dart';
import 'package:entity_session/entity_session.dart';
import 'package:shared_core/shared_core.dart'
    show A2uiDecodeException, A2uiDecoder, ReplayedMessage;

import 'a2ui_wire_policy.dart';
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
/// Forme du fil : celle de la [policy] (spec 024, C3). En direct
/// ([A2uiWirePolicy.live]), exactement la version et le catalogue de sa
/// [GenesisWire]. Pour un journal enregistré ([A2uiWirePolicy.recorded]), la
/// forme est verrouillée par le premier message dont la `version` est admise,
/// quel que soit son verdict : le validateur est alors reconstruit depuis la
/// [GenesisWire] verrouillée, et tout message d'une autre version est refusé
/// `bad_version`. [reset] déverrouille, donc le rejeu du même journal
/// reverrouille à l'identique (pdr-0066 : mêmes verdicts). Les compensations
/// `deleteSurface` portent la version de la forme en vigueur.
class A2uiGate {
  A2uiGate({required this.policy, this.onRejected})
    : _wire = _initialWire(policy) {
    _validator = _validatorFor(_wire);
  }

  /// Politique de version, fixée pour la vie du gate.
  final A2uiWirePolicy policy;

  /// Reçoit le code de refus (valeur de [ValidationCodes]).
  final void Function(String code)? onRejected;

  /// Forme du fil en vigueur : version décodée et validée, version des
  /// compensations. Pour un journal enregistré non encore verrouillé, la
  /// première forme admise (elle ne juge alors que des versions non admises).
  GenesisWire _wire;

  /// Vrai quand la forme ne peut plus changer avant le prochain [reset] :
  /// toujours en direct, après le premier message de version admise pour un
  /// journal enregistré.
  late bool _locked = policy is LiveWirePolicy;

  late GenesisMessageValidator _validator;
  final StreamController<CanvasCommand> _accepted =
      StreamController<CanvasCommand>();
  final List<StreamController<ValidatedEnvelope>> _branches =
      <StreamController<ValidatedEnvelope>>[];
  StreamSubscription<SessionEvent>? _subscription;
  bool _disposed = false;

  static GenesisWire _initialWire(A2uiWirePolicy policy) => switch (policy) {
    LiveWirePolicy(:final GenesisWire wire) => wire,
    RecordedWirePolicy(:final List<GenesisWire> admitted) =>
      admitted.isEmpty
          ? throw ArgumentError.value(
              policy,
              'policy',
              'aucune forme du fil admise',
            )
          : admitted.first,
  };

  static GenesisMessageValidator _validatorFor(GenesisWire wire) =>
      GenesisMessageValidator(
        wire: wire,
        writableSubPaths: GenesisContract.writableSubPaths,
      );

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

  /// Remet le validateur à zéro (remise à vide de la scène) et, pour un
  /// journal enregistré, déverrouille la forme du fil ; puis pousse
  /// [CanvasResetRequested] dans [accepted], au même point du flux.
  ///
  /// Rend `true` si la remise à vide du canevas est ainsi transmise ; `false`
  /// si [accepted] est déjà fermé (source terminée) ou le gate libéré : c'est
  /// alors à l'appelant de vider le canevas lui-même.
  bool reset() {
    switch (policy) {
      case LiveWirePolicy():
        _validator.reset();
      case RecordedWirePolicy():
        // Retour à l'état initial : le prochain journal reverrouille.
        _wire = _initialWire(policy);
        _validator = _validatorFor(_wire);
        _locked = false;
    }
    if (_disposed || _accepted.isClosed) return false;
    _accepted.add(const CanvasResetRequested());
    return true;
  }

  void _onEvent(SessionEvent event) {
    if (event is! A2uiEnvelopeReceived || _disposed) return;
    _lockOn(event.raw['version']);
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

  /// Journal enregistré non verrouillé : verrouille la forme si [version] est
  /// celle d'une forme admise, et reconstruit le validateur (vide à ce stade :
  /// seul un message de version admise peut y inscrire une surface).
  void _lockOn(Object? version) {
    if (_locked) return;
    final GenesisWire? wire = (policy as RecordedWirePolicy).wireFor(version);
    if (wire == null) return;
    _locked = true;
    if (wire == _wire) return;
    _wire = wire;
    _validator = _validatorFor(wire);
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
