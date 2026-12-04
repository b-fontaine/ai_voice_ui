---
id: proto-agui-events
title: AG-UI — catalogue des événements
tags: [ag-ui, events, streaming, state, tool-calling]
status: verified
updated: 2026-12-04
sources: [https://docs.ag-ui.com/concepts/events, https://github.com/ag-ui-protocol/ag-ui/blob/main/DEPRECATIONS.md, https://github.com/ag-ui-protocol/ag-ui/releases/tag/release/2026-09-17, https://github.com/ag-ui-protocol/ag-ui/blob/main/spec/README.md]
links: [proto-agui-overview, proto-agui-dart-sdk]
---
# Événements AG-UI (catalogue relu le 2026-12-04, AG-UI 1.0)

Un *run* d'agent émet une suite typée d'événements. La plupart vont par triplets start / contenu / end, avec une variante `*Chunk` qui les compacte.

| Famille | Événements |
|---|---|
| Cycle de vie | `RunStarted`, `RunFinished`, `RunError`, `StepStarted`, `StepFinished` |
| Texte | `TextMessageStart`, `TextMessageContent`, `TextMessageEnd`, `TextMessageChunk` |
| Tool call | `ToolCallStart`, `ToolCallArgs`, `ToolCallEnd`, `ToolCallResult`, `ToolCallChunk` |
| État | `StateSnapshot`, `StateDelta` (JSON Patch), `MessagesSnapshot` |
| Activité | `ActivitySnapshot`, `ActivityDelta` |
| Raisonnement | `ReasoningStart`, `ReasoningMessageStart/Content/End/Chunk`, `ReasoningEnd`, `ReasoningEncryptedValue` |
| Sous-agents | `SubagentStarted`, `SubagentFinished`, `SubagentError` |
| Spéciaux | `Raw`, `Custom` |

- **Dépréciés** : les `THINKING_*`, remplacés par `REASONING_*`. La doc annonce encore leur retrait « in version 1.0.0 », mais 1.0 (2026-09-17) les a gardés en shims : le client TypeScript les convertit en `REASONING_*` à l'entrée, jusqu'au **2027-09-17** (`DEPRECATIONS.md`). Même échéance pour le contenu `binary` (remplacé par les parts `image`/`audio`/`video`/`document`) et les champs à `null` (à omettre).
- Le schéma 1.0 ferme chaque objet (`unevaluatedProperties: false`) ; la tolérance aux champs inconnus est le travail du récepteur (le SDK TS les retire avec un avertissement).
- **Brouillons** : `MetaEvent`, ainsi que les variantes « Extended » de RunStarted (`parentRunId`, `input`) et RunFinished (`outcome`, `result`). Ces champs apparaissent aussi sans label DRAFT dans les sections principales : statut ambigu dans la doc.
- Un `RunFinished` sans `outcome` est lu comme une fin normale émise par un producteur ancien.

## Mapping BLoC (opinion)
- Chaque événement AG-UI devient un event BLoC : un `sealed class AgentEvent` avec un sous-type par famille.
- `StateSnapshot` et `StateDelta` alimentent un état partagé immuable. Les patchs sont appliqués dans le bloc, pas dans les widgets.
- Les événements `Subagent*` permettent d'afficher quel agent travaille (vocal, GenUI, métier).

⚠️ **Pièges**
- Les événements en brouillon peuvent changer. Il faut les ignorer proprement s'ils sont inconnus, avec un default dans le switch.
