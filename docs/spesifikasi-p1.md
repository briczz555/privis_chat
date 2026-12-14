# Privis Chat — Spesifikasi Teknis P1

Dokumen ini merangkum keputusan produk dan desain teknis untuk fase P1.
Status: **M2 selesai** — auth JWT + refresh rotation, ganti password paksa,
manajemen user admin, audit log, dan perangkat aktif sudah berjalan. Berikutnya
M3 (workspace & agent).

---

## 1. Ringkasan Produk

Aplikasi chat internal perusahaan berbasis **AI agent**. Setiap user memiliki agent
pribadi yang dipersonalisasi lewat `soul.md` dan `memory.md`. User bekerja di
**workspace pribadi** dan **workspace proyek** yang dibagi ke anggota tim dengan
role berbeda. Percakapan berjalan dalam **session**, dan konteks panjang diringkas
otomatis (**compact**) agar tetap hemat token namun nyambung.

### Keputusan yang sudah disepakati

| Aspek | Keputusan |
|---|---|
| Jenis chat | AI agent saja (tanpa chat antar-manusia) |
| Platform | Flutter desktop + Android (APK internal) |
| Backend | Go |
| Database | PostgreSQL |
| Auth | Email + password, akun dibuat admin |
| LLM | Adapter OpenAI-compatible, default OpenCode Go / DeepSeek |
| Session proyek | Shared thread (channel) |
| File upload | Ada sejak P1 |
| Skala awal | 10–50 user, satu node |
| Perilaku agent di channel | Merespons setiap pesan |
| Bahasa UI | Indonesia |
| Deploy | Linux + Docker Compose |
| Repo | Monorepo (`frontend/`, `backend/`), GitHub Actions |

---

## 2. Aktor & Peran

### Level organisasi
- **Admin** — membuat/menonaktifkan akun, reset password, melihat audit log.
- **Member** — user biasa.

### Level workspace proyek
| Aksi | Owner | Admin | Editor | Viewer |
|---|:-:|:-:|:-:|:-:|
| Baca channel & file | ✅ | ✅ | ✅ | ✅ |
| Kirim pesan ke agent | ✅ | ✅ | ✅ | ❌ |
| Upload / hapus file | ✅ | ✅ | ✅ | ❌ |
| Undang / keluarkan member | ✅ | ✅ | ❌ | ❌ |
| Ubah instruksi & memori proyek | ✅ | ✅ | ❌ | ❌ |
| Arsipkan / hapus workspace | ✅ | ❌ | ❌ | ❌ |

`soul.md` dan `memory.md` **pribadi** hanya bisa dibaca pemiliknya. Tidak ada
endpoint yang mengeksposnya ke user lain.

---

## 3. Model Data

```
organizations
users ──1:1── agent_profiles ──1:N── agent_profile_versions
  │
  ├── refresh_tokens
  ├── workspaces (personal | project)
  │      ├── workspace_members
  │      ├── files
  │      └── sessions (personal | channel)
  │             ├── messages ──N:M── files
  │             ├── session_summaries
  │             └── session_queue
  └── audit_logs
```

### Tabel inti

**users**
`id uuid pk · org_id · email citext unique · name · password_hash · must_change_password bool · role (admin|member) · status (active|disabled) · created_at · updated_at · last_login_at`

**agent_profiles**
`user_id uuid pk → users · soul_md text · memory_md text · model text · updated_at`

**agent_profile_versions**
`id · user_id · soul_md · memory_md · note · created_by · created_at`

**workspaces**
`id · org_id · kind (personal|project) · name · slug · owner_id · instructions_md · archived_at · created_at`

- `personal` dibuat otomatis saat akun dibuat.
- `project` dibuat user, punya anggota dan role.

**workspace_members**
`workspace_id · user_id · role (owner|admin|editor|viewer) · created_at` (PK gabungan)

**sessions**
`id · workspace_id · created_by · kind (personal|channel) · title · model · last_message_at · message_count · token_estimate · compacted_at · archived_at · created_at`

Aturan akses:
- `kind=personal` → hanya `created_by`.
- `kind=channel` → semua member workspace; tulis butuh role editor+.

**messages**
`id · session_id · author_id (null = agent) · role (user|assistant|system) · content_md · status (pending|streaming|completed|failed|cancelled) · client_msg_id · reply_to_id · token_in · token_out · error · created_at · completed_at`

- `unique(session_id, client_msg_id)` untuk idempotensi saat retry.
- `content_md` ikut diperbarui selama streaming (partial persist tiap ±500 ms).

**session_summaries**
`id · session_id · up_to_message_id · summary_md · tokens_before · tokens_after · created_at`

**session_queue**
`id · session_id · message_id · status (queued|processing|done|failed) · created_at`
Menjaga urutan giliran agent di channel yang dipakai banyak orang.

**files**
`id · org_id · workspace_id · uploaded_by · name · mime · size · sha256 · storage_key · extraction_status (pending|ready|failed) · extracted_text · created_at`

**audit_logs**
`id · org_id · actor_id · action · target_type · target_id · meta jsonb · created_at`

---

## 4. Autentikasi

Alur akun dibuat admin:

1. Admin membuat user + password awal sementara.
2. `must_change_password = true`.
3. Login pertama → client dipaksa ke layar ganti password sebelum bisa memakai app.
4. Password: minimal 10 karakter, Argon2id.
5. Lock sementara 15 menit setelah 5 login gagal.
6. Access token 15 menit; refresh token 30 hari, **dirotasi** setiap refresh, disimpan sebagai hash.
7. Deteksi reuse refresh token → revoke seluruh sesi device tersebut.
8. User bisa melihat daftar device aktif dan revoke.

Catatan: tidak ada email verifikasi / reset via email di P1. Reset password dilakukan
admin. Email tetap dipakai sebagai username.

---

## 5. API (REST + WebSocket)

Base: `/api/v1`

### Auth
```
POST   /auth/login
POST   /auth/refresh
POST   /auth/logout
POST   /auth/change-password
GET    /auth/me
GET    /auth/devices
DELETE /auth/devices/{id}
```

### Admin
```
GET    /admin/users
POST   /admin/users
PATCH  /admin/users/{id}          # nama, role, status
POST   /admin/users/{id}/reset-password
GET    /admin/audit-logs
```

### Agent pribadi
```
GET    /agent/me
PUT    /agent/me/soul
PUT    /agent/me/memory
GET    /agent/me/versions
POST   /agent/me/versions/{id}/restore
```

### Workspace
```
GET    /workspaces
POST   /workspaces                # project
GET    /workspaces/{id}
PATCH  /workspaces/{id}
DELETE /workspaces/{id}           # arsip
GET    /workspaces/{id}/members
POST   /workspaces/{id}/members
PATCH  /workspaces/{id}/members/{userId}
DELETE /workspaces/{id}/members/{userId}
PUT    /workspaces/{id}/instructions
```

### Session & pesan
```
GET    /workspaces/{id}/sessions
POST   /workspaces/{id}/sessions
GET    /sessions/{id}
PATCH  /sessions/{id}             # judul, arsip
GET    /sessions/{id}/messages?before=&after=&limit=
POST   /sessions/{id}/messages    # body: client_msg_id, content, file_ids[]
POST   /messages/{id}/cancel
POST   /sessions/{id}/compact     # manual
```

### File
```
POST   /files                     # multipart, max 25 MB
GET    /files/{id}
GET    /files/{id}/content        # signed URL / stream
DELETE /files/{id}
```

---

## 6. Protokol WebSocket

Endpoint: `GET /ws` dengan access token. Setelah connect, client subscribe per session:

```json
{ "type": "subscribe", "session_id": "..." }
```

Event dari server:

| Event | Payload penting |
|---|---|
| `message.created` | message lengkap (untuk broadcast ke semua peserta channel) |
| `message.delta` | `message_id`, `seq`, `delta` |
| `message.completed` | message final, usage token |
| `message.failed` | `error` |
| `message.cancelled` | `message_id` |
| `context.compacting` | `session_id` |
| `context.compacted` | `summary_id`, `tokens_before`, `tokens_after` |
| `queue.updated` | daftar pesan menunggu |
| `presence.updated` | user online per channel |
| `file.extracted` | `file_id`, `status` |

`seq` naik per pesan; client mendeteksi gap dan melakukan refetch.

---

## 7. Alur Chat

### Prinsip: server-authoritative
Generation dijalankan server dan **tidak bergantung pada koneksi client**. Client
hanya mengirim input dan menerima stream. Ini kunci agar mobile tetap andal.

### Session pribadi
```
client POST pesan
  → server simpan user message (completed)
  → buat assistant message (pending) + masuk queue
  → worker: build context → panggil LLM → stream delta
  → selesai: status completed, usage disimpan
```

### Channel proyek (shared)
- Agent merespons **setiap** pesan; tidak perlu `@mention`.
- Satu session hanya boleh punya **satu generation aktif**.
- Pesan yang masuk saat agent sibuk tetap disimpan dan antre (FIFO).
- Semua member yang subscribe menerima `message.created` dan delta yang sama.
- UI menampilkan indikator “agent sedang merespons” + jumlah antrean.
- Pesan user menampilkan avatar & nama pengirim.
- Siapa pun dengan role editor+ boleh mengirim; viewer hanya membaca.
- Author boleh membatalkan pesannya yang masih antre; admin workspace boleh
  membatalkan generation yang sedang berjalan.

### Reconnect
1. Client connect ulang dengan token valid.
2. Refetch `GET /sessions/{id}/messages?after=<cursor>`.
3. Baca status tiap pesan: `streaming` → lanjutkan langganan delta; `completed` →
   sudah final; `pending` → tunggu event.
4. Partial content yang sudah tersimpan membuat layar tidak kosong.

### Idempotensi
`client_msg_id` (UUID dari client) mencegah pesan ganda saat retry jaringan.

---

## 8. Compact

### Budget
```
budget = context_window(model) − max_output − system_overhead
```
Model & context window disimpan di config server, bukan hardcode di client.

### Trigger
- Otomatis saat pemakaian ≥ 75% budget.
- Paksa compact sebelum turn berikutnya jika ≥ 90%.
- Manual lewat tombol “Compact sekarang”.

### Context builder
```
1. soul.md (cap ±4.000 token)
2. instruksi proyek
3. memory.md (pinned + bagian terbaru, cap ±1.500 token)
4. ringkasan session terakhir (jika ada)
5. 8–10 pesan terakhir utuh
6. metadata file yang dirujuk
```

### Ringkasan
Prompt meminta output terstruktur:
- Tujuan percakapan
- Keputusan yang sudah diambil
- Constraint / aturan
- Pertanyaan terbuka
- File / artifact penting
- Langkah berikutnya

Riwayat asli **tidak dihapus**. Compact hanya mengubah apa yang dikirim ke model.
Di channel, ringkasan bersifat bersama dan mencatat peserta yang relevan.

---

## 9. Soul & Memory

- `soul.md` = identitas, gaya bahasa, cara kerja, aturan. Diinjeksi sebagai bagian
  system prompt. Disimpan dengan versi; bisa restore.
- `memory.md` = preferensi, fakta, keputusan penting.
- P1: edit manual + tombol **“Simpan ke memory”** pada pesan assistant.
- P2: agent mengusulkan update memori dan user menyetujui (mencegah memori tercemar).
- Batas ukuran: soul 32 KB, memory 64 KB.

---

## 10. File & Attachment

- Format P1: `pdf, docx, txt, md, csv, xlsx, png, jpg`.
- Maks 25 MB per file.
- Alur: upload → MinIO → row `extraction_status=pending` → worker ekstraksi teks →
  `ready` → event `file.extracted`.
- Teks hasil ekstraksi dibatasi (mis. 20.000 karakter per file) saat diinjeksi ke context.
- Gambar: P1 hanya metadata; vision menyusul.
- File bisa dilampirkan ke pesan atau ke workspace proyek.

---

## 11. Stack & Struktur Repo

```
privis_chat/
├── frontend/                  # Flutter (desktop + Android)
│   ├── lib/
│   │   ├── core/              # config, dio, ws, secure storage, theme, router
│   │   └── features/
│   │       ├── auth/
│   │       ├── admin/
│   │       ├── workspace/
│   │       ├── agent/
│   │       ├── chat/
│   │       └── files/
│   ├── test/
│   └── pubspec.yaml
├── backend/                   # Go
│   ├── cmd/api/
│   ├── internal/
│   │   ├── config/ db/ httpapi/ ws/
│   │   ├── auth/ user/ workspace/ session/
│   │   ├── agent/ memory/ compact/
│   │   ├── files/ llm/ worker/ storage/ audit/
│   ├── migrations/
│   ├── go.mod
│   └── Dockerfile
├── docs/
│   ├── spesifikasi-p1.md
│   └── api/openapi.yaml       # kontrak API
├── .github/workflows/
├── docker-compose.yml
├── Makefile
└── README.md
```

Flutter project root ada di `frontend/`, jadi perintah dijalankan dari folder itu
(`cd frontend && flutter run`).

**Go 1.26**: chi · pgx + sqlc · goose · nhooyr/websocket · argon2id · AWS SDK (S3)
**Flutter**: Riverpod Generator · Freezed · Dio · GoRouter · Drift · flutter_secure_storage

Catatan storage: image resmi `minio/minio` dihapus dari Docker Hub pada September
2026. Compose memakai fork komunitas `pgsty/minio`. Karena aplikasi hanya memakai
API S3, backend bisa diganti (RustFS, SeaweedFS, atau S3 perusahaan) tanpa
mengubah kode domain.

### Git workflow

Satu repository, `main` sebagai sumber kebenaran, branch berumur pendek per
pekerjaan. **Bukan** branch permanen per komponen.

| Branch | Fungsi |
|---|---|
| `main` | Selalu bisa di-build & deploy, dilindungi (wajib PR + CI) |
| `feat/<area>-<deskripsi>` | Fitur, mis. `feat/backend-chat-streaming` |
| `fix/<area>-<deskripsi>` | Perbaikan bug |
| `chore/*`, `docs/*` | Perawatan & dokumentasi |
| tag `v0.x.y` | Titik rilis frontend + backend yang sudah teruji bersama |

Commit memakai Conventional Commits dengan scope mengikuti folder:

```
feat(backend/chat): stream assistant deltas via websocket
feat(frontend/chat): render streaming message bubbles
docs(api): add context.compacted payload
```

Cara mencapai traceability yang diinginkan tanpa memisah branch:

1. **Satu PR per fitur** boleh menyentuh `frontend/` dan `backend/` sekaligus,
   sehingga perubahan UI dan API yang bergantung satu sama lain terlihat bersama.
2. **`docs/api/openapi.yaml` jadi kontrak tunggal.** Client Dart digenerate dari
   kontrak ini, jadi ketidakcocokan langsung ketahuan di CI.
3. **`git log -- frontend/`** atau `-- backend/` tetap bisa memfilter riwayat;
   branch terpisah tidak memberi tambahan informasi.
4. **Tag rilis** menandai kombinasi frontend + backend yang sudah diuji end-to-end.
5. **CODEOWNERS** membagi reviewer per folder, bukan per branch.

Alasan branch permanen per komponen dihindari: kedua branch akan menyimpang,
merge makin sering konflik, satu commit tidak bisa diuji end-to-end, dan rilis
frontend/backend bisa tidak sinkron.

Repo terpisah baru masuk akal jika frontend dan backend punya **hak akses berbeda**
atau **siklus rilis yang benar-benar independen**. Dalam kasus itu, tambahkan repo
kontrak (`privis-chat-contract`) berisi OpenAPI agar keduanya tetap sinkron.
Untuk 10–50 user dan tim kecil, monorepo lebih sederhana dan justru lebih mudah
dilacak.

### CI (GitHub Actions)

| Workflow | Trigger | Isi |
|---|---|---|
| `backend.yml` | perubahan `backend/**` | `go vet`, `go test ./...`, build binary, cek migrasi |
| `frontend.yml` | perubahan `frontend/**` | `flutter analyze`, `flutter test`, build APK (manual) |
| `contract.yml` | perubahan `docs/api/**` | validasi OpenAPI, pastikan client Dart tergenerate ulang |

`main` dilindungi: wajib PR, minimal satu review, CI hijau sebelum merge.

---

## 12. Layar Flutter

| Layar | Desktop | Mobile |
|---|---|---|
| Login | form tengah | full screen |
| Ganti password paksa | modal | full screen |
| Daftar workspace | sidebar kiri | drawer |
| Workspace pribadi | tab Soul / Memory / Session | bottom tabs |
| Workspace proyek | tab Channel / File / Member / Instruksi | bottom tabs |
| Chat | panel utama + info kanan | full screen, app bar kontekstual |
| Admin | halaman tabel | list + detail |
| Pengaturan | profil + device | list |

Perbedaan utama: navigasi (sidebar vs drawer/bottom nav), compact indicator
(inline vs badge), dan file (drag-drop vs picker).

Seluruh label UI berbahasa Indonesia. Teks dari agent mengikuti bahasa yang
dipakai user, bukan dipaksa Indonesia.

---

## 13. Milestone P1

1. **M1 — Fondasi** ✅ scaffold repo, config, migrasi DB, Docker Compose, health check, CI.
2. **M2 - Auth & Admin** ✅ login, refresh rotation, ganti password paksa, CRUD user admin, audit log dasar.
3. **M3 — Workspace & Agent**: workspace personal otomatis, CRUD workspace proyek, member & role, soul/memory editor + versi.
4. **M4 — Chat**: session CRUD, kirim pesan, streaming WS, queue channel, reconnect, presence.
5. **M5 — Compact**: context builder, summary, event, indikator UI.
6. **M6 — File**: upload, ekstraksi, lampiran pesan, injeksi ke context.
7. **M7 — Flutter UI & Android**: seluruh layar, build APK release bertanda tangan.

---

## 14. Konfigurasi Environment

```env
APP_ENV=development
HTTP_ADDR=:8080
DATABASE_URL=postgres://...
JWT_SECRET=...
ACCESS_TTL=15m
REFRESH_TTL=720h
BOOTSTRAP_ADMIN_EMAIL=admin@privis.local
BOOTSTRAP_ADMIN_PASSWORD=Admin12345678

S3_ENDPOINT=http://minio:9000
S3_BUCKET=privis
S3_ACCESS_KEY=...
S3_SECRET_KEY=...

LLM_BASE_URL=...
LLM_API_KEY=...
LLM_MODEL=deepseek-v4.1-flash
LLM_CONTEXT_WINDOW=...
LLM_MAX_OUTPUT=...
```

Provider LLM dibuat sebagai interface; OpenCode Go adalah implementasi pertama,
provider lain tinggal menambah adapter tanpa mengubah domain.

---

## 15. Pertanyaan Terbuka

1. Kredensial LLM (base URL + API key OpenCode Go) akan diisi manual ke env?
