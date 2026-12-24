# Naskah Loom Ringkas - TaniSewa

Target 3:30 sampai 4:00. Baca dari atas ke bawah. Teks dalam [kurung siku] adalah aksi, jangan dibaca.

## Persiapan 30 detik (di luar rekaman)

1. Tutup TaniSewa.
2. Kalau data demo sudah berubah, jalankan:
   `powershell -ExecutionPolicy Bypass -File D:\project\TaniSewa\docs\demo\reset-demo.ps1`
3. Loom: Window capture ke TaniSewa (atau Screen capture), mic on, kamera off.
4. Mulai rekam di desktop, lalu buka aplikasinya.

## Naskah

[Buka TaniSewa. Tunggu Beranda tampil.]

Halo, saya I Nyoman Gede Darmayasa Tangkas, NIM dua empat nol satu nol dua nol nol tiga nol. Ini TaniSewa, aplikasi Flutter untuk penyewaan traktor dan alat pertanian. Saya buka aplikasinya, dan data dari sesi sebelumnya masih tersimpan.

[Arahkan kursor ke kartu ringkasan dan jadwal hari ini.]

Di Beranda ada ringkasan pesanan hari ini, alat tersedia, pendapatan bulan ini, dan piutang. Ada juga akses cepat ke data alat, petani, dan pesanan. Saya mulai dari Data Alat.

[Klik Data alat. Klik Tambah alat. Langsung klik Simpan tanpa mengisi.]

Data alat berisi traktor, mesin panen, dan pompa air. Saya tambah alat baru. Kalau form langsung disimpan, muncul pesan validasi.

[Isi Kode: TR-02. Nama: Traktor Cadangan. Tarif: 1500000. Klik Simpan.]

Saya isi kode TR nol dua, nama Traktor Cadangan, dan tarif satu juta lima ratus ribu rupiah per hektar. Simpan.

[Klik Traktor Cadangan, ubah nama jadi Traktor Cadangan 2, klik Simpan. Buka menu tiga titik, pilih Hapus, lalu Hapus.]

Saya ubah namanya, lalu hapus. Jadi tambah, lihat, ubah, dan hapus sudah berjalan.

[Klik panah kembali. Klik Data petani. Klik Wayan Sutrisna.]

Data petani menyimpan nama dan nomor HP. Di detailnya ada daftar lahan: luas, lokasi, dan jarak. Contohnya Sawah Wayan, 50 are, jarak 15 kilometer.

[Kembali dua kali ke Beranda. Klik Pesanan baru.]

Sekarang saya buat pesanan.

[Pilih Petani: Ketut Suarta. Lahan: Sawah Ketut. Alat: Traktor Mini. Isi Luas lahan: 50. Biarkan tanggal 24 Des.]

Pilih petani Ketut, lahan Sawah Ketut 50 are, dan Traktor Mini. Tarif traktor satu juta lima ratus ribu rupiah per hektar, jadi 50 are sama dengan tujuh ratus lima puluh ribu rupiah. Jaraknya 8 kilometer, jadi tidak ada ongkos angkut. Totalnya tujuh ratus lima puluh ribu rupiah, jam kerja 4 jam, satu hari.

[Klik tanggal, pilih 25 Des 2026. Klik Simpan pesanan. Tunjukkan dialog penuh, lalu klik Tutup.]

Saya coba tanggal 25 Desember. Traktor sudah penuh 8 jam, jadi sistem menolak dan menampilkan pesan.

[Ubah tanggal ke 24 Des 2026. Klik Simpan pesanan. Tunggu sampai kembali ke Beranda.]

Saya ganti ke tanggal 24. Masih tersisa 4 jam, dan pesanan berhasil disimpan.

[Buka tab Pesanan. Klik kartu Made Wirawan, Lahan Made, Traktor Mini, Rp2.250.000.]

Ini contoh pesanan 1,5 hektar. Biayanya dua juta dua ratus lima puluh ribu rupiah, jam kerja 12 jam, dan dipecah jadi dua hari: 8 jam tanggal 25, lalu 4 jam tanggal 26.

[Klik panah kembali. Buka tab Jadwal. Tunjukkan 24 Des, lalu panah kanan ke 25 Des, lalu ke 26 Des.]

Di Jadwal terlihat kapasitas harian alat. Tanggal 24 penuh 480 menit, tanggal 25 penuh 8 jam, dan tanggal 26 baru terpakai 240 menit, sisa 4 jam. Kalau kapasitas penuh, pesanan baru akan ditolak.

[Buka tab Pesanan. Klik kartu Wayan Sutrisna, Sawah Wayan, Traktor Mini, Rp950.000. Klik Tambah di bagian Pembayaran.]

Pesanan Wayan totalnya sembilan ratus lima puluh ribu rupiah dan sudah bayar DP lima ratus ribu. Sisanya empat ratus lima puluh ribu.

[Isi Jumlah: 450000. Klik Simpan.]

Saya masukkan empat ratus lima puluh ribu, simpan, dan statusnya berubah menjadi Lunas. Kalau jumlahnya melebihi sisa tagihan, sistem akan menolak.

[Kembali ke daftar pesanan. Buka tab Laporan.]

Di Laporan terlihat total tagihan, uang diterima, piutang, pendapatan per alat, dan daftar pesanan yang belum lunas. Semua dihitung otomatis.

[Kembali ke tab Beranda.]

Semua fitur berjalan: data alat, petani dan lahan, pesanan, jadwal, pembayaran, dan laporan. Aplikasi memakai Provider, sqflite, aturan bisnis di folder logic, dan 21 unit test. Kode ada di GitHub, APK ada di halaman Releases. Terima kasih.

[Stop rekaman.]
