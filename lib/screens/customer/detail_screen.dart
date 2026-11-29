import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/makanan.dart';
import '../../providers/cart_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/menu_image.dart';
import '../../widgets/ulasan_menu_section.dart';

class DetailScreen extends StatefulWidget {
  final Makanan makanan;
  final int? promoHarga; // diisi jika dibuka dari banner promo
  const DetailScreen({super.key, required this.makanan, this.promoHarga});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late int _jumlah;

  bool get _promo => widget.promoHarga != null;
  int get _harga => widget.promoHarga ?? widget.makanan.harga;

  @override
  void initState() {
    super.initState();
    _jumlah = widget.makanan.minPorsi;
  }

  void _tambahKeranjang() {
    final messenger = ScaffoldMessenger.of(context);
    final m = widget.makanan;
    final item = _promo
        ? Makanan(
            id: m.id,
            nama: m.nama,
            harga: widget.promoHarga!,
            deskripsi: m.deskripsi,
            kategori: m.kategori,
            foto: m.foto,
            minPorsi: m.minPorsi,
            tersedia: m.tersedia,
          )
        : m;
    context.read<CartProvider>().tambah(item, _jumlah, promo: _promo);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      SnackBar(content: Text('$_jumlah porsi ${m.nama} masuk keranjang')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.makanan;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Makanan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MenuImage(
              foto: m.foto,
              width: double.infinity,
              height: 240,
              radius: 0,
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          m.nama,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (_promo)
                            Text(
                              formatRupiah(m.harga),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          Text(
                            formatRupiah(_harga),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (_promo)
                        const Chip(
                          label: Text('PROMO SPESIAL',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11)),
                          backgroundColor: AppColors.green,
                          side: BorderSide.none,
                        ),
                      Chip(
                        label: Text(m.kategori),
                        backgroundColor: AppColors.light,
                        side: BorderSide.none,
                      ),
                      Chip(
                        label: Text('Min. ${m.minPorsi} porsi'),
                        backgroundColor: AppColors.light,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.dark),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    m.deskripsi.isEmpty
                        ? 'Masakan rumahan buatan Ibu.'
                        : m.deskripsi,
                    style: const TextStyle(color: AppColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Jumlah porsi',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppColors.dark),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.light,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: _jumlah > m.minPorsi
                              ? () => setState(() => _jumlah--)
                              : null,
                          icon: const Icon(Icons.remove_circle),
                          color: AppColors.primary,
                        ),
                        SizedBox(
                          width: 48,
                          child: Text(
                            '$_jumlah',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _jumlah++),
                          icon: const Icon(Icons.add_circle),
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  UlasanMenuSection(menuId: m.id),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Total',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  Text(
                    formatRupiah(_harga * _jumlah),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: ElevatedButton(
                  onPressed: m.tersedia ? _tambahKeranjang : null,
                  child: Text(
                      m.tersedia ? 'Tambah ke Keranjang' : 'Sedang Habis'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}