# AGENTS.md

## Privis Chat

Aplikasi chat internal berbasis AI agent. Monorepo:

- `frontend/` — Flutter (Windows + Android)
- `backend/` — Go API
- `docs/` — spesifikasi dan kontrak OpenAPI

## Konvensi proyek — plugin flutter-clean-starter

Arsitektur: feature-first + Clean Architecture. Detail pola ada di plugin
`flutter-clean-starter` (skill `flutter-feature-scaffold`, subagent
`flutter-architect`).

Backend: Go 1.26 di `backend/`, API `http://localhost:8080`.
Auth API: aktif — JWT bearer + refresh token rotation, bootstrap admin lewat
`BOOTSTRAP_ADMIN_EMAIL`/`BOOTSTRAP_ADMIN_PASSWORD`.

### Kapan WAJIB flutter analyze / dart run build_runner build

- Setelah scaffold fitur baru, atau edit apa pun di `data/`, `domain/`, atau
  `presentation/providers/`.
- Setelah menambah/mengubah field di Entity, Model, DTO, atau Table (Drift).
- Setelah menambah import baru, provider baru, atau mengubah signature
  function/class.
- Setelah mengubah struktur folder (pindah/rename file).

### Kapan TIDAK perlu flutter analyze / build_runner

- Perubahan murni visual di `presentation/screens/` atau `presentation/widgets/`:
  padding, warna, ukuran font, teks statis, spacing, urutan widget — SELAMA
  tidak menambah import baru, tidak mengubah signature function/class, dan tidak
  menyentuh Entity/Model/Provider. Verifikasi cukup lewat hot reload.
- Kalau ragu, tetap jalankan `flutter analyze`.

## Perintah

| Perintah | Fungsi |
|---|---|
| `make up` | Postgres + MinIO + API via Docker |
| `make down` | Hentikan stack |
| `make api` | API lokal (`go run`) |
| `make test` | Test backend |
| `make analyze` | `flutter analyze` |
| `make frontend` | Jalankan app desktop |

## Git

- `main` selalu bisa di-build. Branch pendek per fitur:
  `feat/backend-chat-streaming`, `feat/frontend-chat-screen`.
- Conventional Commits dengan scope folder:
  `feat(backend/chat): ...`, `feat(frontend/chat): ...`.
- Satu PR boleh menyentuh frontend dan backend sekaligus untuk satu fitur.
- `docs/api/openapi.yaml` adalah kontrak bersama; perbarui lebih dulu saat
  mengubah API.
