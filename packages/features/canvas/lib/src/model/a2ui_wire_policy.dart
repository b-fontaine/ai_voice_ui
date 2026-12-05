import 'package:entity_catalog/entity_catalog.dart';

/// Politique de version du fil A2UI d'un [A2uiGate] (spec 024, C3) : elle
/// suit la SOURCE des messages et vit autant que le gate, que la scène soit
/// jouée en direct ou rejouée (acte 4).
sealed class A2uiWirePolicy {
  const A2uiWirePolicy();

  /// Flux vivant du backend (et son rejeu de l'acte 4) : exactement la forme
  /// de [wire] (A2UI 1.0, catalogue `genesis` v2 de la configuration).
  const factory A2uiWirePolicy.live(GenesisWire wire) = LiveWirePolicy;

  /// Journal enregistré (scénario embarqué, mode capture) : la forme est
  /// verrouillée par le premier message dont la `version` est celle d'une des
  /// [admitted], quel que soit son verdict ; un message d'une autre version
  /// est ensuite refusé `bad_version`. La remise à vide déverrouille : le
  /// rejeu du même journal reverrouille à l'identique (pdr-0066, mêmes
  /// verdicts). Lève [ArgumentError] si [admitted] est vide ou si deux de
  /// ses formes ont la même version.
  factory A2uiWirePolicy.recorded(Iterable<GenesisWire> admitted) =
      RecordedWirePolicy;

  /// Versions A2UI admises par la politique.
  Set<String> get versions;
}

/// Voir [A2uiWirePolicy.live].
final class LiveWirePolicy extends A2uiWirePolicy {
  const LiveWirePolicy(this.wire);

  /// Seule forme admise.
  final GenesisWire wire;

  @override
  Set<String> get versions => <String>{wire.version};

  @override
  bool operator ==(Object other) =>
      other is LiveWirePolicy && other.wire == wire;

  @override
  int get hashCode => wire.hashCode;

  @override
  String toString() => 'A2uiWirePolicy.live($wire)';
}

/// Voir [A2uiWirePolicy.recorded].
final class RecordedWirePolicy extends A2uiWirePolicy {
  /// Voir [A2uiWirePolicy.recorded].
  RecordedWirePolicy(Iterable<GenesisWire> admitted)
    : admitted = List<GenesisWire>.unmodifiable(admitted) {
    if (this.admitted.isEmpty) {
      throw ArgumentError.value(
        this.admitted,
        'admitted',
        'aucune forme du fil admise',
      );
    }
    if (versions.length != this.admitted.length) {
      throw ArgumentError.value(
        this.admitted,
        'admitted',
        'deux formes du fil ont la même version',
      );
    }
  }

  /// Formes admises (non modifiables, jamais vides, versions distinctes),
  /// dans l'ordre de préférence ; la première sert à juger les messages reçus
  /// avant tout verrouillage.
  final List<GenesisWire> admitted;

  @override
  Set<String> get versions => <String>{
    for (final GenesisWire wire in admitted) wire.version,
  };

  /// Forme admise dont la version est [version], ou `null`.
  GenesisWire? wireFor(Object? version) {
    for (final GenesisWire wire in admitted) {
      if (wire.version == version) return wire;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is RecordedWirePolicy &&
      other.admitted.length == admitted.length &&
      other.admitted.indexed.every(
        ((int, GenesisWire) e) => admitted[e.$1] == e.$2,
      );

  @override
  int get hashCode => Object.hashAll(admitted);

  @override
  String toString() => 'A2uiWirePolicy.recorded($admitted)';
}
