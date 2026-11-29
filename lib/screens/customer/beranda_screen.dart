import 'package:flutter/material.dart';
import '../../models/app_user.dart';
import '../../models/makanan.dart';
import '../../models/pengaturan.dart';
import '../../models/promo.dart';
import '../../services/menu_service.dart';
import '../../services/promo_service.dart';
import '../../services/settings_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/jam_helper.dart';
import '../../widgets/menu_image.dart';
import 'detail_screen.dart';

class BerandaScreen extends StatefulWidget {
  final AppUser user;
  final VoidCallback onLihatMenu;
  const BerandaScreen({
    super.key,
    required this.user,
    required this.onLihatMenu,
  });

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  final Stream<List<Makanan>> _menus = MenuService().semuaMenu();
  final Stream<List<Promo>> _promos = PromoService().semua();
  final Stream<Pengaturan> _settings = SettingsService().stream();

  void _buka(Makanan m, {int? promoHarga}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(makanan: m, promoHarga: promoHarga),
      ),
    );
  }

  Widget _chipStatus(bool buka) {
    final warna = buka ? AppColors.green : Colors.red.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: warna),
          const SizedBox(width: 6),
          Text(
            buka ? 'Buka sekarang' : 'Sedang tutup',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pesan catering untuk acara Anda',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Dimasak sendiri oleh Ibu, dengan cinta.',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
          Text('🍱', style: TextStyle(fontSize: 52)),
        ],
      ),
    );
  }

  Widget _andalan(List<Makanan> list) {
    if (list.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text('Belum ada menu tersedia',
              style: TextStyle(color: AppColors.muted)),
        ),
      );
    }
    return SizedBox(
      height: 168,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final m = list[i];
          return GestureDetector(
            onTap: () => _buka(m),
            child: SizedBox(
              width: 150,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MenuImage(foto: m.foto, width: 150, height: 100, radius: 14),
                  const SizedBox(height: 6),
                  Text(
                    m.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    formatRupiah(m.harga),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _promoSection(List<Makanan> menus) {
    return StreamBuilder<List<Promo>>(
      stream: _promos,
      builder: (context, snap) {
        final aktif = (snap.data ?? []).where((p) => p.berlakuHariIni);
        final tampil = <Widget>[];
        for (final pr in aktif) {
          final idx = menus.indexWhere((m) => m.id == pr.menuId);
          if (idx < 0) continue;
          final menu = menus[idx];
          if (!menu.tersedia) continue;
          tampil.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PromoBanner(
                promo: pr,
                menu: menu,
                onTap: () => _buka(menu, promoHarga: pr.hargaPromo),
              ),
            ),
          );
        }
        if (tampil.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            const Text(
              '🔥 Promo Spesial Hari Ini',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 10),
            ...tampil,
          ],
        );
      },
    );
  }

  Widget _barisInfo(IconData ikon, String teks) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(teks,
                  style: const TextStyle(color: AppColors.dark, fontSize: 13)),
            ),
          ],
        ),
      );

  Widget _info(Pengaturan p, bool buka) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.light),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.storefront_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.namaUsaha,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
              ),
              _chipStatus(buka),
            ],
          ),
          if (p.tentang.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              p.tentang,
              style: const TextStyle(color: AppColors.muted, height: 1.4),
            ),
          ],
          const SizedBox(height: 6),
          _barisInfo(
            Icons.schedule,
            '${p.ringkasHari}, ${p.jamBuka} - ${p.jamTutup}',
          ),
          if (p.alamatUsaha.isNotEmpty)
            _barisInfo(Icons.location_on_outlined, p.alamatUsaha),
          if (p.noWa.isNotEmpty)
            _barisInfo(Icons.chat_outlined, 'WhatsApp: ${p.noWa}'),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Pengaturan>(
      stream: _settings,
      builder: (context, setSnap) {
        final p = setSnap.data ?? const Pengaturan();
        final buka = sedangBuka(p, DateTime.now());

        return StreamBuilder<List<Makanan>>(
          stream: _menus,
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(child: Text('Gagal memuat: ${snap.error}'));
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final menus = snap.data!;
            final andalan = menus.where((m) => m.tersedia).take(6).toList();

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Halo, ${widget.user.nama}! 👋',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Mau pesan apa hari ini?',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                    _chipStatus(buka),
                  ],
                ),
                const SizedBox(height: 16),
                _hero(),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Menu Andalan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onLihatMenu,
                      child: const Text('Lihat semua'),
                    ),
                  ],
                ),
                _andalan(andalan),
                _promoSection(menus),
                const SizedBox(height: 12),
                const Text(
                  'Tentang Usaha',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 10),
                _info(p, buka),
                const SizedBox(height: 8),
              ],
            );
          },
        );
      },
    );
  }
}

class _PromoBanner extends StatelessWidget {
  final Promo promo;
  final Makanan menu;
  final VoidCallback onTap;
  const _PromoBanner({
    required this.promo,
    required this.menu,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final judul = promo.judul.isEmpty ? 'Spesial ${menu.nama}' : promo.judul;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
              colors: [AppColors.green, Color(0xFF47703A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'PROMO HARI INI',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      menu.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatRupiah(promo.hargaPromo),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            formatRupiah(menu.harga),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pesan sekarang  ›',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: MenuImage(
                  foto: menu.foto,
                  width: 104,
                  height: 104,
                  radius: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}