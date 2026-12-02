import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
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
          body: PageBody(
            child: ListView(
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
                  StatTile(
                    label: 'Total tagihan',
                    value: formatRupiah(totalTagihan),
                    icon: Icons.receipt_long_outlined,
                    color: AppColors.info,
                  ),
                  StatTile(
                    label: 'Diterima',
                    value: formatRupiah(totalDiterima),
                    icon: Icons.payments_outlined,
                    color: AppColors.primary,
                  ),
                  StatTile(
                    label: 'Piutang aktif',
                    value: formatRupiah(app.piutang),
                    icon: Icons.account_balance_wallet_outlined,
                    color: AppColors.accent,
                  ),
                  StatTile(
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
                              const AppIconBadge(
                                icon: Icons.agriculture,
                                color: AppColors.primary,
                                size: 32,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  alat?.nama ?? 'Alat',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Text(
                                formatRupiah(entry.value),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12.5,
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
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      leading: const AppIconBadge(
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.accent,
                        size: 38,
                      ),
                      title: Text(
                        '${petani?.nama ?? 'Petani'} · ${formatTanggal(item.tanggalMulai)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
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


