import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/makanan.dart';
import '../../models/pengaturan.dart';
import '../../models/promo.dart';
import '../../services/menu_service.dart';
import '../../services/promo_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';

class PromoFormScreen extends StatefulWidget {
  final Promo? promo; // null = tambah baru
  const PromoFormScreen({super.key, this.promo});

  @override
  State<PromoFormScreen> createState() => _PromoFormScreenState();
}

class _PromoFormScreenState extends State<PromoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulC = TextEditingController();
  final _hargaC = TextEditingController();
  List<Makanan>? _menus;
  String? _menuId;
  late Set<int> _hari;
  late bool _aktif;
  bool _loading = false;

  bool get _edit => widget.promo != null;

  Makanan? get _menuDipilih =>
      _menus?.where((m) => m.id == _menuId).firstOrNull;

  @override
  void initState() {
    super.initState();
    final p = widget.promo;
    _judulC.text = p?.judul ?? '';
    _hargaC.text = p != null ? '${p.hargaPromo}' : '';
    _hari = p?.hari.toSet() ?? {DateTime.now().weekday};
    _aktif = p?.aktif ?? true;
    _muatMenu(p?.menuId);
  }

  Future<void> _muatMenu(String? awal) async {
    try {
      final list = await MenuService().semuaMenu().first;
      if (!mounted) return;
      setState(() {
        _menus = list;
        _menuId = list.any((m) => m.id == awal) ? awal : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _menus = []);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat menu: $e')),
      );
    }
  }

  @override
  void dispose() {
    _judulC.dispose();
    _hargaC.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_hari.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal satu hari')),
      );
      return;
    }
    final menu = _menuDipilih!;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    setState(() => _loading = true);
    try {
      final promo = Promo(
        id: widget.promo?.id ?? '',
        judul: _judulC.text.trim().isEmpty
            ? 'Spesial ${menu.nama}'
            : _judulC.text.trim(),
        menuId: menu.id,
        hargaPromo: int.parse(_hargaC.text),
        hari: _hari.toList()..sort(),
        aktif: _aktif,
      );
      final service = PromoService();
      if (_edit) {
        await service.ubah(promo);
      } else {
        await service.tambah(promo);
      }
      nav.pop();
      messenger.showSnackBar(
        SnackBar(content: Text(_edit ? 'Promo diperbarui' : 'Promo ditambahkan')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final menus = _menus;
    return Scaffold(
      appBar: AppBar(
        title: Text(_edit ? 'Ubah Promo' : 'Tambah Promo'),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
      ),
      body: menus == null
          ? const Center(child: CircularProgressIndicator())
          : menus.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada menu.\nTambahkan menu dulu di tab Menu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Menu yang dipromokan',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _menuId,
                            isExpanded: true,
                            hint: const Text('Pilih menu'),
                            items: menus
                                .map((m) => DropdownMenuItem(
                                      value: m.id,
                                      child: Text(
                                        '${m.nama} • ${formatRupiah(m.harga)}',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ))
                                .toList(),
                            onChanged: (v) => setState(() => _menuId = v),
                            validator: (v) =>
                                v == null ? 'Pilih menu dulu' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _judulC,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Judul banner (contoh: Spesial Jumat)',
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _hargaC,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              hintText: 'Harga promo per porsi',
                              prefixText: 'Rp ',
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Harga promo wajib diisi';
                              }
                              final h = int.parse(v);
                              if (h <= 0) return 'Harga harus lebih dari 0';
                              final m = _menuDipilih;
                              if (m != null && h >= m.harga) {
                                return 'Harus lebih murah dari harga normal '
                                    '(${formatRupiah(m.harga)})';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          const Text('Berlaku pada hari',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            children: List.generate(7, (i) {
                              final hari = i + 1;
                              final aktif = _hari.contains(hari);
                              return FilterChip(
                                label: Text(Pengaturan.namaHari[i]),
                                selected: aktif,
                                showCheckmark: false,
                                selectedColor: AppColors.green,
                                backgroundColor: Colors.white,
                                labelStyle: TextStyle(
                                  color: aktif ? Colors.white : AppColors.dark,
                                  fontWeight: FontWeight.w600,
                                ),
                                onSelected: (v) => setState(() {
                                  if (v) {
                                    _hari.add(hari);
                                  } else {
                                    _hari.remove(hari);
                                  }
                                }),
                              );
                            }),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Promo aktif'),
                            subtitle: const Text(
                              'Matikan untuk menyembunyikan tanpa menghapus',
                              style: TextStyle(fontSize: 12),
                            ),
                            value: _aktif,
                            activeThumbColor: AppColors.green,
                            onChanged: (v) => setState(() => _aktif = v),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _loading ? null : _simpan,
                            child: _loading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(_edit ? 'Simpan Perubahan' : 'Simpan Promo'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}