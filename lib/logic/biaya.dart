import '../models/models.dart';

int hitungBiayaSewa({
  required int tarif,
  required double luasAre,
  required SatuanAlat satuan,
  int durasiHari = 1,
}) {
  if (satuan == SatuanAlat.perHari) {
    return tarif * durasiHari;
  }
  final hektar = luasAre / 100.0;
  return (tarif * hektar).round();
}

int hitungMenitKerja({
  required double luasAre,
  required double jamPerHektar,
}) {
  if (jamPerHektar <= 0 || luasAre <= 0) return 0;
  return (luasAre / 100.0 * jamPerHektar * 60).ceil();
}

int hitungOngkosAngkut(
  double jarakKm, {
  double batasKm = 10,
  int tarif = 200000,
}) {
  return jarakKm > batasKm ? tarif : 0;
}

int hitungTotalTagihan({
  required int biayaSewa,
  required int ongkosAngkut,
}) {
  return biayaSewa + ongkosAngkut;
}
