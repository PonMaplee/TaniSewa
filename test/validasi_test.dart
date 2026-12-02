import 'package:flutter_test/flutter_test.dart';
import 'package:tani_sewa/logic/validasi.dart';

void main() {
  group('validasi input', () {
    test('luas harus lebih dari nol', () {
      expect(validasiLuas(0), isNotNull);
      expect(validasiLuas(-1), isNotNull);
      expect(validasiLuas(50), isNull);
    });

    test('jarak tidak boleh negatif', () {
      expect(validasiJarak(-1), isNotNull);
      expect(validasiJarak(0), isNull);
      expect(validasiJarak(15), isNull);
    });

    test('nama wajib diisi', () {
      expect(validasiNama(''), isNotNull);
      expect(validasiNama('   '), isNotNull);
      expect(validasiNama('Traktor'), isNull);
    });

    test('durasi hari minimal satu', () {
      expect(validasiDurasiHari(0), isNotNull);
      expect(validasiDurasiHari(1), isNull);
    });

    test('tarif harus lebih dari nol', () {
      expect(validasiTarif(0), isNotNull);
      expect(validasiTarif(1500000), isNull);
    });
  });
}
