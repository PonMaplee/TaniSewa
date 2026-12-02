enum JenisAlat { traktor, mesinPanen, pompaAir }

enum SatuanAlat { perHektar, perHari }

enum StatusAlat { tersedia, perawatan, nonaktif }

enum StatusPesanan { dijadwalkan, selesai, batal }

enum StatusPembayaran { belumBayar, dp, lunas }

enum MetodePembayaran { tunai, transfer }

T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

extension JenisAlatLabel on JenisAlat {
  String get label => switch (this) {
        JenisAlat.traktor => 'Traktor',
        JenisAlat.mesinPanen => 'Mesin panen',
        JenisAlat.pompaAir => 'Pompa air',
      };
}

extension SatuanAlatLabel on SatuanAlat {
  String get label => switch (this) {
        SatuanAlat.perHektar => 'per hektar',
        SatuanAlat.perHari => 'per hari',
      };

  String get satuan => switch (this) {
        SatuanAlat.perHektar => 'ha',
        SatuanAlat.perHari => 'hari',
      };
}

extension StatusAlatLabel on StatusAlat {
  String get label => switch (this) {
        StatusAlat.tersedia => 'Tersedia',
        StatusAlat.perawatan => 'Perawatan',
        StatusAlat.nonaktif => 'Nonaktif',
      };
}

extension StatusPesananLabel on StatusPesanan {
  String get label => switch (this) {
        StatusPesanan.dijadwalkan => 'Dijadwalkan',
        StatusPesanan.selesai => 'Selesai',
        StatusPesanan.batal => 'Batal',
      };
}

extension StatusPembayaranLabel on StatusPembayaran {
  String get label => switch (this) {
        StatusPembayaran.belumBayar => 'Belum bayar',
        StatusPembayaran.dp => 'DP',
        StatusPembayaran.lunas => 'Lunas',
      };
}

extension MetodePembayaranLabel on MetodePembayaran {
  String get label => switch (this) {
        MetodePembayaran.tunai => 'Tunai',
        MetodePembayaran.transfer => 'Transfer',
      };
}

int _asInt(dynamic value) => (value as num).toInt();
double _asDouble(dynamic value) => (value as num).toDouble();
DateTime _asDate(dynamic value) => DateTime.parse(value as String);

class Alat {
  final int? id;
  final String kode;
  final String nama;
  final JenisAlat jenis;
  final SatuanAlat satuan;
  final int tarif;
  final double jamPerHektar;
  final int kapasitasHarianMenit;
  final StatusAlat status;
  final DateTime createdAt;

  const Alat({
    this.id,
    required this.kode,
    required this.nama,
    required this.jenis,
    required this.satuan,
    required this.tarif,
    this.jamPerHektar = 0,
    this.kapasitasHarianMenit = 480,
    this.status = StatusAlat.tersedia,
    required this.createdAt,
  });

  factory Alat.fromMap(Map<String, dynamic> map) => Alat(
        id: map['id'] as int?,
        kode: map['kode'] as String,
        nama: map['nama'] as String,
        jenis: _byName(JenisAlat.values, map['jenis'] as String?, JenisAlat.traktor),
        satuan: _byName(SatuanAlat.values, map['satuan'] as String?, SatuanAlat.perHektar),
        tarif: _asInt(map['tarif']),
        jamPerHektar: _asDouble(map['jam_per_hektar'] ?? 0),
        kapasitasHarianMenit: _asInt(map['kapasitas_harian_menit'] ?? 480),
        status: _byName(StatusAlat.values, map['status'] as String?, StatusAlat.tersedia),
        createdAt: _asDate(map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'kode': kode,
        'nama': nama,
        'jenis': jenis.name,
        'satuan': satuan.name,
        'tarif': tarif,
        'jam_per_hektar': jamPerHektar,
        'kapasitas_harian_menit': kapasitasHarianMenit,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
      };

  Alat copyWith({
    int? id,
    String? kode,
    String? nama,
    JenisAlat? jenis,
    SatuanAlat? satuan,
    int? tarif,
    double? jamPerHektar,
    int? kapasitasHarianMenit,
    StatusAlat? status,
    DateTime? createdAt,
  }) =>
      Alat(
        id: id ?? this.id,
        kode: kode ?? this.kode,
        nama: nama ?? this.nama,
        jenis: jenis ?? this.jenis,
        satuan: satuan ?? this.satuan,
        tarif: tarif ?? this.tarif,
        jamPerHektar: jamPerHektar ?? this.jamPerHektar,
        kapasitasHarianMenit: kapasitasHarianMenit ?? this.kapasitasHarianMenit,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
      );
}

class Petani {
  final int? id;
  final String nama;
  final String noHp;
  final String? alamat;
  final DateTime createdAt;

  const Petani({
    this.id,
    required this.nama,
    required this.noHp,
    this.alamat,
    required this.createdAt,
  });

  factory Petani.fromMap(Map<String, dynamic> map) => Petani(
        id: map['id'] as int?,
        nama: map['nama'] as String,
        noHp: map['no_hp'] as String,
        alamat: map['alamat'] as String?,
        createdAt: _asDate(map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'nama': nama,
        'no_hp': noHp,
        'alamat': alamat,
        'created_at': createdAt.toIso8601String(),
      };

  Petani copyWith({
    int? id,
    String? nama,
    String? noHp,
    String? alamat,
    DateTime? createdAt,
  }) =>
      Petani(
        id: id ?? this.id,
        nama: nama ?? this.nama,
        noHp: noHp ?? this.noHp,
        alamat: alamat ?? this.alamat,
        createdAt: createdAt ?? this.createdAt,
      );
}

class Lahan {
  final int? id;
  final int petaniId;
  final String nama;
  final double luasAre;
  final String? lokasi;
  final double jarakKm;
  final DateTime createdAt;

  const Lahan({
    this.id,
    required this.petaniId,
    required this.nama,
    required this.luasAre,
    this.lokasi,
    this.jarakKm = 0,
    required this.createdAt,
  });

  factory Lahan.fromMap(Map<String, dynamic> map) => Lahan(
        id: map['id'] as int?,
        petaniId: _asInt(map['petani_id']),
        nama: map['nama'] as String,
        luasAre: _asDouble(map['luas_are']),
        lokasi: map['lokasi'] as String?,
        jarakKm: _asDouble(map['jarak_km'] ?? 0),
        createdAt: _asDate(map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'petani_id': petaniId,
        'nama': nama,
        'luas_are': luasAre,
        'lokasi': lokasi,
        'jarak_km': jarakKm,
        'created_at': createdAt.toIso8601String(),
      };

  Lahan copyWith({
    int? id,
    int? petaniId,
    String? nama,
    double? luasAre,
    String? lokasi,
    double? jarakKm,
    DateTime? createdAt,
  }) =>
      Lahan(
        id: id ?? this.id,
        petaniId: petaniId ?? this.petaniId,
        nama: nama ?? this.nama,
        luasAre: luasAre ?? this.luasAre,
        lokasi: lokasi ?? this.lokasi,
        jarakKm: jarakKm ?? this.jarakKm,
        createdAt: createdAt ?? this.createdAt,
      );
}

class Pesanan {
  final int? id;
  final int petaniId;
  final int lahanId;
  final int alatId;
  final DateTime tanggalMulai;
  final double luasAre;
  final double jarakKm;
  final int tarifSnapshot;
  final JenisAlat jenisSnapshot;
  final int durasiHari;
  final int biayaSewa;
  final int ongkosAngkut;
  final int total;
  final StatusPesanan status;
  final String? catatan;
  final DateTime createdAt;

  const Pesanan({
    this.id,
    required this.petaniId,
    required this.lahanId,
    required this.alatId,
    required this.tanggalMulai,
    required this.luasAre,
    required this.jarakKm,
    required this.tarifSnapshot,
    required this.jenisSnapshot,
    this.durasiHari = 1,
    required this.biayaSewa,
    required this.ongkosAngkut,
    required this.total,
    this.status = StatusPesanan.dijadwalkan,
    this.catatan,
    required this.createdAt,
  });

  factory Pesanan.fromMap(Map<String, dynamic> map) => Pesanan(
        id: map['id'] as int?,
        petaniId: _asInt(map['petani_id']),
        lahanId: _asInt(map['lahan_id']),
        alatId: _asInt(map['alat_id']),
        tanggalMulai: _asDate(map['tanggal_mulai']),
        luasAre: _asDouble(map['luas_are']),
        jarakKm: _asDouble(map['jarak_km']),
        tarifSnapshot: _asInt(map['tarif_snapshot']),
        jenisSnapshot: _byName(JenisAlat.values, map['jenis_snapshot'] as String?, JenisAlat.traktor),
        durasiHari: _asInt(map['durasi_hari'] ?? 1),
        biayaSewa: _asInt(map['biaya_sewa']),
        ongkosAngkut: _asInt(map['ongkos_angkut']),
        total: _asInt(map['total']),
        status: _byName(StatusPesanan.values, map['status'] as String?, StatusPesanan.dijadwalkan),
        catatan: map['catatan'] as String?,
        createdAt: _asDate(map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'petani_id': petaniId,
        'lahan_id': lahanId,
        'alat_id': alatId,
        'tanggal_mulai': tanggalMulai.toIso8601String(),
        'luas_are': luasAre,
        'jarak_km': jarakKm,
        'tarif_snapshot': tarifSnapshot,
        'jenis_snapshot': jenisSnapshot.name,
        'durasi_hari': durasiHari,
        'biaya_sewa': biayaSewa,
        'ongkos_angkut': ongkosAngkut,
        'total': total,
        'status': status.name,
        'catatan': catatan,
        'created_at': createdAt.toIso8601String(),
      };

  Pesanan copyWith({
    int? id,
    int? petaniId,
    int? lahanId,
    int? alatId,
    DateTime? tanggalMulai,
    double? luasAre,
    double? jarakKm,
    int? tarifSnapshot,
    JenisAlat? jenisSnapshot,
    int? durasiHari,
    int? biayaSewa,
    int? ongkosAngkut,
    int? total,
    StatusPesanan? status,
    String? catatan,
    DateTime? createdAt,
  }) =>
      Pesanan(
        id: id ?? this.id,
        petaniId: petaniId ?? this.petaniId,
        lahanId: lahanId ?? this.lahanId,
        alatId: alatId ?? this.alatId,
        tanggalMulai: tanggalMulai ?? this.tanggalMulai,
        luasAre: luasAre ?? this.luasAre,
        jarakKm: jarakKm ?? this.jarakKm,
        tarifSnapshot: tarifSnapshot ?? this.tarifSnapshot,
        jenisSnapshot: jenisSnapshot ?? this.jenisSnapshot,
        durasiHari: durasiHari ?? this.durasiHari,
        biayaSewa: biayaSewa ?? this.biayaSewa,
        ongkosAngkut: ongkosAngkut ?? this.ongkosAngkut,
        total: total ?? this.total,
        status: status ?? this.status,
        catatan: catatan ?? this.catatan,
        createdAt: createdAt ?? this.createdAt,
      );
}

class Jadwal {
  final int? id;
  final int pesananId;
  final int alatId;
  final DateTime tanggal;
  final int menitTerpakai;
  final int urutan;

  const Jadwal({
    this.id,
    required this.pesananId,
    required this.alatId,
    required this.tanggal,
    required this.menitTerpakai,
    required this.urutan,
  });

  factory Jadwal.fromMap(Map<String, dynamic> map) => Jadwal(
        id: map['id'] as int?,
        pesananId: _asInt(map['pesanan_id']),
        alatId: _asInt(map['alat_id']),
        tanggal: _asDate(map['tanggal']),
        menitTerpakai: _asInt(map['menit_terpakai']),
        urutan: _asInt(map['urutan']),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'pesanan_id': pesananId,
        'alat_id': alatId,
        'tanggal': tanggal.toIso8601String(),
        'menit_terpakai': menitTerpakai,
        'urutan': urutan,
      };
}

class Pembayaran {
  final int? id;
  final int pesananId;
  final DateTime tanggal;
  final int jumlah;
  final MetodePembayaran metode;
  final String? catatan;
  final DateTime createdAt;

  const Pembayaran({
    this.id,
    required this.pesananId,
    required this.tanggal,
    required this.jumlah,
    required this.metode,
    this.catatan,
    required this.createdAt,
  });

  factory Pembayaran.fromMap(Map<String, dynamic> map) => Pembayaran(
        id: map['id'] as int?,
        pesananId: _asInt(map['pesanan_id']),
        tanggal: _asDate(map['tanggal']),
        jumlah: _asInt(map['jumlah']),
        metode: _byName(MetodePembayaran.values, map['metode'] as String?, MetodePembayaran.tunai),
        catatan: map['catatan'] as String?,
        createdAt: _asDate(map['created_at']),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'pesanan_id': pesananId,
        'tanggal': tanggal.toIso8601String(),
        'jumlah': jumlah,
        'metode': metode.name,
        'catatan': catatan,
        'created_at': createdAt.toIso8601String(),
      };
}
