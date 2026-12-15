# Chauffy — Personal Driver Work Log

> Nama "Chauffy" masih working name.

## 1. Konteks Project
- Aplikasi Flutter (Android & iOS) untuk mencatat jam kerja supir pribadi direktur.
- Jam jemput direktur = jam MULAI kerja supir. Jam antar pulang direktur = jam SELESAI kerja supir.
- Di akhir hari, data dirangkum menjadi summary.
- Project BARU dan terpisah total dari GunaHub: tidak ada database, kode, atau integrasi bersama.
- Pengguna awal: 3 orang (supir, direktur, Henry sebagai developer/admin).

## 2. Status Saat Ini (verifikasi dengan membaca file aktual; laporkan jika berbeda)
- Base project dibuat dengan `flutter create` (platform: android, ios).
- Dependency yang sudah ditambahkan: supabase_flutter, flutter_riverpod, go_router, intl, geolocator, connectivity_plus, sqflite, path.
- File awal: `lib/main.dart`, `lib/app.dart`, `lib/core/config/env.dart`, `lib/core/router/app_router.dart`.
- Folder: `lib/core/{config,router,utils}`, `lib/data/{models,repositories,local}`, `lib/features/{auth,shift,summary}`.
- Supabase: [ISI: sudah/belum dibuat]. Belum ada tabel, RLS, atau function.

## 3. Stack & Keputusan Teknis (sudah ditetapkan)
- Backend: Supabase Free Plan (Postgres, Auth, RLS). Tidak ada server/API sendiri.
- State management: Riverpod. Routing: go_router.
- Config lewat `--dart-define-from-file=env.json`. `env.json` masuk `.gitignore` dan tidak boleh di-commit.
- Aplikasi hanya boleh memakai anon/publishable key. JANGAN PERNAH memakai service_role key di sisi client.
- RLS wajib aktif di SEMUA tabel.
- Migrasi SQL ditulis sebagai file di `supabase/migrations/`, berisi query yang lengkap (bukan potongan), termasuk policy RLS.

## 4. Business Rules — DRAFT (konfirmasi ke Henry sebelum diimplementasikan)
- Jam resmi tercatat memakai waktu server (`now()` Postgres), bukan jam device. Jam device tetap disimpan untuk audit.
- Shift dikelompokkan berdasarkan tanggal jam jemput (`shift_date`), karena shift bisa melewati tengah malam.
- Maksimal satu shift terbuka (belum ada jam antar pulang) per supir.
- Entri saat offline disimpan lokal, disinkron saat online, dan ditandai `is_offline`.
- Setiap koreksi data harus tercatat: siapa yang mengoreksi, kapan, dan nilai lamanya.

## 5. Belum Diputuskan — WAJIB DITANYAKAN, JANGAN DIASUMSIKAN
- Siapa yang menekan tombol Jemput/Antar Pulang: supir, direktur, atau keduanya?
- Role dan hak akses tiap user (siapa yang boleh melihat/mengoreksi data).
- Metode login (email + password, magic link, atau lainnya).
- Aturan lembur (batas jam normal, hari libur/akhir pekan).
- Format summary dan penerimanya (in-app, PDF, Excel, WhatsApp).
- Kebijakan kalau lupa tap Antar Pulang (auto-close, flag incomplete, koreksi admin).
- Jam resmi untuk entri offline (waktu server tidak tersedia saat kejadian).
- Apakah GPS wajib atau opsional, dan apa yang terjadi jika izin lokasi ditolak.

## 6. Aturan Kerja
- Investigasi dulu, laporkan temuan, lalu ajukan rencana. Jangan langsung menulis kode.
- Tunggu persetujuan untuk: skema DB/RLS, perubahan arsitektur, business rule, dan dependency baru.
- Perubahan kecil, terisolasi, dan berisiko rendah boleh langsung dikerjakan setelah investigasi.
- Jangan mengarang. Jangan menganggap file, class, tabel, kolom, API, atau package sudah ada sebelum diverifikasi.
- Cek versi aktual (`flutter --version`, `pubspec.yaml`, `pubspec.lock`) dan dokumentasi resmi terbaru package/Supabase sebelum memakai API-nya. Jangan mengandalkan ingatan.
- Jangan menambah dependency atau lapisan arsitektur yang tidak diperlukan.
- Jangan mengubah bagian yang tidak berkaitan dengan task.
- Jika ada yang tidak bisa diakses atau diverifikasi, sampaikan secara eksplisit.
- Saat merevisi kode/SQL, tampilkan versi lengkap, bukan potongan.
- Komunikasi dalam Bahasa Indonesia.

## 7. Definition of Done (setiap fase)
- `flutter analyze` bersih (tanpa error).
- `flutter test` lulus (tambahkan test untuk logika durasi/summary).
- Aplikasi berhasil dijalankan dengan `flutter run --dart-define-from-file=env.json`.
- Laporkan hasilnya apa adanya, termasuk yang gagal atau belum diuji (misalnya belum diuji di iOS).
- Tidak ada secret yang ikut ter-commit.

## 8. Rencana Fase
1. Skema database, RLS, dan view/function summary (butuh approval).
2. Auth dan role user.
3. Fitur shift: Jemput & Antar Pulang, termasuk GPS.
4. Antrean offline dan sinkronisasi.
5. Summary harian/bulanan dan export.
6. Operasional: keep-alive (Free Plan di-pause setelah 1 minggu tidak aktif) dan backup berkala.