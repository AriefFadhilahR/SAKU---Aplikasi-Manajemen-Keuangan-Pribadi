# Outline Laporan UTP Mobile Programming (PDF)

Isi bagian bertanda `[...]` sendiri. Jangan lupa semua screenshot diambil dari aplikasi yang benar-benar dijalankan.

## 1. Identitas & Informasi Proyek
- Nama: [ ]  |  NPM: [ ]  |  Kelas: [ ]
- Judul aplikasi: SAKU — Understand Your Money. Own Your Future.
- Opsi data: Opsi 1 (Local Storage — SharedPreferences)
- Link GitHub: [ ]

## 2. Deskripsi Aplikasi
- Latar belakang: mahasiswa sulit mencatat dan memahami keuangan.
- Konsep: pencatat keuangan pribadi bergaya fintech.
- Fitur utama: beranda & saldo, riwayat transaksi (filter/cari/ubah/hapus), tambah transaksi, statistik grafik, profil.

## 3. Library & Struktur Data
- Daftar package dari `pubspec.yaml`: provider, shared_preferences, fl_chart, google_fonts, intl, uuid, flutter_localizations (tabel fungsi tiap package).
- Skema Local Storage: kunci `saku_transactions` (list JSON) dan `saku_seeded`.
- Contoh JSON satu transaksi + penjelasan field.

## 4. Alur Navigasi & Screenshot
- Diagram alur (lihat bagian 8 README).
- Screenshot + keterangan:
  - [ ] Beranda
  - [ ] Beranda (saldo disembunyikan)
  - [ ] Daftar Transaksi (+ filter/pencarian)
  - [ ] Detail Transaksi
  - [ ] Form Tambah / Ubah (termasuk pesan validasi)
  - [ ] Dialog konfirmasi hapus
  - [ ] Statistik (Minggu / Bulan / Tahun)
  - [ ] Profil

## 5. Penjelasan Kode Utama
Cuplik dan jelaskan singkat:
- `StorageService.saveTransactions()` / `loadTransactions()` — encode/decode JSON, penanganan data rusak.
- `TransactionService.load()` — logika data contoh hanya sekali.
- `TransactionProvider` — `add/update/delete`, getter `balance`, `filtered`, `expenseByCategory`, `chartBuckets`.
- `TransactionModel.toJson()` / `fromJson()`.
- `StatisticsScreen` — pemakaian `PieChart` dan `BarChart` dari data asli.

## 6. Kendala & Solusi
Isi dengan kendala nyata yang kamu temui, misalnya:
- Versi package / dependency konflik → solusi: [ ]
- Font Google belum termuat saat offline → solusi: [ ]
- Error saat `flutter analyze` / `flutter run` → solusi: [ ]
- Data tidak ikut ter-update di UI → solusi: `notifyListeners()` di Provider
