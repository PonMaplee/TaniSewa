import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/common.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        if (app.loading && app.alat.isEmpty && app.petani.isEmpty) {
          return const Scaffold(body: LoadingState());
        }
        if (app.error != null && app.alat.isEmpty) {
          return Scaffold(
            body: ErrorState(message: app.error!, onRetry: app.loadAll),
          );
        }
        final jadwalHariIni = app.jadwalTanggal(DateTime.now());
        return Scaffold(
          appBar: AppBar(
            title: const Text('TaniSewa'),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: app.loadAll,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: app.loadAll,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Ringkasan hari ini',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  formatTanggal(DateTime.now()),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 118,
                  ),
                  children: [
                    _RingkasanCard(
                      icon: Icons.event_available,
                      label: 'Pesanan hari ini',
                      value: '${app.pesananHariIni}',
                      color: const Color(0xFF2E7D32),
                    ),
                    _RingkasanCard(
                      icon: Icons.agriculture,
                      label: 'Alat tersedia',
                      value: '${app.alatTersedia}/${app.alat.length}',
                      color: const Color(0xFF1565C0),
                    ),
                    _RingkasanCard(
                      icon: Icons.payments_outlined,
                      label: 'Pendapatan bulan ini',
                      value: formatRupiah(app.pendapatanBulanIni),
                      color: const Color(0xFF00695C),
                    ),
                    _RingkasanCard(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Piutang aktif',
                      value: formatRupiah(app.piutang),
                      color: const Color(0xFFB26A00),
                    ),
                  ],
                ),
                const SectionTitle('Aksi cepat'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/pesanan/baru'),
                      icon: const Icon(Icons.add),
                      label: const Text('Buat pesanan'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/alat'),
                      icon: const Icon(Icons.agriculture),
                      label: const Text('Data alat'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/petani'),
                      icon: const Icon(Icons.people_outline),
                      label: const Text('Data petani'),
                    ),
                  ],
                ),
                SectionTitle(
                  'Jadwal hari ini',
                  action: TextButton(
                    onPressed: () => context.go('/jadwal'),
                    child: const Text('Lihat semua'),
                  ),
                ),
                if (jadwalHariIni.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Belum ada alat yang dijadwalkan hari ini.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  )
                else
                  ...jadwalHariIni.take(5).map((jadwal) {
                    final pesanan = app.pesananById(jadwal.pesananId);
                    final alat = app.alatById(jadwal.alatId);
                    final petani = app.petaniById(pesanan?.petaniId);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.schedule),
                        ),
                        title: Text(alat?.nama ?? 'Alat'),
                        subtitle: Text(
                          '${petani?.nama ?? 'Petani'} · ${formatMenit(jadwal.menitTerpakai)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: pesanan == null
                            ? null
                            : () => context.push('/pesanan/${pesanan.id}'),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RingkasanCard extends StatelessWidget {
  const _RingkasanCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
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
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
