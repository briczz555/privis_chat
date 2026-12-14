# Privis Chat

Aplikasi chat internal perusahaan berbasis AI agent. Setiap user punya agent
pribadi dengan `soul.md` dan `memory.md`, workspace pribadi, serta workspace
proyek yang dibagi ke anggota tim.

Spesifikasi lengkap: [`docs/spesifikasi-p1.md`](docs/spesifikasi-p1.md)

## Status

**M1 — Fondasi.** Yang sudah ada: struktur repo, backend Go dengan health check,
migrasi skema awal, Flutter shell (desktop + Android), Docker Compose, dan CI.

## Struktur

```
frontend/     Flutter (Windows + Android)
backend/      Go API
docs/         Spesifikasi & kontrak OpenAPI
```

## Prasyarat

- Flutter 3.47+
- Go 1.26+
- Docker Desktop

## Quickstart

```bash
# 1. Konfigurasi
cp .env.example .env        # Windows: Copy-Item .env.example .env

# 2. Jalankan Postgres + MinIO + API
docker compose up -d --build

# 3. Cek API
curl http://localhost:8080/healthz

# 4. Jalankan aplikasi
cd frontend
flutter run -d windows
```

Layanan yang berjalan:

| Layanan | URL |
|---|---|
| API | http://localhost:8080 |
| PostgreSQL | `127.0.0.1:5434` |
| MinIO (S3) | http://localhost:9100 |
| MinIO Console | http://localhost:9101 |

> Port host Postgres memakai 5434 karena 5432 dipakai PostgreSQL native di
> mesin pengembangan. Di dalam jaringan Docker tetap `postgres:5432`.

> Image `minio/minio` resmi dihapus dari Docker Hub pada September 2026.
> Compose memakai fork komunitas `pgsty/minio` yang kompatibel. Backend S3 bisa
> diganti (RustFS/SeaweedFS) tanpa mengubah kode aplikasi.

Untuk Android emulator, API default mengarah ke `http://10.0.2.2:8080`.
Untuk perangkat fisik, arahkan ke IP mesin:

```bash
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8080
```

## Perintah

| Perintah | Fungsi |
|---|---|
| `make up` | Jalankan stack Docker |
| `make down` | Hentikan stack |
| `make logs` | Log API |
| `make api` | Jalankan API lokal |
| `make test` | Test backend |
| `make analyze` | Analisis Flutter |
| `make frontend` | Jalankan app desktop |

## Git

Monorepo dengan `main` sebagai sumber kebenaran dan branch pendek per fitur.

```
feat/backend-chat-streaming
feat/frontend-chat-screen
fix/backend-refresh-token
```

Commit memakai Conventional Commits dengan scope folder:

```
feat(backend/chat): stream assistant deltas via websocket
feat(frontend/chat): render streaming message bubbles
```

Kontrak API ada di `docs/api/openapi.yaml` dan menjadi acuan bersama frontend
dan backend.
