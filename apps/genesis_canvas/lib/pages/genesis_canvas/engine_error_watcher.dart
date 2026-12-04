import 'dart:convert';

import 'package:a2ui_core/a2ui_core.dart' show A2uiRendererError, Subscription;
import 'package:feature_canvas/feature_canvas.dart' show GenesisEngine;

/// Écoute les erreurs que le moteur A2UI signale par `GenesisEngine.onError`.
///
/// `GenesisEngine.apply` ne lève jamais : un message refusé par le moteur, ou
/// une erreur de rendu d'une surface, part sur `onError`. Sans écoute, un
/// rejeu invalide passerait pour réussi. Le compteur [count] permet à
/// l'appelant de sortir avec le code 1 (mode capture).
class EngineErrorWatcher {
  EngineErrorWatcher({required GenesisEngine engine, required this.errorSink}) {
    _subscription = engine.onError(_onError);
  }

  /// Destination des messages d'erreur (`stderr` en prod).
  final StringSink errorSink;

  late final Subscription _subscription;
  int _count = 0;

  /// Nombre d'erreurs du moteur vues depuis la création.
  int get count => _count;

  void _onError(A2uiRendererError error) {
    _count++;
    errorSink.writeln('Erreur du moteur A2UI : ${jsonEncode(error.toJson())}');
  }

  /// Se désabonne du moteur. Idempotent.
  Future<void> dispose() async => _subscription.unsubscribe();
}
