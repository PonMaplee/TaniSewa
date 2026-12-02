import 'package:flutter_test/flutter_test.dart';
import 'package:tani_sewa/logic/pembayaran.dart';
import 'package:tani_sewa/models/models.dart';

void main() {
  group('status pembayaran', () {
    test('belum dibayar', () {
      expect(
        statusPembayaran(total: 950000, dibayar: 0),
        StatusPembayaran.belumBayar,
      );
    });

    test('dibayar sebagian menjadi DP', () {
      expect(
        statusPembayaran(total: 950000, dibayar: 500000),
        StatusPembayaran.dp,
      );
    });

    test('dibayar penuh menjadi lunas', () {
      expect(
        statusPembayaran(total: 950000, dibayar: 950000),
        StatusPembayaran.lunas,
      );
    });
  });

  group('validasi pembayaran', () {
    test('pembayaran melebihi sisa ditolak', () {
      expect(
        validasiJumlahPembayaran(
          total: 950000,
          sudahDibayar: 500000,
          jumlah: 600000,
        ),
        isFalse,
      );
    });

    test('pembayaran sesuai sisa diterima', () {
      expect(
        validasiJumlahPembayaran(
          total: 950000,
          sudahDibayar: 500000,
          jumlah: 450000,
        ),
        isTrue,
      );
    });
  });
}
