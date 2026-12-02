import 'package:flutter/foundation.dart';

import '../logic/biaya.dart';
import '../logic/jadwal.dart';
import '../logic/pembayaran.dart';
import '../models/models.dart';
import '../services/app_repository.dart';

class AppProvider extends ChangeNotifier {
  AppProvider({AppRepository? repository})
      : _repository = repository ?? AppRepository();

  final AppRepository _repository;

  List<Alat> alat = [];
  List<Petani> petani = [];
  List<Pesanan> pesanan = [];
  List<Pembayaran> pembayaran = [];
  List<Jadwal> jadwal = [];
  final Map<int, List<Lahan>> _lahanByPetani = {};

  bool loading = true;
  String? error;

  Future<void> loadAll() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      alat = await _repository.getAlat();
      petani = await _repository.getPetani();
      pesanan = await _repository.getPesanan();
      pembayaran = await _repository.getAllPembayaran();
      jadwal = await _repository.getAllJadwal();
      _lahanByPetani.clear();
      for (final item in petani) {
        if (item.id != null) {
          _lahanByPetani[item.id!] =
              await _repository.getLahanByPetani(item.id!);
        }
      }
      error = null;
    } catch (exception) {
      error = 'Gagal memuat data: $exception';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<Lahan> lahanUntuk(int petaniId) => _lahanByPetani[petaniId] ?? [];

  Petani? petaniById(int? id) {
    if (id == null) return null;
    for (final item in petani) {
      if (item.id == id) return item;
    }
    return null;
  }

  Lahan? lahanById(int? id) {
    if (id == null) return null;
    for (final list in _lahanByPetani.values) {
      for (final item in list) {
        if (item.id == id) return item;
      }
    }
    return null;
  }

  Alat? alatById(int? id) {
    if (id == null) return null;
    for (final item in alat) {
      if (item.id == id) return item;
    }
    return null;
  }

  Pesanan? pesananById(int? id) {
    if (id == null) return null;
    for (final item in pesanan) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<Jadwal> jadwalUntukPesanan(int pesananId) =>
      jadwal.where((item) => item.pesananId == pesananId).toList();

  List<Jadwal> jadwalTanggal(DateTime tanggal) {
    final target = DateTime(tanggal.year, tanggal.month, tanggal.day);
    return jadwal.where((item) {
      final itemDate =
          DateTime(item.tanggal.year, item.tanggal.month, item.tanggal.day);
      return itemDate == target;
    }).toList();
  }

  int menitTerpakai(int alatId, DateTime tanggal) {
    return jadwalTanggal(tanggal)
        .where((item) => item.alatId == alatId)
        .fold(0, (total, item) => total + item.menitTerpakai);
  }

  int dibayarUntuk(int pesananId) {
    return pembayaran
        .where((item) => item.pesananId == pesananId)
        .fold(0, (total, item) => total + item.jumlah);
  }

  StatusPembayaran statusUntuk(Pesanan pesanan) {
    return statusPembayaran(
      total: pesanan.total,
      dibayar: dibayarUntuk(pesanan.id ?? 0),
    );
  }

  int get pesananHariIni {
    final ids = jadwalTanggal(DateTime.now())
        .map((item) => item.pesananId)
        .toSet();
    return ids.where((id) {
      final item = pesananById(id);
      return item != null && item.status == StatusPesanan.dijadwalkan;
    }).length;
  }

  int get alatTersedia =>
      alat.where((item) => item.status == StatusAlat.tersedia).length;

  int get pendapatanBulanIni {
    final now = DateTime.now();
    return pembayaran
        .where((item) =>
            item.tanggal.year == now.year && item.tanggal.month == now.month)
        .fold(0, (total, item) => total + item.jumlah);
  }

  int get piutang {
    return pesanan
        .where((item) => item.status != StatusPesanan.batal)
        .fold(0, (total, item) => total + item.total - dibayarUntuk(item.id ?? 0));
  }

  Future<String?> simpanAlat(Alat item) async {
    try {
      if (item.id == null) {
        await _repository.insertAlat(item);
      } else {
        await _repository.updateAlat(item);
      }
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menyimpan alat: $exception';
    }
  }

  Future<String?> hapusAlat(int id) async {
    try {
      final aktif = await _repository.countPesananAktifByAlat(id);
      if (aktif > 0) {
        return 'Alat sudah dipakai pesanan. Ubah status menjadi nonaktif.';
      }
      await _repository.deleteAlat(id);
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menghapus alat: $exception';
    }
  }

  Future<String?> simpanPetani(Petani item) async {
    try {
      if (item.id == null) {
        await _repository.insertPetani(item);
      } else {
        await _repository.updatePetani(item);
      }
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menyimpan petani: $exception';
    }
  }

  Future<String?> hapusPetani(int id) async {
    try {
      final aktif = await _repository.countPesananAktifByPetani(id);
      if (aktif > 0) {
        return 'Petani sudah punya riwayat pesanan.';
      }
      await _repository.deletePetani(id);
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menghapus petani: $exception';
    }
  }

  Future<String?> simpanLahan(Lahan item) async {
    try {
      if (item.id == null) {
        await _repository.insertLahan(item);
      } else {
        await _repository.updateLahan(item);
      }
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menyimpan lahan: $exception';
    }
  }

  Future<String?> hapusLahan(int id) async {
    try {
      final aktif = await _repository.countPesananAktifByLahan(id);
      if (aktif > 0) {
        return 'Lahan sudah dipakai pesanan.';
      }
      await _repository.deleteLahan(id);
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menghapus lahan: $exception';
    }
  }

  Future<String?> buatPesanan({
    required Petani petani,
    required Lahan lahan,
    required Alat alat,
    required DateTime tanggalMulai,
    required double luasAre,
    int durasiHari = 1,
    String? catatan,
  }) async {
    if (alat.satuan == SatuanAlat.perHektar && luasAre <= 0) {
      return 'Luas harus lebih dari 0 are.';
    }
    if (alat.satuan == SatuanAlat.perHari && durasiHari < 1) {
      return 'Durasi minimal 1 hari.';
    }
    if (alat.id == null || petani.id == null || lahan.id == null) {
      return 'Data pesanan belum lengkap.';
    }
    final hariIni = DateTime.now();
    final tanggal = DateTime(
      tanggalMulai.year,
      tanggalMulai.month,
      tanggalMulai.day,
    );
    final batas = DateTime(hariIni.year, hariIni.month, hariIni.day);
    if (tanggal.isBefore(batas)) {
      return 'Tanggal tidak boleh di masa lalu.';
    }

    final biayaSewa = hitungBiayaSewa(
      tarif: alat.tarif,
      luasAre: luasAre,
      satuan: alat.satuan,
      durasiHari: durasiHari,
    );
    final ongkosAngkut = hitungOngkosAngkut(lahan.jarakKm);
    final total = hitungTotalTagihan(
      biayaSewa: biayaSewa,
      ongkosAngkut: ongkosAngkut,
    );
    final menitKerja = alat.satuan == SatuanAlat.perHari
        ? durasiHari * alat.kapasitasHarianMenit
        : hitungMenitKerja(
            luasAre: luasAre,
            jamPerHektar: alat.jamPerHektar,
          );
    if (menitKerja <= 0) {
      return 'Jam kerja tidak valid. Periksa tarif dan kapasitas alat.';
    }

    final slots = pecahJadwal(
      tanggalMulai: tanggal,
      menitKerja: menitKerja,
      kapasitasHarianMenit: alat.kapasitasHarianMenit,
    );
    final existing = <SlotJadwal>[];
    for (final slot in slots) {
      final rows = await _repository.getJadwalByAlatTanggal(
        alat.id!,
        slot.tanggal,
      );
      existing.addAll(
        rows.map((item) => SlotJadwal(item.tanggal, item.menitTerpakai)),
      );
    }
    if (cekBentrok(
      jadwalBaru: slots,
      jadwalAda: existing,
      kapasitasHarianMenit: alat.kapasitasHarianMenit,
    )) {
      return 'Jadwal alat penuh pada salah satu tanggal. Pilih tanggal lain.';
    }

    try {
      await _repository.insertPesanan(
        Pesanan(
          petaniId: petani.id!,
          lahanId: lahan.id!,
          alatId: alat.id!,
          tanggalMulai: tanggal,
          luasAre: luasAre,
          jarakKm: lahan.jarakKm,
          tarifSnapshot: alat.tarif,
          jenisSnapshot: alat.jenis,
          durasiHari: durasiHari,
          biayaSewa: biayaSewa,
          ongkosAngkut: ongkosAngkut,
          total: total,
          catatan: catatan,
          createdAt: DateTime.now(),
        ),
        alat.id!,
        slots,
      );
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menyimpan pesanan: $exception';
    }
  }

  Future<String?> tambahPembayaran({
    required Pesanan pesanan,
    required int jumlah,
    required MetodePembayaran metode,
    String? catatan,
  }) async {
    final sudah = dibayarUntuk(pesanan.id ?? 0);
    if (!validasiJumlahPembayaran(
      total: pesanan.total,
      sudahDibayar: sudah,
      jumlah: jumlah,
    )) {
      return 'Jumlah pembayaran tidak valid atau melebihi sisa tagihan.';
    }
    try {
      await _repository.insertPembayaran(
        Pembayaran(
          pesananId: pesanan.id!,
          tanggal: DateTime.now(),
          jumlah: jumlah,
          metode: metode,
          catatan: catatan,
          createdAt: DateTime.now(),
        ),
      );
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menyimpan pembayaran: $exception';
    }
  }

  Future<String?> hapusPembayaran(int id) async {
    try {
      await _repository.deletePembayaran(id);
      await loadAll();
      return null;
    } catch (exception) {
      return 'Gagal menghapus pembayaran: $exception';
    }
  }

  Future<void> batalkanPesanan(int id) async {
    await _repository.cancelPesanan(id);
    await loadAll();
  }

  Future<void> selesaikanPesanan(int id) async {
    await _repository.updateStatusPesanan(id, StatusPesanan.selesai);
    await loadAll();
  }
}
