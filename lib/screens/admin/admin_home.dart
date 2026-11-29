import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/app_user.dart';
import '../../models/pesanan.dart';
import '../../services/order_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import 'dashboard_screen.dart';
import 'laporan_screen.dart';
import 'menu_list_screen.dart';
import 'pengaturan_screen.dart';
import 'pesanan_masuk_screen.dart';
import 'promo_list_screen.dart';
import 'ulasan_admin_screen.dart';

class AdminHome extends StatefulWidget {
  final AppUser user;
  const AdminHome({super.key, required this.user});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _index = 0;
  late final Stream<List<Pesanan>> _stream;
  final Set<String> _dikenal = {};
  bool _awal = true;

  static const _judul = [
    'Dashboard',
    'Kelola Menu',
    'Pesanan Masuk',
    'Laporan',
    'Pengaturan',
  ];

  @override
  void initState() {
    super.initState();
    _stream = OrderService().semuaPesanan();
  }

  void _cekPesananBaru(List<Pesanan> list) {
    final baru = list
        .where((p) => p.status == 'menunggu' && !_dikenal.contains(p.id))
        .toList();
    _dikenal.addAll(list.map((p) => p.id));
    if (_awal) {
      _awal = false;
      return;
    }
    if (baru.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tampilkanAlert(baru);
    });
  }

  void _tampilkanAlert(List<Pesanan> baru) {
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    final teks = baru.length == 1
        ? 'Pesanan baru dari ${baru.first.namaPelanggan} • '
            '${formatRupiah(baru.first.total)}'
        : '${baru.length} pesanan baru masuk';
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(teks),
        duration: const Duration(seconds: 8),
        backgroundColor: AppColors.dark,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'LIHAT',
          textColor: AppColors.accent,
          onPressed: () => setState(() => _index = 2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pesanan>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasData) _cekPesananBaru(snap.data!);

        final list = snap.data ?? [];
        final menunggu = list.where((p) => p.status == 'menunggu').length;
        final perluPesanan = _index == 0 || _index == 2 || _index == 3;

        Widget body;
        if (perluPesanan && snap.hasError) {
          body = Center(child: Text('Gagal memuat: ${snap.error}'));
        } else if (perluPesanan && !snap.hasData) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          body = IndexedStack(
            index: _index,
            children: [
              DashboardScreen(
                user: widget.user,
                pesanan: list,
                onLihatPesanan: () => setState(() => _index = 2),
              ),
              const MenuListScreen(),
              PesananMasukScreen(pesanan: list),
              LaporanScreen(pesanan: list),
              const PengaturanScreen(),
            ],
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_judul[_index]),
            backgroundColor: AppColors.dark,
            foregroundColor: Colors.white,
            actions: [
              if (_index == 0)
                IconButton(
                  tooltip: 'Ulasan pelanggan',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const UlasanAdminScreen()),
                  ),
                  icon: const Icon(Icons.star_rounded, color: AppColors.accent),
                ),
              if (_index == 1)
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PromoListScreen()),
                  ),
                  icon: const Icon(Icons.local_offer_outlined,
                      color: Colors.white, size: 18),
                  label: const Text('Promo',
                      style: TextStyle(color: Colors.white)),
                ),
            ],
          ),
          body: body,
          bottomNavigationBar: NavigationBarTheme(
            data: NavigationBarThemeData(
              labelTextStyle: const WidgetStatePropertyAll(
                TextStyle(fontSize: 11),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              indicatorColor: AppColors.light,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                const NavigationDestination(
                    icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
                const NavigationDestination(
                    icon: Icon(Icons.restaurant_menu), label: 'Menu'),
                NavigationDestination(
                  icon: Badge(
                    label: Text('$menunggu'),
                    isLabelVisible: menunggu > 0,
                    child: const Icon(Icons.notifications_outlined),
                  ),
                  label: 'Pesanan',
                ),
                const NavigationDestination(
                    icon: Icon(Icons.bar_chart), label: 'Laporan'),
                const NavigationDestination(
                    icon: Icon(Icons.settings_outlined), label: 'Pengaturan'),
              ],
            ),
          ),
        );
      },
    );
  }
}