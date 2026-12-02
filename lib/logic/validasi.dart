String? validasiNama(String? value) {
  if (value == null || value.trim().isEmpty) return 'Nama wajib diisi.';
  return null;
}

String? validasiLuas(double? value) {
  if (value == null || value <= 0) return 'Luas harus lebih dari 0 are.';
  return null;
}

String? validasiJarak(double? value) {
  if (value == null || value < 0) return 'Jarak tidak boleh negatif.';
  return null;
}

String? validasiDurasiHari(int? value) {
  if (value == null || value < 1) return 'Durasi minimal 1 hari.';
  return null;
}

String? validasiTarif(int? value) {
  if (value == null || value <= 0) return 'Tarif harus lebih dari 0.';
  return null;
}

String? validasiNomorHp(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Nomor HP wajib diisi.';
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length < 10) return 'Nomor HP minimal 10 digit.';
  return null;
}
