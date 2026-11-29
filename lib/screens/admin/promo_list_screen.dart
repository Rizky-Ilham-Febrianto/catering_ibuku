import 'package:flutter/material.dart';
import '../../models/makanan.dart';
import '../../models/promo.dart';
import '../../services/menu_service.dart';
import '../../services/promo_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/menu_image.dart';
import 'promo_form_screen.dart';

class PromoListScreen extends StatefulWidget {
  const PromoListScreen({super.key});

  @override
  State<PromoListScreen> createState() => _PromoListScreenState();
}

class _PromoListScreenState extends State<PromoListScreen> {
  final Stream<List<Makanan>> _menus = MenuService().semuaMenu();
  final Stream<List<Promo>> _promos = PromoService().semua();

  void _form([Promo? p]) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PromoFormScreen(promo: p)),
    );
  }

  Future<void> _hapus(Promo p) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus promo?'),
        content: Text('Promo "${p.judul.isEmpty ? 'tanpa judul' : p.judul}" akan dihapus.'),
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
    if (ya == true) await PromoService().hapus(p.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Promo'),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        backgroundColor: AppColors.green,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Promo'),
      ),
      body: StreamBuilder<List<Makanan>>(
        stream: _menus,
        builder: (context, menuSnap) {
          final menus = menuSnap.data ?? [];
          return StreamBuilder<List<Promo>>(
            stream: _promos,
            builder: (context, snap) {
              if (snap.hasError) {
                return Center(child: Text('Gagal memuat: ${snap.error}'));
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = snap.data!;
              if (list.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada promo.\nTekan "Tambah Promo" untuk membuat\n'
                      'menu spesial di hari tertentu.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final pr = list[i];
                  final idx = menus.indexWhere((m) => m.id == pr.menuId);
                  final menu = idx < 0 ? null : menus[idx];
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: pr.berlakuHariIni
                            ? AppColors.green
                            : AppColors.light,
                        width: pr.berlakuHariIni ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        MenuImage(foto: menu?.foto ?? '', width: 64, height: 64),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pr.judul.isEmpty ? 'Tanpa judul' : pr.judul,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.dark,
                                ),
                              ),
                              Text(
                                menu == null ? 'Menu sudah dihapus' : menu.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: menu == null
                                      ? Colors.red.shade700
                                      : AppColors.muted,
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    formatRupiah(pr.hargaPromo),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  if (menu != null) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      formatRupiah(menu.harga),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.muted,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Text(
                                pr.ringkasHari,
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.muted),
                              ),
                              if (pr.berlakuHariIni)
                                const Text(
                                  '● Tampil hari ini',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.green,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Switch(
                              value: pr.aktif,
                              activeThumbColor: AppColors.green,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              onChanged: (v) =>
                                  PromoService().setAktif(pr.id, v),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (v) {
                                if (v == 'edit') _form(pr);
                                if (v == 'hapus') _hapus(pr);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Ubah')),
                                PopupMenuItem(
                                    value: 'hapus', child: Text('Hapus')),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}