# Privis Chat

Aplikasi chat internal perusahaan berbasis AI agent. Setiap user punya agent
pribadi dengan `soul.md` dan `memory.md`, workspace pribadi, serta workspace
proyek yang dibagi ke anggota tim.

Spesifikasi lengkap: [`docs/spesifikasi-p1.md`](docs/spesifikasi-p1.md)

## Status

**M3 — Workspace & Agent.** Sudah ada: workspace pribadi & proyek, member
dengan role (owner/admin/editor/viewer), instruksi proyek, editor `soul.md` &
`memory.md`, riwayat versi, serta UI workspace di desktop dan Android.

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

### Akun awal

Saat database masih kosong, API otomatis membuat admin pertama dari
`BOOTSTRAP_ADMIN_EMAIL` dan `BOOTSTRAP_ADMIN_PASSWORD`:

| Field | Nilai default |
|---|---|
| Email | `admin@privis.local` |
| Password | `Admin12345678` |

Password tersebut **wajib diganti saat login pertama**. Untuk produksi, ganti
`JWT_SECRET`, `BOOTSTRAP_ADMIN_EMAIL`, dan `BOOTSTRAP_ADMIN_PASSWORD` sebelum
deploy.

### Autentikasi

- Access token JWT berumur 15 menit.
- Refresh token dirotasi setiap dipakai; token lama yang dipakai ulang mencabut
  seluruh sesi user.
- Login dikunci 15 menit setelah 5 percobaan gagal.
- Semua endpoint admin membutuhkan role `admin` dan password yang sudah diganti.

Kontrak lengkap ada di [`docs/api/openapi.yaml`](docs/api/openapi.yaml).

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
