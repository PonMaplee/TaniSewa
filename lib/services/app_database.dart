import 'dart:io';

import 'package:path/path.dart' as p;
// ignore: unnecessary_import
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  Database? _database;

  static void initDesktop() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  Future<Database> get database async {
    return _database ??= await _open();
  }

  Future<Database> _open() async {
    final path = await _databasePath();
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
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
          )
        ''');
        await db.execute('''
          CREATE TABLE petani (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            no_hp TEXT NOT NULL,
            alamat TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE lahan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            petani_id INTEGER NOT NULL REFERENCES petani(id),
            nama TEXT NOT NULL,
            luas_are REAL NOT NULL,
            lokasi TEXT,
            jarak_km REAL NOT NULL DEFAULT 0,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute('''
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
          )
        ''');
        await db.execute('''
          CREATE TABLE jadwal (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            pesanan_id INTEGER NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
            alat_id INTEGER NOT NULL REFERENCES alat(id),
            tanggal TEXT NOT NULL,
            menit_terpakai INTEGER NOT NULL,
            urutan INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE pembayaran (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            pesanan_id INTEGER NOT NULL REFERENCES pesanan(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            jumlah INTEGER NOT NULL,
            metode TEXT NOT NULL,
            catatan TEXT,
            created_at TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_jadwal_alat_tanggal ON jadwal(alat_id, tanggal)',
        );
        await db.execute('CREATE INDEX idx_pesanan_status ON pesanan(status)');
        await db.execute(
          'CREATE INDEX idx_pembayaran_pesanan ON pembayaran(pesanan_id)',
        );
      },
    );
  }

  Future<String> _databasePath() async {
    if (Platform.isWindows) {
      final base = Platform.environment['APPDATA'] ?? Directory.current.path;
      final folder = Directory(p.join(base, 'TaniSewa'));
      await folder.create(recursive: true);
      return p.join(folder.path, 'tanise_wa.db');
    }
    if (Platform.isMacOS) {
      final home = Platform.environment['HOME'] ?? Directory.current.path;
      final folder = Directory(
        p.join(home, 'Library', 'Application Support', 'TaniSewa'),
      );
      await folder.create(recursive: true);
      return p.join(folder.path, 'tanise_wa.db');
    }
    if (Platform.isLinux) {
      final base = Platform.environment['XDG_DATA_HOME'] ??
          p.join(
            Platform.environment['HOME'] ?? Directory.current.path,
            '.local',
            'share',
          );
      final folder = Directory(p.join(base, 'TaniSewa'));
      await folder.create(recursive: true);
      return p.join(folder.path, 'tanise_wa.db');
    }
    return p.join(await getDatabasesPath(), 'tanise_wa.db');
  }
}
