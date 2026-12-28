# BunnyToon

Aplikasi baca novel Android multi-source (**Fizzo Novel**, **Wattpad**, **NovelToon**) berbasis **Flutter (Dart) + QuickJS**, dengan sinkronisasi akun, bookmark, dan riwayat baca melalui backend REST API ke **Neon PostgreSQL**.

## Fitur Utama

- **Multi-source plugin (QuickJS):** ganti platform langsung lewat dropdown `SELECT PLATFORM` di top bar tanpa rebuild APK kalau nanti plugin di-update.
- **UI Light Mode:** dominan putih bersih, tag/filter chip horizontal di bawah top bar, carousel novel unggulan, grid 2 kolom cover novel, ikon Search di kanan atas, dan floating bottom nav (`Home`, `Library`, `Discover`, `Setting`).
- **Reader:** teks bersih per paragraf, atur ukuran font, pilihan tema baca (`Terang`, `Sepia`, `Gelap`), navigasi bab sebelumnya/berikutnya, dan auto-save posisi baca ke Neon (kalau sudah login).
- **Sinkronisasi Aman ke Neon:** kredensial Neon tidak disimpan di dalam APK. Flutter berkomunikasi ke `backend/` via HTTPS + JWT token.

## Struktur Project

- `assets/plugins/` — plugin JS kontrak seragam (`fizzo.js`, `wattpad.js`, `noveltoon.js`).
- `backend/` — REST API tipis (Hono + TypeScript + `@neondatabase/serverless`) penghubung ke Neon PostgreSQL.
- `lib/core/` — tema light mode, konstanta, dan helper HTML bridge (`html_bridge_helper.dart`).
- `lib/models/` — model data seragam lintas source.
- `lib/engine/` — runtime QuickJS, JS bridge (`dio` + HTML selector), dan `PluginRepository`.
- `lib/data/` — `SecureStorageService`, `ApiClient`, `LibraryRemoteSource`, `SettingsRemoteSource`.
- `lib/shared/widgets/` — `FloatingBottomNav`, `PlatformSwitcher`, `TagFilterBar`, `NovelCard`, `StateViews`.
- `lib/features/` — `main_shell`, `home`, `discover`, `search`, `library`, `detail`, `reader`, `settings`.
- `.github/workflows/build.apk.yml` — workflow otomatis build APK release.

## Setup Backend Neon

1. Buat project PostgreSQL di Neon, salin connection string.
2. Jalankan isi `backend/src/db/schema.sql` di Neon SQL Editor.
3. Salin env dan jalankan server:

```bash
cd backend
cp .env.example .env
# isi DATABASE_URL dan JWT_SECRET di .env
npm install
npm run dev
