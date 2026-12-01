# SAKU — Understand Your Money. Own Your Future.

Aplikasi manajemen keuangan pribadi untuk mahasiswa dan anak muda, dibuat dengan **Flutter** untuk Ujian Tengah Praktikum (UTP) Mobile Programming.

## 1. Identitas Proyek

| Item | Isi |
|---|---|
| Nama | `[ISI NAMA LENGKAP]` |
| NPM | `[ISI NPM]` |
| Kelas | `[ISI KELAS]` |
| Judul Aplikasi | SAKU |
| Opsi Data | **Opsi 1 — Local Storage (SharedPreferences)** |
| Repository GitHub | `[ISI LINK REPOSITORY GITHUB]` |

## 2. Deskripsi Aplikasi

SAKU membantu pengguna mencatat pemasukan dan pengeluaran, memantau saldo secara otomatis (`Saldo = Total Pemasukan − Total Pengeluaran`), mengelompokkan transaksi per kategori, dan memahami pola keuangan lewat grafik. Seluruh data disimpan lokal di perangkat sehingga tetap ada setelah aplikasi ditutup.

## 3. Fitur Utama

- **Beranda**: sapaan, tanggal, kartu saldo (bisa disembunyikan/ditampilkan), ringkasan pemasukan & pengeluaran, aksi cepat, 5 transaksi terbaru.
- **Transaksi**: riwayat terbaru dulu, dikelompokkan *Hari Ini / Kemarin / Sebelumnya*, filter (Semua/Pemasukan/Pengeluaran), pencarian judul, geser untuk hapus (dengan konfirmasi), detail, ubah.
- **Tambah/Ubah Transaksi**: satu form untuk tambah & ubah; validasi (judul wajib, nominal > 0, kategori wajib), pilih tanggal, deskripsi opsional.
- **Statistik**: filter Minggu/Bulan/Tahun Ini; total pemasukan, pengeluaran, saldo bersih; donut chart distribusi pengeluaran; bar chart pemasukan vs pengeluaran; kategori pengeluaran paling sering. Semua dihitung dari data tersimpan (tidak ada angka hardcode).
- **Profil**: info aplikasi, mata uang IDR, versi, tentang aplikasi, hapus semua data (dengan konfirmasi).
- Data contoh otomatis hanya pada peluncuran pertama; tidak menimpa data pengguna.

## 4. Teknologi & Package

| Package | Fungsi |
|---|---|
| `provider` | State management (`ChangeNotifier`) |
| `shared_preferences` | Penyimpanan lokal (JSON) |
| `fl_chart` | Donut chart & bar chart |
| `google_fonts` | Font Plus Jakarta Sans |
| `intl` | Format tanggal & angka Indonesia |
| `uuid` | ID transaksi unik |
| `flutter_localizations` | Date picker berbahasa Indonesia |

## 5. Struktur Folder

```
lib/
├── main.dart
├── app/            app.dart, routes.dart, theme/ (colors, typography, theme)
├── models/         transaction_model.dart, category_model.dart
├── services/       storage_service.dart, transaction_service.dart
├── providers/      transaction_provider.dart
├── screens/
│   ├── main_shell.dart            (4 tab + tombol tambah)
│   ├── dashboard/                 dashboard_screen.dart
│   ├── transactions/              transaction_screen, add_transaction_screen, transaction_detail_screen
│   ├── statistics/                statistics_screen.dart
│   └── profile/                   profile_screen.dart
├── widgets/        balance_card, summary_card, transaction_tile, category_icon,
│                   empty_state, custom_bottom_navigation, section_header,
│                   segmented_control, confirm_dialog, responsive_body
└── utils/          currency_formatter, date_formatter, constants
test/               saku_test.dart
docs/               OUTLINE_LAPORAN_UTP.md
```

## 6. Model Data

`TransactionModel`:

```json
{
  "id": "unique_transaction_id",
  "title": "Lunch",
  "amount": 25000,
  "type": "expense",
  "category": "Food",
  "date": "2026-12-01T12:00:00.000",
  "description": "Lunch at campus"
}
```

`type` bernilai `income` atau `expense`. `category` adalah ID kategori (mis. `Food`, `Salary`); label Indonesia ditampilkan lewat `Categories` di `category_model.dart`.

## 7. Implementasi SharedPreferences

- `StorageService` menyimpan seluruh daftar transaksi sebagai **satu string JSON** pada kunci `saku_transactions`, dan flag `saku_seeded` untuk data contoh.
- `TransactionService` membuat ID unik (UUID v4), membuat data contoh hanya bila belum pernah ada data, dan menjadi perantara ke storage.
- `TransactionProvider` memegang daftar di memori, memperbarui UI lebih dulu, lalu menyimpan; jika penyimpanan gagal, data dikembalikan.
- Data rusak ditangani aman: item yang valid tetap dibaca, data mentah dicadangkan di `saku_transactions_corrupt_backup`.

## 8. Alur Navigasi

```
MainShell (IndexedStack, state tiap tab terjaga)
 ├─ Beranda ──┬─ Transaksi Terbaru ─► Detail ─► Ubah (Form)
 │            ├─ Aksi Cepat: Tambah Pemasukan / Pengeluaran ─► Form
 │            └─ Lihat Semua ─► tab Transaksi
 ├─ Transaksi ─► Detail ─► Ubah / Hapus ; geser kiri = Hapus
 ├─ Statistik
 ├─ Profil
 └─ Tombol (+) emas di navigasi bawah ─► Form Tambah Transaksi
```

## 9. Instalasi

Prasyarat: Flutter SDK (Dart ≥ 3.3), VS Code + ekstensi Flutter & Dart, emulator Android/perangkat/Chrome.

Folder ini berisi kode sumber (`lib/`, `pubspec.yaml`, `test/`). Folder platform (`android/`, `web/`) dibuat oleh Flutter:

```bash
cd saku
flutter create . --platforms=android,web --project-name saku
flutter pub get
```

`flutter create .` **tidak menimpa** `lib/` dan `pubspec.yaml` milikmu, hanya menambahkan file platform yang belum ada.

## 10. Menjalankan

```bash
flutter run                 # perangkat/emulator Android yang terhubung
flutter run -d chrome       # Web
flutter build apk --release # APK rilis
```

Catatan: font Google Fonts diunduh saat pertama dijalankan (butuh internet) lalu di-cache. Untuk APK **rilis**, tambahkan izin internet pada `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

## 11. Pengujian

```bash
flutter analyze
flutter test
```

Status pengujian pada saat paket ini dibuat: kode **belum** dijalankan/dianalisis dengan Flutter (SDK tidak tersedia di lingkungan pembuatnya). Yang dilakukan hanya pemeriksaan sintaks kasar (keseimbangan tanda kurung) dan penelaahan manual. Jalankan `flutter analyze` dan `flutter test` di komputermu, lalu perbaiki bila ada pesan error. Checklist uji manual:

- [ ] Data contoh muncul saat peluncuran pertama
- [ ] Tambah / ubah / hapus transaksi, lalu tutup & buka lagi aplikasi (data tetap ada)
- [ ] Saldo = pemasukan − pengeluaran
- [ ] Filter, pencarian, dan empty state
- [ ] Grafik statistik berubah sesuai periode
- [ ] Hapus semua data memunculkan konfirmasi

## 12. Upload ke GitHub

```bash
git init
git add .
git commit -m "SAKU - UTP Mobile Programming"
git branch -M main
git remote add origin https://github.com/<username>/<nama-repo>.git
git push -u origin main
```

Pastikan repository berstatus **Public**, lalu masukkan linknya ke laporan.
