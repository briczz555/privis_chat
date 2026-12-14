SHELL := /bin/bash
.DEFAULT_GOAL := help

.PHONY: help up down logs api test fmt frontend analyze build-api

help: ## Tampilkan daftar perintah
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}'

up: ## Jalankan Postgres + MinIO + API via Docker
	docker compose up -d --build

down: ## Hentikan seluruh stack
	docker compose down

logs: ## Ikuti log API
	docker compose logs -f api

api: ## Jalankan API lokal (butuh Go + Postgres)
	cd backend && go run ./cmd/api

test: ## Jalankan test backend
	cd backend && go test ./...

fmt: ## Format kode Go
	cd backend && gofmt -w .

build-api: ## Build binary backend
	cd backend && go build -o bin/api ./cmd/api

frontend: ## Jalankan Flutter di Windows
	cd frontend && flutter run -d windows

analyze: ## Analisis kode Flutter
	cd frontend && flutter analyze
