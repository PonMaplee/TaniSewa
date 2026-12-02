import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  StatusPesanan? _filter;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final items = _filter == null
            ? app.pesanan
            : app.pesanan.where((item) => item.status == _filter).toList();
        return Scaffold(
          appBar: AppBar(title: const Text('Pesanan')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => context.push('/pesanan/baru'),
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Buat pesanan'),
          ),
          body: PageBody(
            child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Semua'),
                      selected: _filter == null,
                      onSelected: (_) => setState(() => _filter = null),
                    ),
                    const SizedBox(width: 8),
                    ...StatusPesanan.values.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(status.label),
                          selected: _filter == status,
                          onSelected: (_) => setState(() => _filter = status),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (app.loading && app.pesanan.isEmpty) {
                      return const LoadingState();
                    }
                    if (items.isEmpty) {
                      return EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: _filter == null
                            ? 'Belum ada pesanan'
                            : 'Tidak ada pesanan ${_filter!.label.toLowerCase()}',
                        message:
                            'Buat pesanan baru untuk mulai mencatat penyewaan.',
                        actionLabel: 'Buat pesanan',
                        onAction: () => context.push('/pesanan/baru'),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        final petani = app.petaniById(item.petaniId);
                        final lahan = app.lahanById(item.lahanId);
                        final alat = app.alatById(item.alatId);
                        final statusBayar = app.statusUntuk(item);
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: const AppIconBadge(
                              icon: Icons.receipt_long_outlined,
                              color: AppColors.info,
                              size: 42,
                            ),
                            title: Text(
                              '${petani?.nama ?? 'Petani'} · ${lahan?.nama ?? 'Lahan'}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${alat?.nama ?? 'Alat'} · ${formatTanggal(item.tanggalMulai)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 11.5),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StatusBadge(
                                      label: item.status.label,
                                      color: warnaStatusPesanan(item.status),
                                    ),
                                    StatusBadge(
                                      label: statusBayar.label,
                                      color: warnaStatusPembayaran(statusBayar),
                                    ),
                                    Text(
                                      formatRupiah(item.total),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.primaryDark,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            isThreeLine: true,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () =>
                                context.push('/pesanan/${item.id}'),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
            ),
          ),
        );
      },
    );
  }
}
