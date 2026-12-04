import 'package:a2ui_core/a2ui_core.dart'
    show
        A2uiRendererError,
        AgentToRendererMessage,
        DeleteSurfaceMessage,
        ErrorMessage,
        MessageProcessor,
        Subscription,
        SurfaceModel,
        ValidationConfig;
import 'package:a2ui_flutter/a2ui_flutter.dart'
    show CatalogImplementation, ComponentImplementation;

/// Couture mince autour du moteur A2UI (`a2ui_core` + `a2ui_flutter`).
///
/// Elle enveloppe un `MessageProcessor` privé, avec **un** catalogue et sans
/// catalogue de base (pdr-0007, pdr-0014), en `ValidationConfig.strict`
/// (pdr-0096 D6). Elle n'expose que ce dont le canevas a besoin : appliquer un
/// message décodé, lire une surface ou une valeur du data model, écouter les
/// erreurs, vider, libérer. Elle n'enveloppe ni `ComponentImplementation`, ni
/// `ComponentProps`, ni `A2uiSurface`.
///
/// Construite par la racine de composition (la page, ou l'hôte Widgetbook) et
/// injectée par constructeur (pdr-0057).
final class GenesisEngine {
  GenesisEngine({required CatalogImplementation catalog})
    : _processor = MessageProcessor<ComponentImplementation>(
        catalogs: <CatalogImplementation>[catalog],
        validationConfig: ValidationConfig.strict,
      );

  /// Version des messages produits localement (remise à vide).
  static const String _version = 'v0.9';

  final MessageProcessor<ComponentImplementation> _processor;

  /// Applique [message] et rend les erreurs du moteur, vide si le message est
  /// accepté. Ne lève jamais : un message refusé est rejeté en entier (rien
  /// n'est appliqué), et ses erreurs partent aussi vers [onError].
  List<ErrorMessage> apply(AgentToRendererMessage message) =>
      _processor.processMessagesWithErrors(message);

  /// Modèle de la surface [id], ou `null` si le moteur ne la connaît pas.
  SurfaceModel<ComponentImplementation>? surfaceOf(String id) =>
      _processor.model.getSurface(id);

  /// Identifiants des surfaces du moteur, dans l'ordre de création.
  List<String> get surfaceIds =>
      List<String>.unmodifiable(_processor.model.allSurfaces.map((s) => s.id));

  /// Valeur du data model de la surface [surfaceId] au pointeur JSON [path] ;
  /// `null` si la surface ou la valeur est absente.
  Object? read(String surfaceId, String path) =>
      surfaceOf(surfaceId)?.dataModel.get(path);

  /// Abonne [listener] aux erreurs du moteur (messages refusés et erreurs de
  /// rendu des surfaces). Le moteur ne rejoue pas les erreurs passées.
  Subscription onError(void Function(A2uiRendererError error) listener) =>
      _processor.model.onError.subscribe(listener);

  /// Supprime toutes les surfaces (remise à vide). Parcourt une **copie** des
  /// identifiants : supprimer en parcourant la collection du modèle lève une
  /// erreur.
  void clear() {
    for (final String id in surfaceIds) {
      apply(DeleteSurfaceMessage(version: _version, surfaceId: id));
    }
  }

  /// Libère le moteur et toutes ses surfaces ; les écouteurs de [onError] ne
  /// reçoivent plus rien.
  void dispose() => _processor.dispose();
}
