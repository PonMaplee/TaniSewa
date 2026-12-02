// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../logic/biaya.dart';
import '../logic/jadwal.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class PesananFormScreen extends StatefulWidget {
  const PesananFormScreen({super.key});

  @override
  State<PesananFormScreen> createState() => _PesananFormScreenState();
}

class _PesananFormScreenState extends State<PesananFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _luas = TextEditingController();
  final _durasi = TextEditingController(text: '1');
  final _catatan = TextEditingController();
  int? _petaniId;
  int? _lahanId;
  int? _alatId;
  DateTime _tanggal = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _luas.dispose();
    _durasi.dispose();
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        if (app.loading && app.petani.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Buat Pesanan')),
            body: const LoadingState(),
          );
        }
        final alatList = app.alat
            .where((item) => item.status == StatusAlat.tersedia)
            .toList();
        final lahanList =
            _petaniId == null ? <Lahan>[] : app.lahanUntuk(_petaniId!);
        final alat = _alatDipilih(app);
        final ringkasan = _hitung(app, alat);
        final perluLuas = alat?.satuan != SatuanAlat.perHari;

        return Scaffold(
          appBar: AppBar(title: const Text('Buat Pesanan')),
          body: PageBody(
            maxWidth: 640,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                if (app.petani.isEmpty || alatList.isEmpty)
                  _PeringatanData(
                    pesan: app.petani.isEmpty
                        ? 'Tambahkan petani dan lahan sebelum membuat pesanan.'
                        : 'Belum ada alat berstatus tersedia.',
                    aksiLabel: app.petani.isEmpty
                        ? 'Tambah petani'
                        : 'Tambah alat',
                    onAksi: () => context.push(
                      app.petani.isEmpty ? '/petani' : '/alat',
                    ),
                  ),
                const SectionTitle('Penyewa dan lahan'),
                DropdownButtonFormField<int>(
                  value: _petaniId,
                  decoration: const InputDecoration(labelText: 'Petani'),
                  items: app.petani
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.nama),
                        ),
                      )
                      .toList(),
                  onChanged: app.petani.isEmpty
                      ? null
                      : (value) {
                          setState(() {
                            _petaniId = value;
                            _lahanId = null;
                          });
                        },
                  validator: (value) =>
                      value == null ? 'Pilih petani.' : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: _lahanId,
                  decoration: InputDecoration(
                    labelText: 'Lahan',
                    helperText: lahanList.isEmpty && _petaniId != null
                        ? 'Petani ini belum punya lahan.'
                        : null,
                  ),
                  items: lahanList
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            '${item.nama} · ${item.luasAre.toStringAsFixed(1)} are',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: lahanList.isEmpty
                      ? null
                      : (value) => setState(() => _lahanId = value),
                  validator: (value) => value == null ? 'Pilih lahan.' : null,
                ),
                if (_petaniId != null && lahanList.isEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => context.push('/petani/$_petaniId'),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Tambah lahan untuk petani ini'),
                    ),
                  ),
                const SizedBox(height: 12),
                const SectionTitle('Alat dan jadwal'),
                DropdownButtonFormField<int>(
                  value: _alatId,
                  decoration: const InputDecoration(labelText: 'Alat'),
                  items: alatList
                      .map(
                        (item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(
                            '${item.nama} · ${formatRupiah(item.tarif)} ${item.satuan.label}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: alatList.isEmpty
                      ? null
                      : (value) => setState(() => _alatId = value),
                  validator: (value) => value == null ? 'Pilih alat.' : null,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: _pilihTanggal,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal mulai',
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 18),
                        const SizedBox(width: 8),
                        Text(formatTanggal(_tanggal)),
                      ],
                    ),
                  ),
                ),
                if (perluLuas) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _luas,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Luas lahan (are)',
                      helperText: '100 are = 1 hektar',
                    ),
                    validator: (value) {
                      final number = double.tryParse(
                        (value ?? '').replaceAll(',', '.'),
                      );
                      if (number == null || number <= 0) {
                        return 'Luas harus lebih dari 0 are.';
                      }
                      return null;
                    },
                  ),
                ],
                if (alat?.satuan == SatuanAlat.perHari) ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _durasi,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Durasi sewa (hari)',
                    ),
                    validator: (value) {
                      final number = int.tryParse(value ?? '');
                      if (number == null || number < 1) {
                        return 'Durasi minimal 1 hari.';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _catatan,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                  ),
                ),
                const SizedBox(height: 16),
                if (ringkasan != null)
                  Card(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.35),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ringkasan biaya',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          InfoRow(
                            label: 'Biaya sewa',
                            value: formatRupiah(ringkasan.biayaSewa),
                          ),
                          InfoRow(
                            label: 'Ongkos angkut',
                            value: formatRupiah(ringkasan.ongkosAngkut),
                          ),
                          InfoRow(
                            label: 'Total',
                            value: formatRupiah(ringkasan.total),
                          ),
                          InfoRow(
                            label: 'Jam kerja',
                            value: formatMenit(ringkasan.menit),
                          ),
                          InfoRow(
                            label: 'Hari kerja',
                            value: '${ringkasan.hari} hari',
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : () => _simpan(app),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Menyimpan...' : 'Simpan pesanan'),
                ),
                const SizedBox(height: 24),
              ],
              ),
            ),
          ),
        );
      },
    );
  }

  Alat? _alatDipilih(AppProvider app) {
    final alat = app.alatById(_alatId);
    if (alat == null || alat.status != StatusAlat.tersedia) return null;
    return alat;
  }

  Lahan? _lahanDipilih(AppProvider app) {
    if (_petaniId == null || _lahanId == null) return null;
    for (final item in app.lahanUntuk(_petaniId!)) {
      if (item.id == _lahanId) return item;
    }
    return null;
  }

  _Ringkasan? _hitung(AppProvider app, Alat? alat) {
    final lahan = _lahanDipilih(app);
    if (alat == null || lahan == null) return null;
    final luas = alat.satuan == SatuanAlat.perHari
        ? lahan.luasAre
        : double.tryParse(_luas.text.replaceAll(',', '.')) ?? 0;
    if (alat.satuan == SatuanAlat.perHektar && luas <= 0) {
      return null;
    }
    final durasi = int.tryParse(_durasi.text) ?? 1;
    final biayaSewa = hitungBiayaSewa(
      tarif: alat.tarif,
      luasAre: luas,
      satuan: alat.satuan,
      durasiHari: durasi,
    );
    final ongkosAngkut = hitungOngkosAngkut(lahan.jarakKm);
    final total = hitungTotalTagihan(
      biayaSewa: biayaSewa,
      ongkosAngkut: ongkosAngkut,
    );
    final menit = alat.satuan == SatuanAlat.perHari
        ? durasi * alat.kapasitasHarianMenit
        : hitungMenitKerja(luasAre: luas, jamPerHektar: alat.jamPerHektar);
    final slots = pecahJadwal(
      tanggalMulai: _tanggal,
      menitKerja: menit,
      kapasitasHarianMenit: alat.kapasitasHarianMenit,
    );
    return _Ringkasan(
      biayaSewa: biayaSewa,
      ongkosAngkut: ongkosAngkut,
      total: total,
      menit: menit,
      hari: slots.length,
    );
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (value != null) {
      setState(() => _tanggal = value);
    }
  }

  Future<void> _simpan(AppProvider app) async {
    if (!_formKey.currentState!.validate()) return;
    final petani = app.petaniById(_petaniId);
    final lahan = _lahanDipilih(app);
    final alat = _alatDipilih(app);
    if (petani == null || lahan == null || alat == null) {
      _tampilkanError('Data petani, lahan, atau alat belum lengkap.');
      return;
    }
    final luas = alat.satuan == SatuanAlat.perHektar
        ? double.parse(_luas.text.replaceAll(',', '.'))
        : lahan.luasAre;
    final durasi = int.tryParse(_durasi.text) ?? 1;
    setState(() => _saving = true);
    final message = await app.buatPesanan(
      petani: petani,
      lahan: lahan,
      alat: alat,
      tanggalMulai: _tanggal,
      luasAre: luas,
      durasiHari: durasi,
      catatan: _catatan.text.trim().isEmpty ? null : _catatan.text.trim(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (message != null) {
      _tampilkanError(message);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pesanan berhasil disimpan.')),
    );
    Navigator.of(context).pop();
  }

  void _tampilkanError(String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tidak bisa menyimpan'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _Ringkasan {
  const _Ringkasan({
    required this.biayaSewa,
    required this.ongkosAngkut,
    required this.total,
    required this.menit,
    required this.hari,
  });

  final int biayaSewa;
  final int ongkosAngkut;
  final int total;
  final int menit;
  final int hari;
}

class _PeringatanData extends StatelessWidget {
  const _PeringatanData({
    required this.pesan,
    required this.aksiLabel,
    required this.onAksi,
  });

  final String pesan;
  final String aksiLabel;
  final VoidCallback onAksi;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pesan),
            const SizedBox(height: 8),
            FilledButton.tonal(onPressed: onAksi, child: Text(aksiLabel)),
          ],
        ),
      ),
    );
  }
}
