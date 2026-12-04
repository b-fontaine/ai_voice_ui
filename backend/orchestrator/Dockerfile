# Orchestrateur Genesis Canvas : image minimale, non-root (pdr-0029, pdr-0047).
# Contexte de build : backend/orchestrator.
FROM golang:1.27.4@sha256:6c84d962396dfb090cedb41e7ec9e9f979888641bb159a317a2bcb11c4f99bd5 AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -o /out/orchestrator ./cmd/orchestrator
# Dossier du journal : un volume nommé neuf hérite de son propriétaire et de ses droits.
RUN mkdir -p /out/journal

FROM gcr.io/distroless/static-debian12:nonroot@sha256:afa5c872c891853ca7fcf1f12c3edb23f7eeef36189728842dd51042ff57f7ab
COPY --from=build /out/orchestrator /orchestrator
COPY --from=build --chown=65532:65532 /out/journal /var/lib/genesis/journal
ENTRYPOINT ["/orchestrator"]
