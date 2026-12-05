import 'package:a2ui_core/a2ui_core.dart'
    show A2uiValidationError, AgentToRendererMessage;

/// Message A2UI refusé par [A2uiDecoder].
///
/// Le message d'erreur ne reproduit jamais le corps brut reçu.
class A2uiDecodeException implements Exception {
  const A2uiDecodeException(this.message);

  final String message;

  @override
  String toString() => 'A2uiDecodeException : $message';
}

/// Convertit un JSON brut en [AgentToRendererMessage].
///
/// Partagé par le rejeu et le flux vivant.
abstract final class A2uiDecoder {
  /// Version A2UI du fil (spec 024), égale au `protocolVersion` du contrat
  /// `genesis` v2 ; seule version admise par défaut.
  static const String version = '1.0';

  /// Décode [raw], qui doit être un objet JSON (`Map` à clés texte).
  ///
  /// Lève [A2uiDecodeException] si l'entrée n'est pas un objet, si sa version
  /// n'est pas exactement l'une de [admitted] (par défaut [version] seule),
  /// si le corps est mal formé ou porte un champ inconnu.
  static AgentToRendererMessage decode(
    Object? raw, {
    Set<String> admitted = const <String>{version},
  }) {
    if (raw is! Map<String, Object?>) {
      throw const A2uiDecodeException('objet JSON attendu');
    }
    // `a2ui_core` lit aussi `"v0.9"` et `"v0.9.1"` : seules les versions
    // admises passent. La valeur reçue n'est pas recopiée dans l'erreur
    // (elle vient d'un modèle de langage).
    if (!admitted.contains(raw['version'])) {
      throw A2uiDecodeException('version ${_quoted(admitted)} attendue');
    }
    try {
      return AgentToRendererMessage.fromJson(raw);
    } on A2uiValidationError catch (e) {
      throw A2uiDecodeException(e.message);
    } on TypeError catch (e) {
      throw A2uiDecodeException('corps de message A2UI mal formé : $e');
    }
  }

  /// `"1.0"` ou `"1.0" ou "v0.9"`, dans l'ordre de [versions].
  static String _quoted(Iterable<String> versions) =>
      versions.map((String v) => '"$v"').join(' ou ');
}
