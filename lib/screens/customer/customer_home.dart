import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/bounce_on_change.dart';
import 'beranda_screen.dart';
import 'keranjang_screen.dart';
import 'menu_screen.dart';
import 'pesanan_screen.dart';
import 'profil_screen.dart';

class CustomerHome extends StatefulWidget {
  final AppUser user;
  const CustomerHome({super.key, required this.user});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  int _index = 0;
  static const _judul = [
    'Catering Ibuku',
    'Daftar Menu',
    'Keranjang',
    'Pesanan Saya',
    'Profil',
  ];

  Widget _bilahKeranjang(CartProvider cart) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: Material(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _index = 2),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${cart.items.length} menu • ${cart.totalItem} porsi',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                Text(
                  formatRupiah(cart.totalHarga),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final tampilBilah = !cart.kosong && (_index == 0 || _index == 1);

    final halaman = [
      BerandaScreen(
        user: widget.user,
        onLihatMenu: () => setState(() => _index = 1),
      ),
      const MenuScreen(),
      KeranjangScreen(
        user: widget.user,
        onPesananDibuat: () => setState(() => _index = 3),
        onPilihMenu: () => setState(() => _index = 1),
      ),
      PesananScreen(user: widget.user),
      ProfilScreen(user: widget.user),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_judul[_index]),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(child: IndexedStack(index: _index, children: halaman)),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: tampilBilah
                ? _bilahKeranjang(cart)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        indicatorColor: AppColors.light,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
              icon: Icon(Icons.home_outlined), label: 'Beranda'),
          const NavigationDestination(
              icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(
            icon: BounceOnChange(
              value: cart.totalItem,
              child: Badge(
                label: Text('${cart.totalItem}'),
                isLabelVisible: cart.totalItem > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
            label: 'Keranjang',
          ),
          const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), label: 'Pesanan'),
          const NavigationDestination(
              icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}