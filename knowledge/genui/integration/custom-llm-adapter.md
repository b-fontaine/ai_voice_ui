---
id: genui-custom-llm-adapter
title: Brancher un LLM sur le rendu A2UI (SDK du modèle + flux analysé par a2ui_agent)
tags: [genui, a2ui, a2ui_agent, openai, llm, adapter, integration]
status: verified
updated: 2026-12-04
sources: [https://pub.dev/packages/a2ui_agent/versions/0.6.0, https://pub.dev/packages/a2ui_flutter/versions/0.6.0, https://pub.dev/packages/a2ui_core/versions/0.10.0, https://github.com/a2ui-project/a2ui/blob/main/.agents/skills/a2ui-migration/references/dart_genui_to_1_0.md]
links: [genui-architecture, genui-prompt-builder, genui-user-actions, genui-error-reporting, genui-voice-bridge, genui-migration-to-a2ui-packages, proj-avw-genui-bridge, proj-avw-risks, rt-tool-calling-voice]
---
# Pour tout LLM : l'app appelle le SDK du modèle et lit le texte streamé avec `a2ui_agent`

`a2ui_*` ne fournit ni client de modèle ni `Transport`. L'app appelle son SDK (OpenAI, Gemini, `dartantic_ai`…) avec le prompt de [genui-prompt-builder], lit chaque fragment avec un `ResponseStream` du **même** `A2uiRequestProcessor`, puis passe les messages au `MessageProcessor`. Exemple officiel : `example_v0_9/lib/chat_session.dart` de l'archive `a2ui_flutter` 0.6.0 (Gemini via `dartantic_ai`), un `ChangeNotifier` qui remplace `Conversation`.

```dart
final processor = MessageProcessor<ComponentImplementation>(catalogs: [catalog],
    validationConfig: ValidationConfig.relaxed, reportErrorsOnly: true);
final state = agent.createState();        // miroir des surfaces côté agent, gardé entre les tours
Future<void> runTurn(List<String> history) async {   // historique : à la charge de l'app
  final stream = agent.openStream(state: state);
  void read(List<ResponsePart> parts) {
    for (final p in parts) {
      switch (p) {
        case TextPart(:final text): showText(text);
        case A2uiPart(:final a2ui):
          processor.processMessages(AgentToRendererMessagePayload(a2ui));
      }
    }
  }
  try {
    await for (final c in myLlmClient.stream(systemPrompt, history)) { read(stream.feed(c)); }
    read(stream.close());
  } on A2uiError catch (e) { read(e.partialResults); }   // le flux s'arrête là
}
```
`myLlmClient` est un nom fictif (votre client HTTP ou SDK).

- `RendererState.of(processor)`, ou `StreamedAnswer(agent, renderer: processor)`, applique chaque message au processeur pendant `feed` : plus rien d'autre ne doit alors alimenter ce processeur.
- `openContinuingStream()` lit au-delà d'un bloc rejeté (`ErrorPart`) ; `MessageErrorMapper.map(error)` donne l'`ErrorMessage` à renvoyer au modèle.
- Actions et erreurs du rendu partent au tour suivant, sérialisées par l'app (`ActionMessage`, `ErrorMessage` ; [genui-user-actions], [genui-error-reporting]). L'exemple officiel plafonne à 2 tours d'erreurs consécutifs.
- **Variante tool calling :** un outil dont l'argument est un message A2UI, vérifié par `validatePayload(catalogs, messages)` avant `processMessages` (option citée par le guide de migration ; c'était l'approche `surfaceUpdate` d'ai_voice_widget, proj-avw-genui-bridge).
- La clé API ne doit jamais être dans l'app : proxy backend ou clés éphémères (cf. proj-avw-risks).

⚠️ Pièges
- `a2ui_agent` exporte un `TextPart` : préfixer ou masquer l'import si le SDK du modèle en exporte un aussi (`firebase_ai`, `genai_primitives`). `partialResults` est une extension (`A2uiErrorPartialResults`) : la nommer dans un `show`.
- Un processeur qui lève (sans `reportErrorsOnly: true`) coupe la réponse au premier message refusé, et le `RendererState` de l'agent ne reflète plus le rendu.
- Une réponse imposée en JSON unique (`response_format: json_object`) empêche les balises `<a2ui-json>`.
- `a2ui_agent` retire les espaces autour d'un bloc : les textes de part et d'autre se collent.

## `genui` 0.10.4 (historique jusqu'à la migration du code)
- `implements Transport` autour d'`A2uiTransportAdapter` (`addChunk`, `addMessage`), `Conversation`, prompt par `PromptBuilder.systemPromptJoined()`.
- Ce parseur lisait du JSON nu ou entre balises Markdown ; aucun paquet ne relit ce format (guide, recette (f)).
