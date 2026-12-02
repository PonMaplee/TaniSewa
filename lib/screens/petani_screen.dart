import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class PetaniScreen extends StatelessWidget {
  const PetaniScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Data Petani')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _bukaDialog(context),
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: const Icon(Icons.person_add_alt),
            label: const Text('Tambah petani'),
          ),
          body: PageBody(
            child: Builder(
            builder: (context) {
              if (app.loading && app.petani.isEmpty) {
                return const LoadingState();
              }
              if (app.petani.isEmpty) {
                return EmptyState(
                  icon: Icons.people_outline,
                  title: 'Belum ada petani',
                  message:
                      'Tambahkan data petani, lalu tambahkan lahan miliknya.',
                  actionLabel: 'Tambah petani',
                  onAction: () => _bukaDialog(context),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: app.petani.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final petani = app.petani[index];
                  final jumlahLahan = app.lahanUntuk(petani.id!).length;
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: const AppIconBadge(
                        icon: Icons.person_outline_rounded,
                        color: AppColors.info,
                        size: 42,
                      ),
                      title: Text(
                        petani.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${petani.noHp} · $jumlahLahan lahan',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 11.5),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            _bukaDialog(context, petani: petani);
                          } else if (value == 'hapus') {
                            await _hapus(context, app, petani);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Ubah')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                      onTap: () => context.push('/petani/${petani.id}'),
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

  Future<void> _bukaDialog(BuildContext context, {Petani? petani}) async {
    await showDialog<void>(
      context: context,
      builder: (_) => PetaniDialog(initial: petani),
    );
  }

  Future<void> _hapus(
    BuildContext context,
    AppProvider app,
    Petani petani,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus petani?'),
        content: Text('${petani.nama} dan datanya akan dihapus permanen.'),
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
    final message = await app.hapusPetani(petani.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'Petani dihapus.')),
    );
  }
}

class PetaniDialog extends StatefulWidget {
  const PetaniDialog({super.key, this.initial});

  final Petani? initial;

  @override
  State<PetaniDialog> createState() => _PetaniDialogState();
}

class _PetaniDialogState extends State<PetaniDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _hp;
  late final TextEditingController _alamat;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.initial?.nama ?? '');
    _hp = TextEditingController(text: widget.initial?.noHp ?? '');
    _alamat = TextEditingController(text: widget.initial?.alamat ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    _alamat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Tambah Petani' : 'Ubah Petani'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama petani'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hp,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Nomor HP'),
                validator: (value) {
                  final digits =
                      (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                  return digits.length < 10
                      ? 'Nomor HP minimal 10 digit.'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _alamat,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Alamat'),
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
    final petani = Petani(
      id: widget.initial?.id,
      nama: _nama.text.trim(),
      noHp: _hp.text.trim(),
      alamat: _alamat.text.trim().isEmpty ? null : _alamat.text.trim(),
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );
    final message = await context.read<AppProvider>().simpanPetani(petani);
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
