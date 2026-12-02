import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'petani_screen.dart';

class PetaniDetailScreen extends StatelessWidget {
  const PetaniDetailScreen({super.key, required this.petaniId});

  final int petaniId;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, app, _) {
        final petani = app.petaniById(petaniId);
        if (petani == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Petani')),
            body: const ErrorState(message: 'Data petani tidak ditemukan.'),
          );
        }
        final lahanList = app.lahanUntuk(petaniId);
        return Scaffold(
          appBar: AppBar(
            title: Text(petani.nama),
            actions: [
              IconButton(
                tooltip: 'Ubah petani',
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => PetaniDialog(initial: petani),
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _bukaLahanDialog(context, petaniId),
            backgroundColor: AppColors.primaryDark,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Tambah lahan'),
          ),
          body: PageBody(
            child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoRow(label: 'Nama', value: petani.nama),
                      InfoRow(label: 'Nomor HP', value: petani.noHp),
                      InfoRow(
                        label: 'Alamat',
                        value: petani.alamat?.isNotEmpty == true
                            ? petani.alamat!
                            : '-',
                      ),
                    ],
                  ),
                ),
              ),
              SectionTitle(
                'Lahan (${lahanList.length})',
                action: TextButton.icon(
                  onPressed: () => _bukaLahanDialog(context, petaniId),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                ),
              ),
              if (lahanList.isEmpty)
                EmptyState(
                  icon: Icons.landscape_outlined,
                  title: 'Belum ada lahan',
                  message:
                      'Tambahkan lahan milik ${petani.nama} beserta luas dan jaraknya.',
                  actionLabel: 'Tambah lahan',
                  onAction: () => _bukaLahanDialog(context, petaniId),
                )
              else
                ...lahanList.map(
                  (lahan) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: const AppIconBadge(
                        icon: Icons.landscape_outlined,
                        color: AppColors.accent,
                        size: 42,
                      ),
                      title: Text(
                        lahan.nama,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${lahan.luasAre.toStringAsFixed(1)} are · ${lahan.jarakKm.toStringAsFixed(1)} km\n${lahan.lokasi ?? 'Lokasi belum diisi'}',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontSize: 11.5),
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            _bukaLahanDialog(
                              context,
                              petaniId,
                              lahan: lahan,
                            );
                          } else if (value == 'hapus') {
                            await _hapusLahan(context, app, lahan);
                          }
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(value: 'edit', child: Text('Ubah')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _bukaLahanDialog(
    BuildContext context,
    int petaniId, {
    Lahan? lahan,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (_) => LahanDialog(petaniId: petaniId, initial: lahan),
    );
  }

  Future<void> _hapusLahan(
    BuildContext context,
    AppProvider app,
    Lahan lahan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus lahan?'),
        content: Text('${lahan.nama} akan dihapus permanen.'),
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
    final message = await app.hapusLahan(lahan.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'Lahan dihapus.')),
    );
  }
}

class LahanDialog extends StatefulWidget {
  const LahanDialog({super.key, required this.petaniId, this.initial});

  final int petaniId;
  final Lahan? initial;

  @override
  State<LahanDialog> createState() => _LahanDialogState();
}

class _LahanDialogState extends State<LahanDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _luas;
  late final TextEditingController _lokasi;
  late final TextEditingController _jarak;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nama = TextEditingController(text: widget.initial?.nama ?? '');
    _luas = TextEditingController(
      text: widget.initial == null ? '' : '${widget.initial!.luasAre}',
    );
    _lokasi = TextEditingController(text: widget.initial?.lokasi ?? '');
    _jarak = TextEditingController(
      text: widget.initial == null ? '0' : '${widget.initial!.jarakKm}',
    );
  }

  @override
  void dispose() {
    _nama.dispose();
    _luas.dispose();
    _lokasi.dispose();
    _jarak.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'Tambah Lahan' : 'Ubah Lahan'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama lahan'),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Nama wajib diisi.'
                        : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _luas,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Luas (are)',
                  helperText: '100 are = 1 hektar',
                ),
                validator: (value) {
                  final number = double.tryParse(
                    (value ?? '').replaceAll(',', '.'),
                  );
                  return number == null || number <= 0
                      ? 'Luas harus lebih dari 0 are.'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _jarak,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Jarak (km)',
                  helperText: 'Ongkos angkut Rp 200.000 jika lebih dari 10 km',
                ),
                validator: (value) {
                  final number = double.tryParse(
                    (value ?? '').replaceAll(',', '.'),
                  );
                  return number == null || number < 0
                      ? 'Jarak tidak boleh negatif.'
                      : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lokasi,
                decoration: const InputDecoration(labelText: 'Lokasi'),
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
    final lahan = Lahan(
      id: widget.initial?.id,
      petaniId: widget.petaniId,
      nama: _nama.text.trim(),
      luasAre: double.parse(_luas.text.replaceAll(',', '.')),
      lokasi: _lokasi.text.trim().isEmpty ? null : _lokasi.text.trim(),
      jarakKm: double.parse(_jarak.text.replaceAll(',', '.')),
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
    );
    final message = await context.read<AppProvider>().simpanLahan(lahan);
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
