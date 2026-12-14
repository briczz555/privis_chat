# syntax=docker/dockerfile:1

FROM golang:1.26-alpine AS build
WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .
ARG VERSION=dev
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w -X github.com/briczz/privis_chat/backend/internal/httpapi.Version=${VERSION}" \
    -o /out/api ./cmd/api

FROM alpine:3.21
RUN apk add --no-cache ca-certificates tzdata
COPY --from=build /out/api /usr/local/bin/api

USER 65532:65532
EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/api"]
