// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AlatScreen extends StatelessWidget {
  const AlatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Data Alat')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _bukaDialog(context),
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Tambah alat'),
          ),
          body: PageBody(
            child: Builder(
            builder: (context) {
              if (app.loading && app.alat.isEmpty) {
                return const LoadingState();
              }
              if (app.error != null && app.alat.isEmpty) {
                return ErrorState(
                  message: app.error!,
                  onRetry: app.loadAll,
                );
              }
              if (app.alat.isEmpty) {
                return EmptyState(
                  icon: Icons.agriculture,
                  title: 'Belum ada alat',
                  message:
                      'Tambahkan traktor, mesin panen, atau pompa air beserta tarifnya.',
                  actionLabel: 'Tambah alat',
                  onAction: () => _bukaDialog(context),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: app.alat.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final alat = app.alat[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: AppIconBadge(
                        icon: _icon(alat.jenis),
                        color: _warna(alat.jenis),
                        size: 42,
                      ),
                      title: Text(
                        alat.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Text(
                            '${alat.jenis.label} · ${formatRupiah(alat.tarif)} ${alat.satuan.label}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 11.5),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              StatusBadge(
                                label: alat.status.label,
                                color: _statusColor(alat.status),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                alat.kode,
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(fontSize: 10.5),
                              ),
                            ],
                          ),
                        ],
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            _bukaDialog(context, alat: alat);
                          } else if (value == 'hapus') {
                            await _hapus(context, app, alat);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Ubah')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                      onTap: () => _bukaDialog(context, alat: alat),
                    ),
                  );
                },
              );
            },
            ),
          ),
        );
      },
    );
  }

  IconData _icon(JenisAlat jenis) => switch (jenis) {
        JenisAlat.traktor => Icons.agriculture,
        JenisAlat.mesinPanen => Icons.grass,
        JenisAlat.pompaAir => Icons.water_drop_outlined,
      };

  Color _warna(JenisAlat jenis) => switch (jenis) {
        JenisAlat.traktor => AppColors.primary,
        JenisAlat.mesinPanen => AppColors.accent,
        JenisAlat.pompaAir => AppColors.info,
      };

  Color _statusColor(StatusAlat status) => switch (status) {
        StatusAlat.tersedia => AppColors.primary,
        StatusAlat.perawatan => AppColors.accent,
        StatusAlat.nonaktif => AppColors.muted,
      };

  Future<void> _bukaDialog(BuildContext context, {Alat? alat}) async {
    await showDialog<void>(
      context: context,
      builder: (_) => AlatDialog(initial: alat),
    );
  }

  Future<void> _hapus(
    BuildContext context,
    AppProvider app,
    Alat alat,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus alat?'),
        content: Text('${alat.nama} akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final message = await app.hapusAlat(alat.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'Alat dihapus.')),
    );
  }
}

class AlatDialog extends StatefulWidget {
  const AlatDialog({super.key, this.initial});

  final Alat? initial;

  @override
  State<AlatDialog> createState() => _AlatDialogState();
}

class _AlatDialogState extends State<AlatDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kode;
  late final TextEditingController _nama;
  late final TextEditingController _tarif;
  late final TextEditingController _jam;
  late final TextEditingController _kapasitas;
  late JenisAlat _jenis;
  late SatuanAlat _satuan;
  late StatusAlat _status;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _kode = TextEditingController(text: initial?.kode ?? '');
    _nama = TextEditingController(text: initial?.nama ?? '');
    _tarif = TextEditingController(
      text: initial == null ? '' : '${initial.tarif}',
    );
    _jam = TextEditingController(
      text: initial == null ? '8' : '${initial.jamPerHektar}',
    );
    _kapasitas = TextEditingController(
      text: initial == null ? '480' : '${initial.kapasitasHarianMenit}',
    );
    _jenis = initial?.jenis ?? JenisAlat.traktor;
    _satuan = initial?.satuan ?? SatuanAlat.perHektar;
    _status = initial?.status ?? StatusAlat.tersedia;
  }

  @override
  void dispose() {
    _kode.dispose();
    _nama.dispose();
    _tarif.dispose();
    _jam.dispose();
    _kapasitas.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final perluJam = _satuan == SatuanAlat.perHektar;
    return AlertDialog(
      title: Text(widget.initial == null ? 'Tambah Alat' : 'Ubah Alat'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _kode,
                decoration: const InputDecoration(
                  labelText: 'Kode alat',
                  hintText: 'TR-01',
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Kode wajib diisi.'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama alat'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<JenisAlat>(
                value: _jenis,
                decoration: const InputDecoration(labelText: 'Jenis'),
                items: JenisAlat.values
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _jenis = value;
                    if (value == JenisAlat.pompaAir) {
                      _satuan = SatuanAlat.perHari;
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<SatuanAlat>(
                value: _satuan,
                decoration: const InputDecoration(labelText: 'Satuan tarif'),
                items: SatuanAlat.values
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _satuan = value;
                    if (value == SatuanAlat.perHari) {
                      _jam.text = '0';
                    } else if ((double.tryParse(_jam.text) ?? 0) <= 0) {
                      _jam.text = '8';
                    }
                  });
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tarif,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Tarif',
                  prefixText: 'Rp ',
                ),
                validator: (value) {
                  final number = int.tryParse(value ?? '');
                  return number == null || number <= 0
                      ? 'Tarif harus lebih dari 0.'
                      : null;
                },
              ),
              if (perluJam) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _jam,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Jam kerja per hektar',
                  ),
                  validator: (value) {
                    final number = double.tryParse(
                      (value ?? '').replaceAll(',', '.'),
                    );
                    return number == null || number <= 0
                        ? 'Jam kerja harus lebih dari 0.'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _kapasitas,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Kapasitas harian (menit)',
                  ),
                  validator: (value) {
                    final number = int.tryParse(value ?? '');
                    return number == null || number <= 0
                        ? 'Kapasitas harus lebih dari 0.'
                        : null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              DropdownButtonFormField<StatusAlat>(
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: StatusAlat.values
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _status = value);
                },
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
    final tarif = int.parse(_tarif.text);
    final jam = double.parse(_jam.text.replaceAll(',', '.'));
    final kapasitas = int.parse(_kapasitas.text);
    final alat = Alat(
      id: widget.initial?.id,
      kode: _kode.text.trim(),
      nama: _nama.text.trim(),
      jenis: _jenis,
      satuan: _satuan,
      tarif: tarif,
      jamPerHektar: _satuan == SatuanAlat.perHektar ? jam : 0,
      kapasitasHarianMenit: kapasitas,
      status: _status,
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );
    final message = await context.read<AppProvider>().simpanAlat(alat);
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
