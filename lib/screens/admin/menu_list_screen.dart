import 'package:flutter/material.dart';
import '../../models/makanan.dart';
import '../../services/menu_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/menu_image.dart';
import 'menu_form_screen.dart';

class MenuListScreen extends StatefulWidget {
  const MenuListScreen({super.key});

  @override
  State<MenuListScreen> createState() => _MenuListScreenState();
}

class _MenuListScreenState extends State<MenuListScreen> {
  final _service = MenuService();
  late final Stream<List<Makanan>> _stream = _service.semuaMenu();
  String _filter = 'Semua';

  Future<void> _hapus(Makanan m) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('"${m.nama}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ya == true) {
      await _service.hapus(m.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Menu dihapus')),
        );
      }
    }
  }

  void _bukaForm([Makanan? m]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => MenuFormScreen(makanan: m)),
    );
  }

  int _hitung(List<Makanan> semua, String f) {
    if (f == 'Semua') return semua.length;
    if (f == 'Habis') return semua.where((m) => !m.tersedia).length;
    return semua.where((m) => m.kategori == f).length;
  }

  bool _cocok(Makanan m) {
    if (_filter == 'Semua') return true;
    if (_filter == 'Habis') return !m.tersedia;
    return m.kategori == _filter;
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Semua', ...Makanan.kategoriList, 'Habis'];
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu'),
      ),
      body: StreamBuilder<List<Makanan>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Gagal memuat: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final semua = snap.data!;
          final list = semua.where(_cocok).toList();

          return Column(
            children: [
              SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  children: filters.map((f) {
                    final aktif = _filter == f;
                    final warna =
                        f == 'Habis' ? Colors.red.shade700 : AppColors.dark;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('$f (${_hitung(semua, f)})'),
                        selected: aktif,
                        showCheckmark: false,
                        selectedColor: warna,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: aktif ? Colors.white : AppColors.dark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            semua.isEmpty
                                ? 'Belum ada menu.\nTekan "Tambah Menu" untuk mulai.'
                                : 'Tidak ada menu di bagian ini',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: list.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final m = list[i];
                          return Card(
                            margin: EdgeInsets.zero,
                            color: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: m.tersedia
                                    ? AppColors.light
                                    : Colors.red.shade200,
                              ),
                            ),
                            child: ListTile(
                              onTap: () => _bukaForm(m),
                              leading: Opacity(
                                opacity: m.tersedia ? 1 : 0.45,
                                child: MenuImage(foto: m.foto),
                              ),
                              title: Text(
                                m.nama,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${formatRupiah(m.harga)}  •  ${m.kategori}'
                                '${m.tersedia ? '' : '  •  Habis'}',
                                style: TextStyle(
                                  color: m.tersedia
                                      ? null
                                      : Colors.red.shade700,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: m.tersedia,
                                    activeThumbColor: AppColors.green,
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    onChanged: (v) =>
                                        _service.setTersedia(m.id, v),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (v) {
                                      if (v == 'edit') _bukaForm(m);
                                      if (v == 'hapus') _hapus(m);
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                          value: 'edit', child: Text('Ubah')),
                                      PopupMenuItem(
                                          value: 'hapus',
                                          child: Text('Hapus')),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}