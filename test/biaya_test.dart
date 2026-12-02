import 'package:flutter_test/flutter_test.dart';
import 'package:tani_sewa/logic/biaya.dart';
import 'package:tani_sewa/models/models.dart';

void main() {
  group('biaya sewa', () {
    test('traktor 50 are menghasilkan Rp 750.000 dan 240 menit', () {
      expect(
        hitungBiayaSewa(
          tarif: 1500000,
          luasAre: 50,
          satuan: SatuanAlat.perHektar,
        ),
        750000,
      );
      expect(hitungMenitKerja(luasAre: 50, jamPerHektar: 8), 240);
    });

    test('traktor 1,5 hektar menghasilkan Rp 2.250.000 dan 720 menit', () {
      expect(
        hitungBiayaSewa(
          tarif: 1500000,
          luasAre: 150,
          satuan: SatuanAlat.perHektar,
        ),
        2250000,
      );
      expect(hitungMenitKerja(luasAre: 150, jamPerHektar: 8), 720);
    });

    test('pompa air dua hari menghasilkan Rp 200.000', () {
      expect(
        hitungBiayaSewa(
          tarif: 100000,
          luasAre: 0,
          satuan: SatuanAlat.perHari,
          durasiHari: 2,
        ),
        200000,
      );
    });

    test('ongkos angkut 15 km adalah Rp 200.000', () {
      expect(hitungOngkosAngkut(15), 200000);
    });

    test('ongkos angkut 10 km adalah Rp 0', () {
      expect(hitungOngkosAngkut(10), 0);
    });
  });
}
