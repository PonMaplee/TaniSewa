# Naskah Demo Loom - TaniSewa

**Durasi target:** 4:25 (masih di bawah batas Loom 5 menit)
**Pemilik:** I Nyoman Gede Darmayasa Tangkas (2401020030)
**Aplikasi:** TaniSewa, Flutter + Provider + sqflite

---

## 1. Persiapan sebelum menekan Record

1. Tutup aplikasi TaniSewa. Aplikasi harus dalam keadaan tertutup saat rekaman mulai, supaya pembukaan di awal video membuktikan data tetap tersimpan.
2. Data demo sudah disiapkan: 3 alat, 3 petani, 3 lahan, dan 3 pesanan. Kondisi awal:
   - Traktor Mini, 24 Des, Wayan, 50 are, total Rp950.000, sudah bayar DP Rp500.000.
   - Traktor Mini, 25 Des, Made, 150 are, total Rp2.250.000, jadwal 25 Des 8 jam dan 26 Des 4 jam, sudah bayar DP Rp1.000.000.
   - Pompa Air 3 Inci, 21 Des, Wayan, 2 hari, Rp400.000, selesai dan lunas.
   - Ketut Suarta dengan lahan Sawah Ketut 50 are, jarak 8 km, belum punya pesanan.
3. Kalau rekaman diulang, tutup aplikasi lalu jalankan:
   ```powershell
   powershell -ExecutionPolicy Bypass -File D:\project\TaniSewa\docs\demo\reset-demo.ps1
   ```
4. Rekam dengan Loom:
   - Pilih **Screen capture** kalau mau sekaligus menampilkan kode dan terminal.
   - Pilih **Window capture** untuk TaniSewa kalau ingin tampilan ponsel yang bersih. Naskah utama di bawah tidak memerlukan layar kode.
   - Kamera boleh dimatikan supaya tidak menutupi navigasi bawah.
   - Mic aktif, system audio mati.
5. Matikan notifikasi Windows (Focus Assist / Do Not Disturb), tutup chat dan browser yang memuat data pribadi.
6. Jika memakai screen capture di layar 2048 x 1152: tarik jendela TaniSewa ke sekitar 840 x 860 sebelum mulai, supaya teks terbaca. Jangan maximize.
7. Sebelum mulai, pastikan data yang tampil sudah benar: Beranda menunjukkan **1 pesanan hari ini**, **2/3 alat tersedia**, **Rp1.900.000 pendapatan bulan ini**, **Rp1.700.000 piutang aktif**, dan jadwal **Traktor Mini 4 jam**.
8. Loom membatasi rekaman gratis 5 menit. Naskah ini selesai sekitar 4:25, jadi masih ada ruang 35 detik untuk jeda klik.

---

## 2. Naskah utama (4:25)

### 0:00 - 0:14 | Buka aplikasi dan perkenalan

**Di layar:** Mulai rekaman di desktop, lalu buka TaniSewa. Jendela terbuka di Beranda dan data langsung tampil.

**Narasi:**
> Halo, saya I Nyoman Gede Darmayasa Tangkas, NIM dua empat nol satu nol dua nol nol tiga nol. Ini TaniSewa, aplikasi Flutter untuk mengelola penyewaan traktor dan alat pertanian. Saya buka aplikasinya, dan data dari sesi sebelumnya masih ada.

### 0:14 - 0:32 | Beranda

**Di layar:** Arahkan kursor pelan-pelan ke kartu ringkasan, aksi cepat, lalu kartu jadwal hari ini.

**Narasi:**
> Di Beranda ada ringkasan pesanan hari ini, alat yang tersedia, pendapatan bulan ini, dan piutang. Ada juga aksi cepat untuk membuat pesanan, mengelola alat, dan data petani. Saya mulai dari Data Alat.

### 0:32 - 1:08 | Data Alat: CRUD dan validasi

**Di layar:**
1. Klik **Data alat**.
2. Tunjukkan tiga alat: Traktor Mini, Pompa Air 3 Inci, Mesin Panen Padi.
3. Klik **Tambah alat**. Langsung klik **Simpan** tanpa mengisi apa pun. Tunjukkan pesan validasi di field Kode, Nama, dan Tarif.
4. Isi **Kode** `TR-02`, **Nama** `Traktor Cadangan`, **Tarif** `1500000`. Biarkan jenis Traktor, satuan per hektar, jam 8, dan kapasitas 480.
5. Klik **Simpan**. Alat baru muncul di daftar.
6. Klik alat baru itu, ubah nama menjadi `Traktor Cadangan 2`, klik **Simpan**.
7. Buka menu tiga titik pada Traktor Cadangan 2, pilih **Hapus**, lalu konfirmasi **Hapus**.

**Narasi:**
> Data alat berisi traktor, mesin panen, dan pompa air beserta tarifnya. Saya tambah alat baru. Kalau langsung disimpan, form menampilkan pesan validasi. Saya isi kode TR nol dua, nama Traktor Cadangan, dan tarif satu juta lima ratus ribu rupiah per hektar. Simpan. Lalu saya ubah namanya, dan hapus. Jadi tambah, lihat, ubah, dan hapus sudah berjalan.

### 1:08 - 1:28 | Petani dan Lahan

**Di layar:**
1. Klik panah kembali ke Beranda.
2. Klik **Data petani**.
3. Tunjukkan daftar tiga petani. Klik **Wayan Sutrisna**.
4. Tunjukkan detail Sawah Wayan: 50 are, 15 km, lokasi Senganan.
5. Klik panah kembali dua kali untuk kembali ke Beranda.

**Narasi:**
> Data petani menyimpan nama dan nomor HP. Di detail petani ada daftar lahan: luas dalam are, lokasi, dan jarak. Contohnya Sawah Wayan, 50 are, jarak 15 kilometer. Data ini nanti dipakai saat membuat pesanan.

### 1:28 - 2:38 | Pesanan: perhitungan, bentrok, dan multi-hari

**Di layar:**
1. Di Beranda, klik **Pesanan baru**.
2. Pilih **Petani** `Ketut Suarta`, **Lahan** `Sawah Ketut`, **Alat** `Traktor Mini`.
3. Biarkan tanggal hari ini, 24 Des. Isi **Luas lahan** `50`.
4. Tunjukkan ringkasan: biaya sewa Rp750.000, ongkos angkut Rp0, total Rp750.000, jam kerja 4 jam, hari kerja 1 hari.
5. Klik tanggal, pilih **25 Des 2026**. Klik **Simpan pesanan**. Tunjukkan dialog error jadwal penuh. Klik **Tutup**.
6. Ubah tanggal kembali ke **24 Des 2026**. Klik **Simpan pesanan**. Tunjukkan snackbar berhasil.
7. Buka tab **Pesanan**. Klik kartu **Made Wirawan, Lahan Made, Traktor Mini, Rp2.250.000**.
8. Tunjukkan detail: luas 150 are atau 1,50 hektar, biaya sewa Rp2.250.000, ongkos angkut Rp0, total Rp2.250.000, dan jadwal 2 hari: 25 Des 8 jam, 26 Des 4 jam.

**Narasi:**
> Sekarang saya buat pesanan. Pilih petani Ketut, lahan Sawah Ketut 50 are, dan Traktor Mini. Tarif traktor satu juta lima ratus ribu rupiah per hektar, jadi 50 are sama dengan tujuh ratus lima puluh ribu rupiah. Jarak 8 kilometer, jadi tidak ada ongkos angkut. Totalnya tujuh ratus lima puluh ribu rupiah, jam kerja 4 jam, satu hari. Saya coba tanggal 25 Desember. Traktor sudah penuh 8 jam, jadi sistem menolak dan menampilkan pesan. Saya ganti ke tanggal 24. Masih tersisa 4 jam, pesanan berhasil disimpan. Ini contoh pesanan 1,5 hektar. Biayanya dua juta dua ratus lima puluh ribu rupiah, jam kerja 12 jam, dan dipecah jadi dua hari: 8 jam tanggal 25, lalu 4 jam tanggal 26.

### 2:38 - 3:03 | Jadwal

**Di layar:**
1. Klik panah kembali ke daftar pesanan, lalu tab **Jadwal**.
2. Tanggal default hari ini, 24 Des: Traktor Mini 480 dari 480 menit, dua pesanan masing-masing 4 jam.
3. Klik panah kanan ke **25 Des**: Traktor Mini penuh 480 menit, 8 jam.
4. Klik panah kanan ke **26 Des**: Traktor Mini 240 dari 480 menit, 4 jam.

**Narasi:**
> Di Jadwal, kapasitas harian tiap alat terlihat. Tanggal 24 sudah penuh 480 menit: dua pesanan, masing-masing 4 jam. Tanggal 25 penuh 8 jam. Tanggal 26 baru terpakai 240 menit, sisa 4 jam, karena pesanan 1,5 hektar dipecah ke hari berikutnya. Kalau kapasitas penuh, pesanan baru akan ditolak.

### 3:03 - 3:28 | Pembayaran

**Di layar:**
1. Buka tab **Pesanan**.
2. Klik kartu **Wayan Sutrisna, Sawah Wayan, Traktor Mini, Rp950.000**.
3. Di bagian Pembayaran, klik **Tambah**.
4. Isi **Jumlah** `450000`, metode biarkan Tunai. Klik **Simpan**.
5. Tunjukkan status berubah menjadi **Lunas**, sudah dibayar Rp950.000, sisa Rp0.
6. Klik panah kembali ke daftar pesanan.

**Narasi:**
> Setelah pesanan, saya catat pembayaran. Pesanan Wayan totalnya sembilan ratus lima puluh ribu rupiah dan sudah bayar DP lima ratus ribu. Sisanya empat ratus lima puluh ribu rupiah. Saya masukkan empat ratus lima puluh ribu, simpan, dan statusnya berubah menjadi Lunas. Kalau jumlahnya melebihi sisa tagihan, sistem akan menolak.

### 3:28 - 3:36 | Empty state

**Di layar:** Di daftar pesanan, klik filter **Batal**. Tampilan data kosong muncul. Klik **Semua** lagi.

**Narasi:**
> Filter Batal belum ada isinya, jadi muncul tampilan data kosong.

### 3:36 - 3:56 | Laporan

**Di layar:** Buka tab **Laporan**. Tunjukkan kartu ringkasan, pendapatan per alat, dan daftar Pesanan belum lunas. Angka setelah transaksi tadi: total tagihan Rp4.350.000, diterima Rp2.350.000, piutang Rp2.000.000, 4 pesanan.

**Narasi:**
> Di Laporan bulan Desember, total tagihan, uang diterima, piutang, dan jumlah pesanan dihitung otomatis. Setelah pembayaran tadi, angka diterima naik dan piutang turun. Ada juga pendapatan per alat dan daftar pesanan yang belum lunas.

### 3:56 - 4:25 | Penutup

**Di layar:** Kembali ke tab **Beranda**. Tampilkan ringkasan terbaru: 2 pesanan hari ini, pendapatan Rp2.350.000, piutang Rp2.000.000.

**Narasi:**
> Semua fitur wajib sudah berjalan: data alat, petani dan lahan, pesanan dengan perhitungan otomatis, jadwal multi-hari, pembayaran, dan laporan. Struktur kode dipisah ke models, services, logic, providers, screens, dan widgets. State management memakai Provider, database sqflite, dan aturan bisnis diuji dengan 21 unit test. Kode ada di repository GitHub, README berisi cara menjalankan dan screenshot, dan APK release ada di folder dist. Terima kasih.

**Stop rekaman.** Total sekitar 4:25.

---

## 3. Kalau waktu mepet (potong 20-30 detik)

Urutan yang paling aman dilewati:
1. Bagian 3:28 - 3:36 (empty state), hemat 8 detik.
2. Langkah tambah lahan tidak ada di naskah, jadi tidak perlu dipotong.
3. Pada bagian penutup, potong kalimat struktur kode, hemat sekitar 8 detik.
4. Pada bagian Data Alat, lewati langkah ubah nama kalau sudah lewat 4:45. Masih ada tambah dan hapus.

Jangan potong: perhitungan 50 are, konflik jadwal, bukti 1,5 hektar dua hari, dan pembayaran.

---

## 4. Opsional: bukti kode dan test di video

Hanya kalau merekam **layar penuh** dan masih punya waktu. Tambahkan setelah 4:25, lalu ulangi kalimat penutup singkat. Total bisa menjadi 4:55.

1. Alt-Tab ke VS Code. Tunjukkan folder `lib`: models, services, logic, providers, screens, widgets.
2. Buka `lib/logic/biaya.dart`, tunjukkan `hitungBiayaSewa`, `hitungMenitKerja`, `hitungOngkosAngkut`.
3. Buka `lib/logic/jadwal.dart`, tunjukkan `pecahJadwal` dan `cekBentrok`.
4. Buka terminal di terminal VS Code, jalankan:
   ```powershell
   flutter test; flutter analyze
   ```
5. Tunjukkan 21 test lulus dan analyze tanpa masalah, lalu kembali ke TaniSewa.

Narasi singkat:
> Aturan bisnis ada di folder logic dan tidak memakai widget. Unit test menguji contoh dari soal: 50 are, 1,5 hektar, jarak 15 kilometer, dan bentrok jadwal. Semua test lulus dan analyzer bersih.

---

## 5. Persiapan tanya jawab di kelas

Kalau dosen bertanya, jawab dengan file ini:

| Pertanyaan | Jawab |
|---|---|
| Aturan bisnis di mana? | `lib/logic/biaya.dart`, `jadwal.dart`, `pembayaran.dart`, `validasi.dart`. Tidak mengimpor Flutter. |
| State management? | Provider, `AppProvider` di `lib/providers/app_provider.dart`, didaftarkan lewat `ChangeNotifierProvider` di `lib/app.dart`. |
| Database? | sqflite, `lib/services/app_database.dart` dan `app_repository.dart`. Di Windows tersimpan di `%APPDATA%\TaniSewa\tanise_wa.db`. |
| fromMap dan toMap? | `lib/models/models.dart`, dipakai semua model. |
| Loading, kosong, error? | `LoadingState`, `EmptyState`, `ErrorState` di `lib/widgets/common.dart`. |
| Kenapa 50 are Rp750.000? | 50 are = 0,5 ha. 0,5 x Rp1.500.000 = Rp750.000. |
| Kenapa 1,5 ha jadi 2 hari? | 1,5 x 8 jam = 12 jam. Maksimal 8 jam per hari, jadi 8 jam + 4 jam. |
| Kenapa 15 km kena ongkos? | Aturan: ongkos Rp200.000 jika jarak lebih dari 10 km. |
| Kenapa tarif pesanan lama tidak berubah? | Pesanan menyimpan `tarifSnapshot`, `jarakKm`, `jenisSnapshot` saat dibuat. |

Latihan perubahan aturan saat itu juga:

1. **Tarif traktor jadi Rp1.600.000 per hektar.**
   - Di aplikasi: Data Alat, Traktor Mini, Ubah tarif.
   - Di test: ubah `test/biaya_test.dart`, 50 are menjadi Rp800.000 dan 1,5 ha menjadi Rp2.400.000. Logika tidak perlu diubah karena `hitungBiayaSewa` menerima parameter `tarif`.
   - Jalankan `flutter test`.

2. **Batas ongkos angkut jadi 12 km.**
   - Ubah default `batasKm` di `hitungOngkosAngkut` pada `lib/logic/biaya.dart` dari 10 menjadi 12.
   - Tambah test: jarak 12 km ongkosnya Rp0, jarak 15 km Rp200.000.
   - Jalankan `flutter test`.

3. **Kapasitas harian jadi 6 jam (360 menit).**
   - Ubah `kapasitasHarianMenit` pada alat di data menjadi 360.
   - Di `test/jadwal_test.dart`, 720 menit menjadi 360 + 360, tetap 2 hari.
   - Jalankan `flutter test`.

---

## 6. Template deskripsi Loom

```text
TaniSewa - Demo UAS Pemrograman Mobile
I Nyoman Gede Darmayasa Tangkas (2401020030)

Fitur: CRUD alat, petani dan lahan, pesanan, jadwal multi-hari, pembayaran, laporan.
Aturan bisnis: tarif traktor Rp1.500.000/ha, 8 jam/ha, maksimal 8 jam/hari,
ongkos angkut Rp200.000 jika jarak lebih dari 10 km.

Repository: <link GitHub>
APK release: <link APK>
```
