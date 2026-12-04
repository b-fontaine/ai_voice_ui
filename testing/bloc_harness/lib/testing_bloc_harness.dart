/// Banc de test des Blocs, partagé par les slices.
library;

import 'dart:async';

import 'package:bloc/bloc.dart';

/// Joue [act] sur le [bloc], le ferme (les events déjà postés sont traités),
/// puis renvoie les états émis dans l'ordre.
///
/// Remplace `blocTest`. Cause d'origine : sous Flutter 3.47, `test_api` 0.7.12
/// empêchait de résoudre `bloc_test` ; elle a disparu sous Flutter 3.50.1, où
/// `bloc_test` 10.0.1 se résout (vérifié le 2026-12-04). Adopter `bloc_test`
/// relève d'une décision du porteur.
Future<List<S>> statesAfter<B extends BlocBase<S>, S>(
  B bloc,
  FutureOr<void> Function(B bloc) act,
) async {
  final List<S> emitted = <S>[];
  final StreamSubscription<S> sub = bloc.stream.listen(emitted.add);
  await act(bloc);
  await Future<void>.delayed(Duration.zero);
  await bloc.close();
  await sub.cancel();
  return emitted;
}
