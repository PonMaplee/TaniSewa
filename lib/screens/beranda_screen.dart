import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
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
            titleSpacing: 20,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.eco, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 10),
                const Text('TaniSewa'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: app.loadAll,
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: PageBody(
            child: RefreshIndicator(
              onRefresh: app.loadAll,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  Text(
                    'Selamat datang',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                          fontSize: 12.5,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Kelola sewa alat hari ini',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 18),
                  _HeroHariIni(
                    jumlahPesanan: app.pesananHariIni,
                    jumlahAlat: app.alatTersedia,
                    onJadwal: () => context.go('/jadwal'),
                    onPesanan: () => context.push('/pesanan/baru'),
                  ),
                  const SizedBox(height: 14),
                  _StatGrid(app: app),
                  const SectionTitle('Aksi cepat'),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_rounded,
                          label: 'Buat\npesanan',
                          color: AppColors.primary,
                          onTap: () => context.push('/pesanan/baru'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.agriculture_outlined,
                          label: 'Data\nalat',
                          color: AppColors.accent,
                          onTap: () => context.push('/alat'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.people_outline_rounded,
                          label: 'Data\npetani',
                          color: AppColors.info,
                          onTap: () => context.push('/petani'),
                        ),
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
                    const _EmptyJadwal()
                  else
                    ...jadwalHariIni.take(5).map((jadwal) {
                      final pesanan = app.pesananById(jadwal.pesananId);
                      final alat = app.alatById(jadwal.alatId);
                      final petani = app.petaniById(pesanan?.petaniId);
                      final lahan = app.lahanById(pesanan?.lahanId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            leading: const AppIconBadge(
                              icon: Icons.event_available_outlined,
                              size: 40,
                            ),
                            title: Text(
                              alat?.nama ?? 'Alat',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            subtitle: Text(
                              '${petani?.nama ?? 'Petani'} · ${lahan?.nama ?? 'Lahan'}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatMenit(jadwal.menitTerpakai),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(color: AppColors.primary),
                                ),
                                const SizedBox(width: 2),
                                const Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                            onTap: pesanan == null
                                ? null
                                : () => context.push('/pesanan/${pesanan.id}'),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroHariIni extends StatelessWidget {
  const _HeroHariIni({
    required this.jumlahPesanan,
    required this.jumlahAlat,
    required this.onJadwal,
    required this.onPesanan,
  });

  final int jumlahPesanan;
  final int jumlahAlat;
  final VoidCallback onJadwal;
  final VoidCallback onPesanan;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: AppColors.primaryDark,
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -50,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: 18,
              bottom: -34,
              child: Icon(
                Icons.agriculture,
                size: 150,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'PESANAN HARI INI',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$jumlahAlat alat siap',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$jumlahPesanan',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 46,
                          height: 0.95,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Text(
                          'pesanan aktif',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: onPesanan,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Pesanan baru'),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: onJadwal,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 42),
                        ),
                        child: const Text('Lihat jadwal'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.app});

  final AppProvider app;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final alat = StatTile(
          icon: Icons.agriculture_outlined,
          label: 'Alat tersedia',
          value: '${app.alatTersedia}/${app.alat.length}',
          color: AppColors.info,
        );
        final pendapatan = StatTile(
          icon: Icons.payments_outlined,
          label: 'Pendapatan bulan ini',
          value: formatRupiah(app.pendapatanBulanIni),
          color: AppColors.primary,
        );
        final piutang = StatTile(
          icon: Icons.account_balance_wallet_outlined,
          label: 'Piutang aktif',
          value: formatRupiah(app.piutang),
          color: AppColors.accent,
        );
        if (constraints.maxWidth >= 560) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: alat),
              const SizedBox(width: 10),
              Expanded(child: pendapatan),
              const SizedBox(width: 10),
              Expanded(child: piutang),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: alat),
                const SizedBox(width: 10),
                Expanded(child: pendapatan),
              ],
            ),
            const SizedBox(height: 10),
            _WidePiutang(value: formatRupiah(app.piutang)),
          ],
        );
      },
    );
  }
}

class _WidePiutang extends StatelessWidget {
  const _WidePiutang({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const AppIconBadge(
            icon: Icons.account_balance_wallet_outlined,
            color: AppColors.accent,
            size: 38,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Piutang aktif',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 11.5,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconBadge(icon: icon, color: color, size: 34),
              const SizedBox(height: 10),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyJadwal extends StatelessWidget {
  const _EmptyJadwal();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const AppIconBadge(
            icon: Icons.event_busy_outlined,
            color: AppColors.muted,
            size: 36,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Belum ada alat yang dijadwalkan hari ini.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
