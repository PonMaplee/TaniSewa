import 'package:flutter_test/flutter_test.dart';
import 'package:tani_sewa/logic/jadwal.dart';

void main() {
  group('pemecahan jadwal', () {
    test('720 menit dipecah menjadi 480 dan 240', () {
      final slots = pecahJadwal(
        tanggalMulai: DateTime(2026, 12, 5),
        menitKerja: 720,
      );

      expect(slots.length, 2);
      expect(slots[0].tanggal, DateTime(2026, 12, 5));
      expect(slots[0].menit, 480);
      expect(slots[1].tanggal, DateTime(2026, 12, 6));
      expect(slots[1].menit, 240);
    });

    test('pompa air 2 hari menempati dua slot penuh', () {
      final slots = pecahJadwal(
        tanggalMulai: DateTime(2026, 12, 5),
        menitKerja: 960,
      );

      expect(slots.length, 2);
      expect(slots.every((slot) => slot.menit == 480), isTrue);
      expect(slots[1].tanggal, DateTime(2026, 12, 6));
    });
  });

  group('bentrok jadwal', () {
    test('240 menit baru ditolak jika hari itu sudah penuh 480 menit', () {
      final bentrok = cekBentrok(
        jadwalBaru: [SlotJadwal(DateTime(2026, 12, 5), 240)],
        jadwalAda: [SlotJadwal(DateTime(2026, 12, 5), 480)],
      );

      expect(bentrok, isTrue);
    });

    test('240 menit baru diterima jika hari itu baru terpakai 240 menit', () {
      final bentrok = cekBentrok(
        jadwalBaru: [SlotJadwal(DateTime(2026, 12, 5), 240)],
        jadwalAda: [SlotJadwal(DateTime(2026, 12, 5), 240)],
      );

      expect(bentrok, isFalse);
    });
  });
}
