# Privis Chat — Frontend

Aplikasi Flutter untuk Windows dan Android. Lihat dokumentasi utama di
[`../README.md`](../README.md) dan spesifikasi di
[`../docs/spesifikasi-p1.md`](../docs/spesifikasi-p1.md).

## Menjalankan

```bash
flutter pub get
dart run build_runner build
flutter run -d windows
```

Android emulator otomatis memakai `http://10.0.2.2:8080`. Untuk perangkat fisik:

```bash
flutter run --dart-define=API_BASE_URL=http://<ip-mesin>:8080
```

## Struktur

```
lib/
├── core/          # navigation, network, storage, theme, constants
└── features/      # per fitur: data/, domain/, presentation/
```

Setelah mengubah Entity/Model/DTO/Provider, jalankan:

```bash
dart run build_runner build
flutter analyze
```
