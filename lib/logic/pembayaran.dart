import '../models/models.dart';

StatusPembayaran statusPembayaran({
  required int total,
  required int dibayar,
}) {
  if (dibayar <= 0) return StatusPembayaran.belumBayar;
  if (dibayar >= total) return StatusPembayaran.lunas;
  return StatusPembayaran.dp;
}

int sisaTagihan({
  required int total,
  required int sudahDibayar,
}) {
  return total - sudahDibayar;
}

bool validasiJumlahPembayaran({
  required int total,
  required int sudahDibayar,
  required int jumlah,
}) {
  if (jumlah <= 0) return false;
  return sudahDibayar + jumlah <= total;
}
