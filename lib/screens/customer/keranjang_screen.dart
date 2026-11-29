import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/menu_image.dart';
import 'checkout_screen.dart';

class KeranjangScreen extends StatelessWidget {
  final AppUser user;
  final VoidCallback onPesananDibuat;
  final VoidCallback onPilihMenu;
  const KeranjangScreen({
    super.key,
    required this.user,
    required this.onPesananDibuat,
    required this.onPilihMenu,
  });

  @override
  Widget build(BuildContext context) {
    final kosong = context.watch<CartProvider>().kosong;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: kosong
          ? _KeranjangKosong(
              key: const ValueKey('kosong'),
              onPilihMenu: onPilihMenu,
            )
          : _IsiKeranjang(
              key: const ValueKey('isi'),
              user: user,
              onPesananDibuat: onPesananDibuat,
              onPilihMenu: onPilihMenu,
            ),
    );
  }
}

class _KeranjangKosong extends StatefulWidget {
  final VoidCallback onPilihMenu;
  const _KeranjangKosong({super.key, required this.onPilihMenu});

  @override
  State<_KeranjangKosong> createState() => _KeranjangKosongState();
}

class _KeranjangKosongState extends State<_KeranjangKosong>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  late final Animation<double> _t =
      CurvedAnimation(parent: _c, curve: Curves.easeInOut);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 140,
              height: 130,
              child: AnimatedBuilder(
                animation: _t,
                builder: (_, __) {
                  final v = _t.value;
                  return Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        width: 90 - 34 * v,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.dark.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 10 + 24 * v,
                        child: Center(
                          child: Transform.rotate(
                            angle: (v - 0.5) * 0.18,
                            child: const Text(
                              '🍲',
                              style: TextStyle(fontSize: 76),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Keranjangmu masih kosong',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Yuk pilih masakan Ibu dan buat pesananmu!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 220,
              child: ElevatedButton.icon(
                onPressed: widget.onPilihMenu,
                icon: const Icon(Icons.add),
                label: const Text('Pilih Menu'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IsiKeranjang extends StatelessWidget {
  final AppUser user;
  final VoidCallback onPesananDibuat;
  final VoidCallback onPilihMenu;
  const _IsiKeranjang({
    super.key,
    required this.user,
    required this.onPesananDibuat,
    required this.onPilihMenu,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cart.items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final item = cart.items[i];
              final m = item.makanan;
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.light),
                ),
                child: Row(
                  children: [
                    MenuImage(foto: m.foto, width: 64, height: 64),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  m.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.dark,
                                  ),
                                ),
                              ),
                              if (item.promo) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.green,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'PROMO',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: item.jumlah > m.minPorsi
                                    ? () => cart.ubahJumlah(
                                        item.key, item.jumlah - 1)
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                                color: AppColors.primary,
                              ),
                              Text(
                                '${item.jumlah}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () =>
                                    cart.ubahJumlah(item.key, item.jumlah + 1),
                                icon: const Icon(Icons.add_circle_outline),
                                color: AppColors.primary,
                              ),
                              const Spacer(),
                              Text(
                                'Min. ${m.minPorsi}',
                                style: const TextStyle(
                                    fontSize: 11, color: AppColors.muted),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => cart.hapus(item.key),
                      icon: const Icon(Icons.delete_outline),
                      color: Colors.red.shade700,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: AppColors.light)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text('Subtotal',
                      style: TextStyle(color: AppColors.muted)),
                  const Spacer(),
                  Text(
                    formatRupiah(cart.totalHarga),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onPilihMenu,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Tambah Menu'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final berhasil = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(
                            builder: (_) => CheckoutScreen(user: user),
                          ),
                        );
                        if (berhasil == true) onPesananDibuat();
                      },
                      child: const Text('Checkout'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}