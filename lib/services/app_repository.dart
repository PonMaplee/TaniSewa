import 'package:sqflite/sqflite.dart';

import '../logic/jadwal.dart';
import '../models/models.dart';
import 'app_database.dart';

class AppRepository {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<List<Alat>> getAlat() async {
    final db = await _db;
    final rows = await db.query('alat', orderBy: 'nama ASC');
    return rows.map(Alat.fromMap).toList();
  }

  Future<int> insertAlat(Alat alat) async {
    final db = await _db;
    return db.insert('alat', alat.toMap());
  }

  Future<void> updateAlat(Alat alat) async {
    final db = await _db;
    await db.update(
      'alat',
      alat.toMap(),
      where: 'id = ?',
      whereArgs: [alat.id],
    );
  }

  Future<void> deleteAlat(int id) async {
    final db = await _db;
    await db.delete('alat', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countPesananAktifByAlat(int alatId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM pesanan WHERE alat_id = ?',
      [alatId],
    );
    return (rows.first['jumlah'] as num).toInt();
  }

  Future<List<Petani>> getPetani() async {
    final db = await _db;
    final rows = await db.query('petani', orderBy: 'nama ASC');
    return rows.map(Petani.fromMap).toList();
  }

  Future<int> insertPetani(Petani petani) async {
    final db = await _db;
    return db.insert('petani', petani.toMap());
  }

  Future<void> updatePetani(Petani petani) async {
    final db = await _db;
    await db.update(
      'petani',
      petani.toMap(),
      where: 'id = ?',
      whereArgs: [petani.id],
    );
  }

  Future<void> deletePetani(int id) async {
    final db = await _db;
    await db.delete('petani', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countPesananAktifByPetani(int petaniId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM pesanan WHERE petani_id = ?',
      [petaniId],
    );
    return (rows.first['jumlah'] as num).toInt();
  }

  Future<List<Lahan>> getLahanByPetani(int petaniId) async {
    final db = await _db;
    final rows = await db.query(
      'lahan',
      where: 'petani_id = ?',
      whereArgs: [petaniId],
      orderBy: 'nama ASC',
    );
    return rows.map(Lahan.fromMap).toList();
  }

  Future<int> insertLahan(Lahan lahan) async {
    final db = await _db;
    return db.insert('lahan', lahan.toMap());
  }

  Future<void> updateLahan(Lahan lahan) async {
    final db = await _db;
    await db.update(
      'lahan',
      lahan.toMap(),
      where: 'id = ?',
      whereArgs: [lahan.id],
    );
  }

  Future<void> deleteLahan(int id) async {
    final db = await _db;
    await db.delete('lahan', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countPesananAktifByLahan(int lahanId) async {
    final db = await _db;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS jumlah FROM pesanan WHERE lahan_id = ?',
      [lahanId],
    );
    return (rows.first['jumlah'] as num).toInt();
  }

  Future<List<Pesanan>> getPesanan({StatusPesanan? status}) async {
    final db = await _db;
    final rows = await db.query(
      'pesanan',
      where: status == null ? null : 'status = ?',
      whereArgs: status == null ? null : [status.name],
      orderBy: 'tanggal_mulai DESC, id DESC',
    );
    return rows.map(Pesanan.fromMap).toList();
  }

  Future<int> insertPesanan(
    Pesanan pesanan,
    int alatId,
    List<SlotJadwal> slots,
  ) async {
    final db = await _db;
    return db.transaction((txn) async {
      final id = await txn.insert('pesanan', pesanan.toMap());
      for (var i = 0; i < slots.length; i++) {
        await txn.insert(
          'jadwal',
          Jadwal(
            pesananId: id,
            alatId: alatId,
            tanggal: slots[i].tanggal,
            menitTerpakai: slots[i].menit,
            urutan: i,
          ).toMap(),
        );
      }
      return id;
    });
  }

  Future<void> updateStatusPesanan(int id, StatusPesanan status) async {
    final db = await _db;
    await db.update(
      'pesanan',
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> cancelPesanan(int id) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('jadwal', where: 'pesanan_id = ?', whereArgs: [id]);
      await txn.update(
        'pesanan',
        {'status': StatusPesanan.batal.name},
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<Jadwal>> getJadwalByAlatTanggal(
    int alatId,
    DateTime tanggal,
  ) async {
    final db = await _db;
    final rows = await db.query(
      'jadwal',
      where: 'alat_id = ? AND tanggal = ?',
      whereArgs: [alatId, tanggal.toIso8601String()],
      orderBy: 'urutan ASC',
    );
    return rows.map(Jadwal.fromMap).toList();
  }

  Future<List<Jadwal>> getAllJadwal() async {
    final db = await _db;
    final rows = await db.query('jadwal', orderBy: 'tanggal ASC, urutan ASC');
    return rows.map(Jadwal.fromMap).toList();
  }

  Future<List<Jadwal>> getJadwalByPesanan(int pesananId) async {
    final db = await _db;
    final rows = await db.query(
      'jadwal',
      where: 'pesanan_id = ?',
      whereArgs: [pesananId],
      orderBy: 'urutan ASC',
    );
    return rows.map(Jadwal.fromMap).toList();
  }

  Future<List<Pembayaran>> getPembayaranByPesanan(int pesananId) async {
    final db = await _db;
    final rows = await db.query(
      'pembayaran',
      where: 'pesanan_id = ?',
      whereArgs: [pesananId],
      orderBy: 'tanggal ASC, id ASC',
    );
    return rows.map(Pembayaran.fromMap).toList();
  }

  Future<List<Pembayaran>> getAllPembayaran() async {
    final db = await _db;
    final rows = await db.query(
      'pembayaran',
      orderBy: 'tanggal DESC, id DESC',
    );
    return rows.map(Pembayaran.fromMap).toList();
  }

  Future<int> insertPembayaran(Pembayaran pembayaran) async {
    final db = await _db;
    return db.insert('pembayaran', pembayaran.toMap());
  }

  Future<void> deletePembayaran(int id) async {
    final db = await _db;
    await db.delete('pembayaran', where: 'id = ?', whereArgs: [id]);
  }
}
