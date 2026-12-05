/// API publique de entity_catalog : le contrat du catalogue fermé, la forme du
/// fil A2UI attendue et le validateur.
library;

export 'src/genesis_contract.dart' show GenesisContract;
export 'src/genesis_message_validator.dart' show GenesisMessageValidator;
export 'src/genesis_wire.dart' show GenesisWire;
export 'src/validated_envelope.dart'
    show
        ValidatedEnvelope,
        ValidationAccepted,
        ValidationCodes,
        ValidationIgnored,
        ValidationRejected,
        ValidationVerdict;
