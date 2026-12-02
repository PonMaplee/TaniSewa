// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/pembayaran.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class PesananDetailScreen extends StatelessWidget {
  const PesananDetailScreen({super.key, required this.pesananId});

  final int pesananId;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final pesanan = app.pesananById(pesananId);
        if (pesanan == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Pesanan')),
            body: const ErrorState(message: 'Pesanan tidak ditemukan.'),
          );
        }
        final petani = app.petaniById(pesanan.petaniId);
        final lahan = app.lahanById(pesanan.lahanId);
        final alat = app.alatById(pesanan.alatId);
        final jadwal = app.jadwalUntukPesanan(pesananId);
        final pembayaran = app.pembayaran
            .where((item) => item.pesananId == pesananId)
            .toList();
        final dibayar = app.dibayarUntuk(pesananId);
        final sisa = sisaTagihan(total: pesanan.total, sudahDibayar: dibayar);
        final statusBayar = app.statusUntuk(pesanan);

        return Scaffold(
          appBar: AppBar(title: const Text('Detail Pesanan')),
          body: PageBody(
            child: ListView(
              padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${petani?.nama ?? 'Petani'} · ${lahan?.nama ?? 'Lahan'}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          StatusBadge(
                            label: pesanan.status.label,
                            color: warnaStatusPesanan(pesanan.status),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      InfoRow(
                        label: 'Alat',
                        value: alat?.nama ?? 'Alat tidak ditemukan',
                      ),
                      InfoRow(
                        label: 'Tanggal mulai',
                        value: formatTanggal(pesanan.tanggalMulai),
                      ),
                      InfoRow(
                        label: 'Luas',
                        value:
                            '${pesanan.luasAre.toStringAsFixed(1)} are (${(pesanan.luasAre / 100).toStringAsFixed(2)} ha)',
                      ),
                      InfoRow(
                        label: 'Jarak',
                        value: '${pesanan.jarakKm.toStringAsFixed(1)} km',
                      ),
                      InfoRow(
                        label: 'Biaya sewa',
                        value: formatRupiah(pesanan.biayaSewa),
                      ),
                      InfoRow(
                        label: 'Ongkos angkut',
                        value: formatRupiah(pesanan.ongkosAngkut),
                      ),
                      InfoRow(
                        label: 'Total tagihan',
                        value: formatRupiah(pesanan.total),
                      ),
                      if (pesanan.catatan?.isNotEmpty == true)
                        InfoRow(label: 'Catatan', value: pesanan.catatan!),
                    ],
                  ),
                ),
              ),
              SectionTitle('Jadwal (${jadwal.length} hari)'),
              if (jadwal.isEmpty)
                const Text('Jadwal sudah dilepas karena pesanan dibatalkan.')
              else
                ...jadwal.map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const AppIconBadge(
                        icon: Icons.event_outlined,
                        color: AppColors.info,
                        size: 36,
                      ),
                      title: Text(formatTanggal(item.tanggal)),
                      trailing: Text(formatMenit(item.menitTerpakai)),
                    ),
                  ),
                ),
              SectionTitle(
                'Pembayaran',
                action: pesanan.status != StatusPesanan.batal && sisa > 0
                    ? TextButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => PembayaranDialog(
                            pesanan: pesanan,
                            sisa: sisa,
                          ),
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah'),
                      )
                    : null,
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Status pembayaran',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          StatusBadge(
                            label: statusBayar.label,
                            color: warnaStatusPembayaran(statusBayar),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      InfoRow(label: 'Sudah dibayar', value: formatRupiah(dibayar)),
                      InfoRow(label: 'Sisa tagihan', value: formatRupiah(sisa)),
                      if (pembayaran.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text('Belum ada pembayaran.'),
                        )
                      else
                        ...pembayaran.map(
                          (item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const AppIconBadge(
                              icon: Icons.payments_outlined,
                              color: AppColors.primary,
                              size: 34,
                            ),
                            title: Text(formatRupiah(item.jumlah)),
                            subtitle: Text(
                              '${formatTanggal(item.tanggal)} · ${item.metode.label}'
                              '${item.catatan?.isNotEmpty == true ? ' · ${item.catatan}' : ''}',
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (pesanan.status == StatusPesanan.dijadwalkan) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => _selesaikan(context, app, pesanan),
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Selesaikan'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _batalkan(context, app, pesanan),
                        icon: const Icon(Icons.cancel_outlined),
                        label: const Text('Batalkan'),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
            ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _selesaikan(
    BuildContext context,
    AppProvider app,
    Pesanan pesanan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selesaikan pesanan?'),
        content: const Text('Pesanan akan ditandai selesai.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Selesaikan'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await app.selesaikanPesanan(pesanan.id!);
    }
  }

  Future<void> _batalkan(
    BuildContext context,
    AppProvider app,
    Pesanan pesanan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan pesanan?'),
        content: const Text(
          'Jadwal alat akan dilepas dan pesanan ditandai batal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan pesanan'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await app.batalkanPesanan(pesanan.id!);
    }
  }
}

class PembayaranDialog extends StatefulWidget {
  const PembayaranDialog({
    super.key,
    required this.pesanan,
    required this.sisa,
  });

  final Pesanan pesanan;
  final int sisa;

  @override
  State<PembayaranDialog> createState() => _PembayaranDialogState();
}

class _PembayaranDialogState extends State<PembayaranDialog> {
  final _formKey = GlobalKey<FormState>();
  final _jumlah = TextEditingController();
  final _catatan = TextEditingController();
  MetodePembayaran _metode = MetodePembayaran.tunai;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _jumlah.dispose();
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Pembayaran'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _jumlah,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Jumlah',
                  prefixText: 'Rp ',
                  helperText: 'Sisa tagihan ${formatRupiah(widget.sisa)}',
                ),
                validator: (value) {
                  final number = int.tryParse(value ?? '');
                  if (number == null || number <= 0) {
                    return 'Jumlah harus lebih dari 0.';
                  }
                  if (number > widget.sisa) {
                    return 'Jumlah melebihi sisa tagihan.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<MetodePembayaran>(
                value: _metode,
                decoration: const InputDecoration(labelText: 'Metode'),
                items: MetodePembayaran.values
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _metode = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _catatan,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _simpan,
          child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
        ),
      ],
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final message = await context.read<AppProvider>().tambahPembayaran(
          pesanan: widget.pesanan,
          jumlah: int.parse(_jumlah.text),
          metode: _metode,
          catatan: _catatan.text.trim().isEmpty ? null : _catatan.text.trim(),
        );
    if (!mounted) return;
    if (message != null) {
      setState(() {
        _saving = false;
        _error = message;
      });
      return;
    }
    Navigator.pop(context);
  }
}
