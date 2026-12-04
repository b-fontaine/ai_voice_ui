# Agents Genesis Canvas : image minimale, non-root (pdr-0029, pdr-0047).
# Contexte de build : backend/agents. L'agent est choisi par --build-arg AGENT=<nom>
# (binaire ./cmd/agent-<nom>) ; sans valeur, la construction échoue. Un autre binaire de
# cmd/ (l'outil de mesure composer-bench) se construit avec --build-arg CMD=<dossier>.
FROM golang:1.27.4@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 AS build
ARG AGENT
ARG CMD
RUN test -n "$AGENT" || test -n "$CMD"
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/agent ./cmd/${CMD:-agent-${AGENT}}

FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab
COPY --from=build /out/agent /agent
ENTRYPOINT ["/agent"]
