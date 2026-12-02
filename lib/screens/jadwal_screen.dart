import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({super.key});

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  DateTime _tanggal = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final jadwalHariIni = app.jadwalTanggal(_tanggal);
        return Scaffold(
          appBar: AppBar(title: const Text('Jadwal Alat')),
          body: PageBody(
            child: ListView(
              padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => setState(
                        () => _tanggal =
                            _tanggal.subtract(const Duration(days: 1)),
                      ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pilihTanggal,
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text(formatTanggal(_tanggal)),
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(
                        () => _tanggal = _tanggal.add(const Duration(days: 1)),
                      ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (app.alat.isEmpty)
                EmptyState(
                  icon: Icons.agriculture,
                  title: 'Belum ada alat',
                  message: 'Tambahkan alat untuk mulai mengatur jadwal.',
                  actionLabel: 'Tambah alat',
                  onAction: () => context.push('/alat'),
                )
              else ...[
                if (jadwalHariIni.isEmpty)
                  Card(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.4),
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Belum ada pesanan pada tanggal ini.'),
                    ),
                  ),
                const SizedBox(height: 8),
                ...app.alat.map((alat) {
                  final menit = app.menitTerpakai(alat.id!, _tanggal);
                  final kapasitas = alat.kapasitasHarianMenit;
                  final rasio = kapasitas == 0
                      ? 0.0
                      : (menit / kapasitas).clamp(0.0, 1.0);
                  final bookings = jadwalHariIni
                      .where((item) => item.alatId == alat.id)
                      .toList();
                  final warna = menit >= kapasitas
                      ? const Color(0xFFC62828)
                      : menit > 0
                          ? const Color(0xFFB26A00)
                          : const Color(0xFF2E7D32);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              AppIconBadge(
                                icon: Icons.agriculture,
                                color: warnaStatusAlat(alat.status),
                                size: 38,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  alat.nama,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                              StatusBadge(
                                label: alat.status.label,
                                color: warnaStatusAlat(alat.status),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: rasio,
                              minHeight: 8,
                              color: warna,
                              backgroundColor: warna.withValues(alpha: 0.15),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$menit dari $kapasitas menit terpakai',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          if (bookings.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text('Tersedia sepanjang hari.'),
                            )
                          else
                            ...bookings.map((item) {
                              final pesanan =
                                  app.pesananById(item.pesananId);
                              final petani =
                                  app.petaniById(pesanan?.petaniId);
                              final lahan =
                                  app.lahanById(pesanan?.lahanId);
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                leading: const AppIconBadge(
                                  icon: Icons.event_outlined,
                                  color: AppColors.info,
                                  size: 32,
                                ),
                                title: Text(
                                  '${petani?.nama ?? 'Petani'} · ${lahan?.nama ?? 'Lahan'}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                                subtitle: Text(
                                  '${formatMenit(item.menitTerpakai)} · ${pesanan?.status.label ?? ''}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: pesanan == null
                                    ? null
                                    : () => context.push(
                                          '/pesanan/${pesanan.id}',
                                        ),
                              );
                            }),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pilihTanggal() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (value != null) {
      setState(() => _tanggal = value);
    }
  }
}
