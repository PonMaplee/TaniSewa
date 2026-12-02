import 'package:flutter_test/flutter_test.dart';
import 'package:tani_sewa/widgets/common.dart';

void main() {
  test('format rupiah memakai pemisah ribuan Indonesia', () {
    expect(formatRupiah(750000).replaceAll(RegExp(r'\s'), ' '), 'Rp 750.000');
  });

  test('format menit menampilkan jam dan sisa menit', () {
    expect(formatMenit(240), '4 jam');
    expect(formatMenit(90), '1 jam 30 menit');
    expect(formatMenit(45), '45 menit');
  });
}
