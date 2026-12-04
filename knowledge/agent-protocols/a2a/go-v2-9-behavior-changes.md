---
id: proto-a2a-go-v2-9-changes
title: a2a-go 2.8.0 et 2.9.0 — changements de comportement du client et du serveur
tags: [a2a, go, client, streaming, errors, versions]
status: verified
updated: 2026-12-04
sources: [https://github.com/a2aproject/a2a-go/releases/tag/v2.8.0, https://github.com/a2aproject/a2a-go/releases/tag/v2.9.0, https://github.com/a2aproject/a2a-go/blob/v2.9.0/a2aclient/jsonrpc.go]
links: [proto-a2a-go-executor-lifecycle, proto-a2a-go-v03-compat, ma-backend-sdk-go, proto-a2a-streaming-push]
---
# Monter `a2a-go/v2` de 2.7.0 à 2.9.0 change ce que voit un client JSON-RPC sur les erreurs HTTP et les événements de flux inconnus

Relevé le 2026-12-04 (notes de release et code de `a2aclient` v2.9.0 lus ; montée faite avec des tests de caractérisation écrits sous v2.7.0). v2.9.0 (2026-11-17) exige `go 1.26.0`.

**v2.8.0 (2026-11-06), client**
- Une réponse HTTP non-200 renvoie l'erreur JSON-RPC qu'elle contient (#559).
- `A2A-Version` comparé et envoyé en Major.Minor (#555).
- `CancelTask` n'échoue plus si l'exécution finit d'abord (#521) et ne passe plus la tâche en `failed` quand les relances s'épuisent (#522).
- Événements de statut et d'artefact en cache acceptés (#508) ; reprise d'erreur des intercepteurs de flux (#507).

**v2.9.0, « Behavior Changes »**
- Client : une erreur HTTP **sans corps JSON-RPC** devient un `*a2a.Error` (`ErrUnauthenticated` pour 401, `ErrUnauthorized` pour 403, `ErrServerError` sinon) au lieu d'une erreur simple (#595). Un classement d'erreurs qui retombe sur un cas par défaut peut ne rien voir changer : le vérifier par test.
- Client : une réponse de flux d'un **type d'événement inconnu est ignorée** (journal `debug`) au lieu de terminer le flux en erreur (#532). Une réponse sans aucun champ non nul reste une erreur (« stream response has no payload »). Aucune option publique ne rétablit le mode strict (`eventjson.ErrUnknownEventType` est interne).
- Serveur : historique limité à `Config.HistoryLength` ; `contextId` de l'exécution posé sur une réponse `Message` qui n'en a pas, et `taskId` effacé ; push config absente → `TaskNotFound` ; `NewAgentCardEnforcer` refuse une push config si la carte ne la gère pas.

## Conséquence pour un client (vérifiée par test)
Un événement inconnu **en plus** des événements attendus est sauté et la tâche se termine normalement. Un événement inconnu **à la place** de l'état final n'est pas un succès silencieux : le flux se termine sans état final, que le client doit déjà traiter comme une erreur de protocole ([[proto-a2a-go-executor-lifecycle]]).

⚠️ Pièges
- Avant la montée, figer par des tests de caractérisation le comportement sur 401, 403, 500 sans corps et sur un type d'événement inconnu ; un test qui attendait l'échec du flux doit être réécrit en connaissance de cause.
- Le changement #532 est voulu pour la compatibilité ascendante ; un client qui doit refuser tout type inconnu devrait réanalyser le SSE lui-même (`RoundTripper`), solution lourde.
