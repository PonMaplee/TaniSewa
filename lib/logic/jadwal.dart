class SlotJadwal {
  final DateTime tanggal;
  final int menit;

  const SlotJadwal(this.tanggal, this.menit);
}

DateTime _tanggalSaja(DateTime value) =>
    DateTime(value.year, value.month, value.day);

List<SlotJadwal> pecahJadwal({
  required DateTime tanggalMulai,
  required int menitKerja,
  int kapasitasHarianMenit = 480,
}) {
  final slots = <SlotJadwal>[];
  if (menitKerja <= 0 || kapasitasHarianMenit <= 0) return slots;

  var sisa = menitKerja;
  var tanggal = _tanggalSaja(tanggalMulai);
  while (sisa > 0) {
    final pakai = sisa >= kapasitasHarianMenit ? kapasitasHarianMenit : sisa;
    slots.add(SlotJadwal(tanggal, pakai));
    sisa -= pakai;
    tanggal = tanggal.add(const Duration(days: 1));
  }
  return slots;
}

bool cekBentrok({
  required List<SlotJadwal> jadwalBaru,
  required List<SlotJadwal> jadwalAda,
  int kapasitasHarianMenit = 480,
}) {
  final terpakai = <DateTime, int>{};
  for (final slot in [...jadwalAda, ...jadwalBaru]) {
    final tanggal = _tanggalSaja(slot.tanggal);
    terpakai[tanggal] = (terpakai[tanggal] ?? 0) + slot.menit;
  }
  return terpakai.values.any((menit) => menit > kapasitasHarianMenit);
}
