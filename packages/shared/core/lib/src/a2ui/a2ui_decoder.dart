import 'package:a2ui_core/a2ui_core.dart'
    show A2uiValidationError, AgentToRendererMessage;

/// Message A2UI v0.9 refusé par [A2uiDecoder].
///
/// Le message d'erreur ne reproduit jamais le corps brut reçu.
class A2uiDecodeException implements Exception {
  const A2uiDecodeException(this.message);

  final String message;

  @override
  String toString() => 'A2uiDecodeException : $message';
}

/// Convertit un JSON brut en [AgentToRendererMessage] (A2UI v0.9).
///
/// Partagé par le rejeu et le flux vivant.
abstract final class A2uiDecoder {
  /// Seule version A2UI acceptée par l'app (pdr-0096 D1), aussi celle des
  /// messages produits localement.
  static const String version = 'v0.9';

  /// Décode [raw], qui doit être un objet JSON (`Map` à clés texte).
  ///
  /// Lève [A2uiDecodeException] si l'entrée n'est pas un objet, si la version
  /// n'est pas exactement `"v0.9"`, si le corps est mal formé ou porte un champ
  /// inconnu.
  static AgentToRendererMessage decode(Object? raw) {
    if (raw is! Map<String, Object?>) {
      throw const A2uiDecodeException('objet JSON attendu');
    }
    // `a2ui_core` lit aussi `"v0.9.1"` et `"1.0"` : l'app reste sur v0.9
    // exactement tant que le fil ne change pas (pdr-0096 D1). La valeur reçue
    // n'est pas recopiée dans l'erreur (elle vient d'un modèle de langage).
    if (raw['version'] != version) {
      throw const A2uiDecodeException('version "$version" attendue');
    }
    try {
      return AgentToRendererMessage.fromJson(raw);
    } on A2uiValidationError catch (e) {
      throw A2uiDecodeException(e.message);
    } on TypeError catch (e) {
      throw A2uiDecodeException('corps de message A2UI mal formé : $e');
    }
  }
}
