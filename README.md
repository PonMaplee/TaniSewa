# TaniSewa

Aplikasi Flutter untuk mengelola penyewaan traktor dan alat pertanian.

**Repository:** https://github.com/PonMaplee/TaniSewa

| Item | Isi |
|---|---|
| Nama | I Nyoman Gede Darmayasa Tangkas |
| NIM | 2401020030 |
| Mata kuliah | Pemrograman Mobile (IF23P1903), TI PAGI1 |
| Judul aplikasi | TaniSewa - Sewa Traktor dan Alat Pertanian |

## Fitur

- Data alat: traktor, mesin panen, dan pompa air beserta tarif, kapasitas, dan status.
- Data petani dan lahan: luas (are), lokasi, dan jarak.
- Pesanan sewa dengan perhitungan otomatis biaya, jam kerja, dan ongkos angkut.
- Jadwal harian per alat dengan pengecekan bentrok.
- Pesanan multi-hari: traktor 1,5 hektar dipecah menjadi 2 hari kerja.
- Pembayaran tunai atau transfer, status belum bayar, DP, dan lunas.
- Laporan bulanan: tagihan, penerimaan, piutang, dan pendapatan per alat.
- Data tersimpan lokal dengan sqflite dan tetap ada setelah aplikasi ditutup.

## Aturan bisnis

- Traktor Rp 1.500.000 per hektar, mesin panen Rp 2.000.000 per hektar, pompa air Rp 100.000 per hari.
- 1 hektar = 100 are.
- Traktor membutuhkan 8 jam per hektar dan maksimal 8 jam per hari.
- Ongkos angkut Rp 200.000 jika jarak lebih dari 10 km.
- Satu alat tidak bisa dipesan melebihi 480 menit pada tanggal yang sama.
- Pembayaran tidak boleh melebihi sisa tagihan.

Contoh yang diuji:

- Traktor 50 are: Rp 750.000, 240 menit.
- Traktor 1,5 hektar: Rp 2.250.000, 720 menit, 2 hari.
- Jarak 15 km: ongkos Rp 200.000.
- Jarak 10 km: ongkos Rp 0.

## Teknologi

- Flutter stable, Dart 3
- Provider untuk state management
- sqflite untuk database lokal
- go_router untuk navigasi
- intl untuk format Rupiah dan tanggal
- sqflite_common_ffi agar bisa dijalankan di Windows saat pengembangan

## Desain

- Gaya Organic Biophilic: hijau pertanian dengan aksen harvest gold.
- Palet: primary `#15803D`, accent `#CA8A04`, background `#F5F7F1`.
- Font Plus Jakarta Sans, dibundel di `assets/fonts/`.
- Layout responsif dengan batas lebar konten 760 px.
- Preview Windows memakai ukuran jendela ponsel 430 x 880.

## Struktur folder

```text
lib/
  models/       model data dan enum
  logic/        aturan bisnis murni
  services/     database dan repository
  providers/    state management
  screens/      layar aplikasi
  widgets/      widget bersama
test/           unit test aturan bisnis
```

## Cara menjalankan

```bash
flutter pub get
flutter run -d windows
```

Untuk Android, sambungkan perangkat atau emulator lalu jalankan:

```bash
flutter run -d <device-id>
```

## Build APK

```bash
flutter build apk --release
```

APK release tersedia di halaman [Releases](https://github.com/PonMaplee/TaniSewa/releases/latest):

| File | Ukuran | Untuk |
|---|---|---|
| [TaniSewa-release.apk](https://github.com/PonMaplee/TaniSewa/releases/latest/download/TaniSewa-release.apk) | 55,8 MB | Universal, semua perangkat |
| [TaniSewa-arm64-v8a.apk](https://github.com/PonMaplee/TaniSewa/releases/latest/download/TaniSewa-arm64-v8a.apk) | 19,2 MB | HP Android modern |
| [TaniSewa-armeabi-v7a.apk](https://github.com/PonMaplee/TaniSewa/releases/latest/download/TaniSewa-armeabi-v7a.apk) | 16,9 MB | HP lama |

## Pengujian

```bash
flutter test
flutter analyze
```

Status saat ini: 21 unit test lulus dan `flutter analyze` tanpa masalah.

## Layar

1. Beranda: ringkasan pesanan, alat tersedia, pendapatan, dan piutang.
2. Data Alat: CRUD alat.
3. Data Petani: CRUD petani dan lahan.
4. Pesanan: daftar, filter status, dan wizard pembuatan.
5. Detail Pesanan: jadwal, pembayaran, selesai, dan batal.
6. Jadwal: kapasitas harian per alat.
7. Laporan: ringkasan bulanan dan piutang.

## Screenshot

Screenshot diambil dari build Windows dengan data contoh:

| Beranda | Pesanan | Jadwal | Laporan |
|---|---|---|---|
| <img src="docs/screenshots/01-beranda.png" width="230"> | <img src="docs/screenshots/02-pesanan.png" width="230"> | <img src="docs/screenshots/03-jadwal.png" width="230"> | <img src="docs/screenshots/04-laporan.png" width="230"> |

## Catatan pengumpulan

- APK universal: [TaniSewa-release.apk](https://github.com/PonMaplee/TaniSewa/releases/latest/download/TaniSewa-release.apk) (55,8 MB).
- APK arm64 untuk HP Android modern: [TaniSewa-arm64-v8a.apk](https://github.com/PonMaplee/TaniSewa/releases/latest/download/TaniSewa-arm64-v8a.apk) (19,2 MB).
- APK armeabi-v7a untuk HP lama: [TaniSewa-armeabi-v7a.apk](https://github.com/PonMaplee/TaniSewa/releases/latest/download/TaniSewa-armeabi-v7a.apk) (16,9 MB).
- APK memakai debug signing dari template Flutter, cukup untuk demo kelas.
- Naskah video Loom: `docs/NASKAH_DEMO_LOOM.md`.
- Reset data demo sebelum rekaman ulang: `docs/demo/reset-demo.ps1`.
- Video demo 3 sampai 5 menit mengikuti alur di naskah dan belum direkam.
