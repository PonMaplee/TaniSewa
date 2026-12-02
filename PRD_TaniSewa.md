# PRD: TaniSewa

**Aplikasi Sewa Traktor dan Alat Pertanian**

| Item | Isi |
|---|---|
| Pemilik | I Nyoman Gede Darmayasa Tangkas |
| NIM | 2401020030 |
| Mata kuliah | Pemrograman Mobile (IF23P1903), TI PAGI1 |
| Dosen | Ida Bagus Kresna Sudiatmika, S.Kom., M.T. |
| Platform | Android, Flutter stable + Dart 3 |
| Versi dokumen | 1.0 |
| Tanggal | 2 Desember 2026 |
| Status | Disetujui untuk implementasi |

---

## 1. Ringkasan

TaniSewa adalah aplikasi Android untuk pemilik usaha penyewaan alat pertanian. Aplikasi mencatat alat, petani, lahan, pesanan, jadwal harian, pembayaran, dan laporan pendapatan. Semua data disimpan di perangkat dan tetap ada setelah aplikasi ditutup.

Pengguna aplikasi hanya satu, yaitu admin atau pemilik usaha. Petani dan lahan adalah data yang dikelola, bukan pengguna yang login. Aplikasi berjalan offline dan tidak membutuhkan server.

Tujuan produk:

1. Mengganti pencatatan manual yang rawan salah hitung.
2. Menghitung biaya sewa, jam kerja, jumlah hari, dan ongkos angkut secara otomatis.
3. Mencegah satu unit alat dipesan melebihi kapasitas harian.
4. Menyediakan status pembayaran dan laporan pendapatan bulanan.

## 2. Latar belakang dan masalah

Pemilik penyewaan alat pertanian biasanya mencatat pesanan di buku atau spreadsheet. Cara ini menimbulkan beberapa masalah:

- Luas lahan dalam are sering dikonversi salah ke hektar.
- Jam kerja traktor tidak dihitung, sehingga dua pesanan bisa bertabrakan pada hari yang sama.
- Ongkos angkut lupa ditagih ketika jarak melewati 10 km.
- Sisa pembayaran dan piutang sulit dilacak.
- Laporan pendapatan bulanan harus dihitung ulang secara manual.

TaniSewa memusatkan semua pencatatan tersebut dan menjalankan aturan bisnis secara konsisten.

## 3. Pengguna dan peran

| Peran | Deskripsi | Kebutuhan |
|---|---|---|
| Admin/pemilik | Satu-satunya pengguna aplikasi | CRUD alat, petani, lahan; membuat pesanan; melihat jadwal; mencatat pembayaran; melihat laporan |
| Petani | Data pelanggan, tidak memakai aplikasi | Dicatat dan dihubungi oleh admin |
| Operator (opsional) | Membantu administrasi harian | Mencatat pesanan dan pembayaran |

Aplikasi tidak memakai login, karena hanya dipakai satu orang di satu perangkat.

## 4. Ruang lingkup

### Termasuk

- CRUD alat beserta tarif dan kapasitas harian.
- CRUD petani dan lahan.
- Pesanan sewa dengan perhitungan otomatis.
- Jadwal harian per unit alat, termasuk pesanan multi-hari.
- Pembayaran sebagian (DP) dan pelunasan.
- Laporan pendapatan dan piutang per bulan.
- Kalender ketersediaan alat sebagai fitur bonus.

### Tidak termasuk

- Login multi-user dan hak akses.
- Marketplace atau aplikasi untuk petani.
- Pembayaran online dan payment gateway.
- GPS dan pelacakan rute.
- Sinkronisasi cloud.
- Notifikasi push.

## 5. Alur utama

1. Admin menambah alat: nama, jenis, tarif, kapasitas harian.
2. Admin menambah petani, lalu lahan milik petani: luas (are), lokasi, jarak (km).
3. Admin membuat pesanan: pilih petani, lahan, alat, dan tanggal mulai.
4. Admin mengisi luas lahan. Untuk pompa air, admin mengisi durasi hari.
5. Aplikasi menghitung biaya sewa, jam kerja, jumlah hari, dan ongkos angkut.
6. Aplikasi mengecek bentrok jadwal pada setiap tanggal yang dibutuhkan.
7. Jika tidak bentrok, pesanan dan baris jadwal disimpan dalam satu transaksi.
8. Admin mencatat pembayaran. Status berubah menjadi DP atau lunas.
9. Laporan bulanan menampilkan pendapatan diterima, total tagihan, dan piutang.

## 6. Kebutuhan fungsional

### FR-01 Beranda

Menampilkan ringkasan operasional hari ini.

- Kartu pesanan hari ini.
- Kartu alat tersedia dan alat penuh.
- Kartu pendapatan bulan berjalan.
- Kartu piutang.
- Tombol cepat: buat pesanan, tambah alat, tambah petani.

Kriteria penerimaan:

- Angka ringkasan diambil dari database, bukan data statis.
- Ada keadaan kosong, memuat, dan error.
- Tombol cepat membuka layar yang sesuai.

### FR-02 Data Alat

- Daftar alat: nama, jenis, tarif, satuan, status.
- Tambah, lihat detail, ubah, hapus.
- Jenis alat: traktor, mesin panen, pompa air.
- Satuan: per hektar atau per hari.
- Status: tersedia, perawatan, nonaktif.

Kriteria penerimaan:

- Nama wajib diisi.
- Tarif harus lebih dari 0.
- Kapasitas harian harus lebih dari 0 untuk alat berbasis jam.
- Alat yang masih dipakai pesanan aktif tidak bisa dihapus. Admin diarahkan mengubah status menjadi nonaktif.
- Perubahan tarif tidak mengubah pesanan lama.

### FR-03 Petani dan Lahan

- Daftar petani dengan nama dan nomor HP.
- Detail petani berisi daftar lahan.
- CRUD petani: nama, nomor HP, alamat.
- CRUD lahan: nama, luas (are), lokasi, jarak (km).

Kriteria penerimaan:

- Nama wajib diisi.
- Nomor HP memakai format Indonesia, minimal 10 digit.
- Luas lahan harus lebih dari 0.
- Jarak tidak boleh negatif.
- Satu petani boleh memiliki banyak lahan.
- Lahan yang sudah dipakai pesanan aktif tidak bisa dihapus.

### FR-04 Pesanan

- Daftar pesanan dengan filter status: dijadwalkan, selesai, batal.
- Wizard pembuatan pesanan:
  1. Pilih petani dan lahan.
  2. Pilih alat dan tanggal mulai.
  3. Isi luas lahan. Untuk pompa air, isi durasi hari.
  4. Ringkasan biaya dan jadwal.
- Ringkasan menampilkan biaya sewa, ongkos angkut, total, jam kerja, dan hari kerja.
- Jika jadwal penuh, tampilkan pesan error dan tanggal alternatif.
- Detail pesanan menampilkan jadwal per hari dan riwayat pembayaran.
- Pesanan bisa dibatalkan. Jadwal yang terkait dilepas.

Kriteria penerimaan:

- Total dihitung ulang setiap kali input berubah.
- Pesanan tidak bisa disimpan jika jadwal bentrok.
- Tanggal mulai tidak boleh sebelum hari ini.
- Pesanan yang sudah selesai atau batal tidak bisa diubah jadwalnya.
- Pembatalan mengembalikan kapasitas harian alat.

### FR-05 Jadwal

- Tampilan per hari dan per alat.
- Menampilkan menit terpakai dari kapasitas harian.
- Pesanan multi-hari muncul di setiap tanggalnya.
- Filter tanggal dan alat.

Kriteria penerimaan:

- Total menit terpakai tidak pernah melebihi 480 menit per alat per hari.
- Pesanan batal tidak muncul sebagai jadwal aktif.
- Bonus: kalender bulanan ketersediaan alat dengan warna hijau, kuning, dan merah.

### FR-06 Pembayaran

- Catat pembayaran: tanggal, jumlah, metode, catatan.
- Metode: tunai atau transfer.
- Status otomatis: belum bayar, DP, lunas.
- Tolak pembayaran yang melebihi sisa tagihan.
- Riwayat pembayaran tampil di detail pesanan.

Kriteria penerimaan:

- Jumlah pembayaran harus lebih dari 0.
- Sisa tagihan dihitung dari total pesanan dikurangi seluruh pembayaran.
- Status berubah otomatis setelah pembayaran disimpan.
- Pembayaran tidak bisa dihapus jika pesanan sudah selesai.

### FR-07 Laporan

- Filter bulan dan tahun.
- Ringkasan: total tagihan, total diterima, piutang, jumlah pesanan.
- Pendapatan per alat.
- Daftar pesanan yang belum lunas.

Kriteria penerimaan:

- Angka laporan konsisten dengan data pembayaran dan pesanan.
- Laporan bisa dibaca tanpa internet.
- Bulan tanpa data menampilkan keadaan kosong, bukan error.

## 7. Aturan bisnis

Semua aturan ditulis sebagai fungsi atau kelas Dart murni di `lib/logic/`, tanpa widget, dan diuji dengan unit test.

| ID | Aturan | Rumus atau contoh |
|---|---|---|
| BR-01 | Tarif alat | Traktor Rp 1.500.000 per hektar. Mesin panen Rp 2.000.000 per hektar. Pompa air Rp 100.000 per hari. |
| BR-02 | Konversi luas | 1 hektar = 100 are. |
| BR-03 | Biaya sewa per hektar | `tarif × (luasAre / 100)`, dibulatkan ke rupiah. |
| BR-04 | Biaya pompa air | `tarif × durasiHari`. |
| BR-05 | Jam kerja traktor | 8 jam per hektar. Maksimal 8 jam atau 480 menit per hari. |
| BR-06 | Pemecahan hari | `menitKerja = ceil(luasAre / 100 × 8 × 60)`. `hariKerja = ceil(menitKerja / 480)`. |
| BR-07 | Ongkos angkut | Rp 200.000 jika `jarakKm > 10`. Jika jarak 10 km atau kurang, ongkos Rp 0. |
| BR-08 | Bentrok jadwal | Jumlah menit terpakai satu unit alat pada satu tanggal tidak boleh melebihi 480 menit. |
| BR-09 | Pompa air | Menempati satu hari penuh, 480 menit, untuk setiap hari sewa. |
| BR-10 | Snapshot harga | Tarif dan jarak disalin ke pesanan saat dibuat. Perubahan data master tidak mengubah pesanan lama. |
| BR-11 | Pembayaran | `sisa = total − jumlah dibayar`. 0 dibayar berarti belum bayar. Sebagian berarti DP. Sisa 0 berarti lunas. |
| BR-12 | Pembulatan | Uang dalam rupiah bulat. Durasi disimpan dalam menit integer. |

### Contoh wajib

| Kasus | Hasil |
|---|---|
| Traktor untuk 50 are | Rp 750.000, 240 menit, 1 hari |
| Traktor untuk 1,5 hektar | Rp 2.250.000, 720 menit, 2 hari (480 + 240) |
| Jarak 15 km | Ongkos angkut Rp 200.000 |
| Jarak 10 km | Ongkos angkut Rp 0 |
| Pompa air 2 hari | Rp 200.000, menempati 2 hari |
| Traktor sudah 480 menit pada tanggal X, lalu pesan 240 menit | Ditolak |
| Total Rp 950.000, dibayar Rp 500.000 | DP |
| Total Rp 950.000, dibayar Rp 1.000.000 | Ditolak |

### Signature fungsi yang disarankan

```dart
int hitungBiayaSewa({
  required int tarif,
  required double luasAre,
  required SatuanAlat satuan,
  int durasiHari = 1,
});

int hitungMenitKerja({
  required double luasAre,
  required double jamPerHektar,
});

List<SlotJadwal> pecahJadwal({
  required DateTime tanggalMulai,
  required int menitKerja,
  int kapasitasHarianMenit = 480,
});

int hitungOngkosAngkut(
  double jarakKm, {
  double batasKm = 10,
  int tarif = 200000,
});

bool cekBentrok({
  required List<SlotJadwal> jadwalBaru,
  required List<SlotJadwal> jadwalAda,
});

StatusPembayaran statusPembayaran({
  required int total,
  required int dibayar,
});
```

## 8. Model data

| Entitas | Field | Catatan |
|---|---|---|
| Alat | id, kode, nama, jenis, satuan, tarif, jamPerHektar, kapasitasHarianMenit, status, createdAt | Satu record mewakili satu unit fisik |
| Petani | id, nama, noHp, alamat, createdAt | |
| Lahan | id, petaniId, nama, luasAre, lokasi, jarakKm, createdAt | Foreign key ke petani |
| Pesanan | id, petaniId, lahanId, alatId, tanggalMulai, luasAre, jarakKm, tarifSnapshot, jenisSnapshot, durasiHari, biayaSewa, ongkosAngkut, total, status, catatan, createdAt | Menyimpan snapshot harga |
| Jadwal | id, pesananId, alatId, tanggal, menitTerpakai, urutan | Satu baris per hari |
| Pembayaran | id, pesananId, tanggal, jumlah, metode, catatan, createdAt | |

Setiap model wajib memiliki `fromMap` dan `toMap`. Gunakan enum untuk jenis alat, satuan, status pesanan, status pembayaran, dan metode pembayaran.

### Skema SQLite

```sql
CREATE TABLE alat (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  kode TEXT NOT NULL UNIQUE,
  nama TEXT NOT NULL,
  jenis TEXT NOT NULL,
  satuan TEXT NOT NULL,
  tarif INTEGER NOT NULL,
  jam_per_hektar REAL NOT NULL DEFAULT 0,
  kapasitas_harian_menit INTEGER NOT NULL DEFAULT 480,
  status TEXT NOT NULL DEFAULT 'tersedia',
  created_at TEXT NOT NULL
);

CREATE TABLE petani (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama TEXT NOT NULL,
  no_hp TEXT NOT NULL,
  alamat TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE lahan (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  petani_id INTEGER NOT NULL REFERENCES petani(id),
  nama TEXT NOT NULL,
  luas_are REAL NOT NULL,
  lokasi TEXT,
  jarak_km REAL NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL
);

CREATE TABLE pesanan (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  petani_id INTEGER NOT NULL REFERENCES petani(id),
  lahan_id INTEGER NOT NULL REFERENCES lahan(id),
  alat_id INTEGER NOT NULL REFERENCES alat(id),
  tanggal_mulai TEXT NOT NULL,
  luas_are REAL NOT NULL,
  jarak_km REAL NOT NULL,
  tarif_snapshot INTEGER NOT NULL,
  jenis_snapshot TEXT NOT NULL,
  durasi_hari INTEGER NOT NULL DEFAULT 1,
  biaya_sewa INTEGER NOT NULL,
  ongkos_angkut INTEGER NOT NULL,
  total INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'dijadwalkan',
  catatan TEXT,
  created_at TEXT NOT NULL
);

CREATE TABLE jadwal (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  pesanan_id INTEGER NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
  alat_id INTEGER NOT NULL REFERENCES alat(id),
  tanggal TEXT NOT NULL,
  menit_terpakai INTEGER NOT NULL,
  urutan INTEGER NOT NULL
);

CREATE TABLE pembayaran (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  pesanan_id INTEGER NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
  tanggal TEXT NOT NULL,
  jumlah INTEGER NOT NULL,
  metode TEXT NOT NULL,
  catatan TEXT,
  created_at TEXT NOT NULL
);

CREATE INDEX idx_jadwal_alat_tanggal ON jadwal(alat_id, tanggal);
CREATE INDEX idx_pesanan_status ON pesanan(status);
CREATE INDEX idx_pembayaran_pesanan ON pembayaran(pesanan_id);
```

## 9. Arsitektur dan teknologi

| Bagian | Pilihan | Alasan |
|---|---|---|
| Framework | Flutter stable, Dart 3 | Sesuai ketentuan UAS |
| State management | Provider | Ringan, mudah dijelaskan saat tanya jawab |
| Database | sqflite | Relasional, cocok untuk pesanan, jadwal, pembayaran |
| Navigasi | go_router | Rute jelas untuk 4 layar atau lebih |
| Format | intl | Rupiah dan tanggal Indonesia |
| Testing | flutter_test | Unit test logika bisnis |

Struktur folder:

```text
lib/
  main.dart
  app.dart
  models/
    alat.dart
    petani.dart
    lahan.dart
    pesanan.dart
    jadwal.dart
    pembayaran.dart
  services/
    database_service.dart
    alat_repository.dart
    petani_repository.dart
    pesanan_repository.dart
    pembayaran_repository.dart
  logic/
    biaya.dart
    jadwal.dart
    pembayaran.dart
    validasi.dart
  providers/
    alat_provider.dart
    petani_provider.dart
    pesanan_provider.dart
    pembayaran_provider.dart
  screens/
    beranda/
    alat/
    petani/
    pesanan/
    jadwal/
    laporan/
  widgets/
    empty_state.dart
    error_state.dart
    loading_state.dart
    rupiah_text.dart
test/
  biaya_test.dart
  jadwal_test.dart
  pembayaran_test.dart
  validasi_test.dart
```

Aturan pemisahan kode:

- `logic/` tidak boleh mengimpor `flutter/material.dart`.
- `screens/` tidak boleh berisi rumus perhitungan.
- `services/` menangani database dan transaksi.
- `providers/` menghubungkan logic, service, dan tampilan.

## 10. State, validasi, dan error

Setiap layar daftar dan detail memiliki tiga keadaan:

1. Memuat: indikator loading.
2. Kosong: ilustrasi atau teks singkat dan tombol tindakan.
3. Error: pesan yang bisa dibaca dan tombol coba lagi.

Validasi form:

| Field | Aturan | Pesan |
|---|---|---|
| Nama alat/petani | Wajib | "Nama wajib diisi." |
| Tarif | > 0 | "Tarif harus lebih dari 0." |
| Luas | > 0 | "Luas harus lebih dari 0 are." |
| Jarak | ≥ 0 | "Jarak tidak boleh negatif." |
| Durasi pompa | ≥ 1 hari | "Durasi minimal 1 hari." |
| Tanggal mulai | Tidak sebelum hari ini | "Tanggal tidak boleh di masa lalu." |
| Pembayaran | > 0 dan ≤ sisa | "Jumlah melebihi sisa tagihan." |

Konfirmasi sebelum tindakan destruktif:

- Hapus alat, petani, atau lahan.
- Batalkan pesanan.
- Hapus pembayaran.

Transaksi database:

- Simpan pesanan dan seluruh baris jadwal dalam satu transaksi.
- Batalkan pesanan dan hapus jadwal dalam satu transaksi.
- Simpan pembayaran dan perbarui status pesanan dalam satu transaksi.

## 11. Rencana unit test

Minimal 8 unit test. Contoh dari PDF wajib masuk.

| File | Kasus | Hasil yang diharapkan |
|---|---|---|
| `biaya_test.dart` | Traktor 50 are | Rp 750.000, 240 menit, 1 hari |
| `biaya_test.dart` | Traktor 1,5 hektar | Rp 2.250.000, 720 menit, 2 hari |
| `biaya_test.dart` | Jarak 15 km | Ongkos Rp 200.000 |
| `biaya_test.dart` | Jarak 10 km | Ongkos Rp 0 |
| `biaya_test.dart` | Pompa air 2 hari | Rp 200.000 |
| `jadwal_test.dart` | 720 menit dipecah | 480 menit hari 1, 240 menit hari 2 |
| `jadwal_test.dart` | Bentrok 480 + 240 menit | Ditolak |
| `pembayaran_test.dart` | Total 950.000, dibayar 500.000 | DP |
| `pembayaran_test.dart` | Total 950.000, dibayar 950.000 | Lunas |
| `pembayaran_test.dart` | Dibayar melebihi total | Ditolak |
| `validasi_test.dart` | Luas 0 atau negatif | Ditolak |

Perintah verifikasi:

```bash
flutter test
flutter analyze
```

Target: semua test lulus dan analyze tanpa error.

## 12. Non-functional requirements

- Aplikasi berjalan penuh tanpa internet.
- Data tetap ada setelah aplikasi ditutup dan dibuka lagi.
- Daftar 1.000 pesanan tetap responsif.
- Tidak ada data pelanggan yang dikirim keluar perangkat.
- Format uang memakai Rupiah dan format tanggal Indonesia.
- Tombol utama mudah dijangkau satu tangan.
- Kontras teks memadai.

## 13. Definition of Done

- [ ] Minimal 4 layar yang saling terhubung.
- [ ] Model data dengan `fromMap` dan `toMap`.
- [ ] Data tersimpan lokal dan persisten.
- [ ] CRUD entitas utama berjalan.
- [ ] Setiap form punya validasi dan pesan error.
- [ ] State management Provider.
- [ ] Folder `models`, `services`, `logic`, `screens`, `widgets`.
- [ ] Minimal 5 unit test, termasuk contoh PDF.
- [ ] Empty, loading, dan error state.
- [ ] `flutter analyze` tanpa error.
- [ ] README berisi nama, NIM, judul, cara menjalankan, dan 4 screenshot.
- [ ] APK release.
- [ ] Video demo 3 sampai 5 menit.

## 14. Rencana kerja 7 hari

| Hari | Target |
|---|---|
| 1 | Setup project Flutter, model, sqflite, seed data |
| 2 | Logic biaya, jadwal, pembayaran, dan unit test |
| 3 | Layar alat, petani, lahan |
| 4 | Wizard pesanan dan pengecekan bentrok |
| 5 | Jadwal, pembayaran, laporan |
| 6 | Empty/loading/error, validasi, `flutter analyze` |
| 7 | APK release, README, screenshot, video demo |

## 15. Asumsi dan risiko

| Asumsi | Dampak jika salah |
|---|---|
| Mesin panen memakai 8 jam per hektar dan maksimal 8 jam per hari | Jadwal dan durasi mesin panen perlu diubah. Konfirmasikan ke dosen. |
| Satu record alat adalah satu unit fisik | Jika satu record mewakili banyak unit, logika bentrok harus diubah. |
| Pompa air menempati satu hari penuh | Jika bisa disewa setengah hari, kapasitas harian perlu diubah. |
| Ongkos angkut dihitung sekali per pesanan | Jika per hari, total pesanan multi-hari berubah. |
| Aplikasi satu pengguna tanpa login | Tidak ada manajemen hak akses. |

Risiko teknis:

- Penjadwalan multi-hari rawan bug. Selesaikan fungsi `pecahJadwal` dan test-nya sebelum membuat UI.
- Transaksi sqflite harus benar agar pesanan dan jadwal tidak pernah setengah tersimpan.
- Perubahan tarif harus memakai snapshot agar laporan lama tidak berubah.

## 16. Keputusan final

| Keputusan | Nilai |
|---|---|
| Nama aplikasi | TaniSewa |
| State management | Provider |
| Database | sqflite |
| Navigasi | go_router |
| Mesin panen | 8 jam per hektar, maksimal 8 jam per hari |
| Model alat | Satu record per unit fisik |
| Pompa air | Satu hari penuh per hari sewa |
| Pembayaran | DP diperbolehkan, kelebihan bayar ditolak |
| Bahasa aplikasi | Indonesia |

## 17. Lampiran: skrip demo video

Durasi 3 sampai 5 menit.

1. Buka Beranda, tunjukkan ringkasan hari ini.
2. Tambah alat traktor dengan tarif Rp 1.500.000 per hektar.
3. Tambah petani dan lahan 50 are dengan jarak 15 km.
4. Buat pesanan. Tunjukkan total Rp 950.000 dan jadwal 4 jam.
5. Buat pesanan traktor 1,5 hektar. Tunjukkan Rp 2.250.000 dan jadwal 2 hari.
6. Coba pesanan yang bentrok. Tunjukkan pesan error.
7. Catat pembayaran DP. Tunjukkan status berubah.
8. Buka laporan bulanan dan tunjukkan piutang.
9. Jalankan `flutter test` dan tunjukkan semua test lulus.

## 18. Riwayat dokumen

| Versi | Tanggal | Perubahan |
|---|---|---|
| 1.0 | 2 Desember 2026 | Draft awal, keputusan teknis ditetapkan |
