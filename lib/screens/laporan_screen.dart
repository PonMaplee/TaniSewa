import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../widgets/common.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final pesananBulanIni = app.pesanan.where((item) {
          return item.tanggalMulai.year == _bulan.year &&
              item.tanggalMulai.month == _bulan.month &&
              item.status != StatusPesanan.batal;
        }).toList();
        final pembayaranBulanIni = app.pembayaran.where((item) {
          return item.tanggal.year == _bulan.year &&
              item.tanggal.month == _bulan.month;
        }).toList();

        final totalTagihan = pesananBulanIni.fold(
          0,
          (total, item) => total + item.total,
        );
        final totalDiterima = pembayaranBulanIni.fold(
          0,
          (total, item) => total + item.jumlah,
        );
        final belumLunas = pesananBulanIni.where((item) {
          return item.total - app.dibayarUntuk(item.id ?? 0) > 0;
        }).toList()
          ..sort((a, b) {
            final sisaA = a.total - app.dibayarUntuk(a.id ?? 0);
            final sisaB = b.total - app.dibayarUntuk(b.id ?? 0);
            return sisaB.compareTo(sisaA);
          });

        final perAlat = <int, int>{};
        for (final bayar in pembayaranBulanIni) {
          final pesanan = app.pesananById(bayar.pesananId);
          if (pesanan == null) continue;
          perAlat[pesanan.alatId] =
              (perAlat[pesanan.alatId] ?? 0) + bayar.jumlah;
        }
        final alatTeratas = perAlat.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        final nilaiTertinggi =
            alatTeratas.isEmpty ? 0 : alatTeratas.first.value;

        return Scaffold(
          appBar: AppBar(title: const Text('Laporan')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _bulan = DateTime(_bulan.year, _bulan.month - 1),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pilihBulan,
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(formatBulan(_bulan)),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(
                        () => _bulan = DateTime(_bulan.year, _bulan.month + 1),
                      ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  mainAxisExtent: 118,
                ),
                children: [
                  _LaporanCard(
                    label: 'Total tagihan',
                    value: formatRupiah(totalTagihan),
                    icon: Icons.receipt_long_outlined,
                    color: const Color(0xFF1565C0),
                  ),
                  _LaporanCard(
                    label: 'Diterima',
                    value: formatRupiah(totalDiterima),
                    icon: Icons.payments_outlined,
                    color: const Color(0xFF2E7D32),
                  ),
                  _LaporanCard(
                    label: 'Piutang aktif',
                    value: formatRupiah(app.piutang),
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFFB26A00),
                  ),
                  _LaporanCard(
                    label: 'Pesanan bulan ini',
                    value: '${pesananBulanIni.length}',
                    icon: Icons.receipt_outlined,
                    color: const Color(0xFF6A1B9A),
                  ),
                ],
              ),
              const SectionTitle('Pendapatan per alat'),
              if (alatTeratas.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada pendapatan pada bulan ini.'),
                  ),
                )
              else
                ...alatTeratas.take(5).map((entry) {
                  final alat = app.alatById(entry.key);
                  final rasio =
                      nilaiTertinggi == 0 ? 0.0 : entry.value / nilaiTertinggi;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(alat?.nama ?? 'Alat')),
                              Text(
                                formatRupiah(entry.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: rasio,
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SectionTitle('Pesanan belum lunas'),
              if (belumLunas.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Semua pesanan bulan ini sudah lunas.'),
                  ),
                )
              else
                ...belumLunas.map((item) {
                  final petani = app.petaniById(item.petaniId);
                  final sisa =
                      item.total - app.dibayarUntuk(item.id ?? 0);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(Icons.warning_amber_outlined),
                      title: Text(
                        '${petani?.nama ?? 'Petani'} · ${formatTanggal(item.tanggalMulai)}',
                      ),
                      subtitle: Text('Sisa ${formatRupiah(sisa)}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/pesanan/${item.id}'),
                    ),
                  );
                }),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pilihBulan() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _bulan,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (value != null) {
      setState(() => _bulan = DateTime(value.year, value.month));
    }
  }
}

class _LaporanCard extends StatelessWidget {
  const _LaporanCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
