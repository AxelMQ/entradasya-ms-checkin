# ==============================================================================
# Dockerfile: ms-checkin (Go Distroless Static - Multi-Stage Non-Root)
# ==============================================================================

# Etapa 1: Compilación estática optimizada
FROM golang:1.25-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY cmd ./cmd
COPY internal ./internal
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /app/ms-checkin-bin ./cmd/api

# Etapa 2: Imagen distroless estática (~2 MB base, sin shell ni gestor de paquetes)
FROM gcr.io/distroless/static-debian12:nonroot AS runner

WORKDIR /app

COPY --from=builder --chown=nonroot:nonroot /app/ms-checkin-bin ./ms-checkin-bin

ENV PORT=8007 \
    GIN_MODE=release

EXPOSE 8007

HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD ["/app/ms-checkin-bin", "-healthcheck"]

USER nonroot:nonroot

ENTRYPOINT ["/app/ms-checkin-bin"]
