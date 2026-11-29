import 'package:flutter/material.dart';
import '../../models/pesanan.dart';
import '../../services/review_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bintang.dart';

class UlasanFormScreen extends StatefulWidget {
  final Pesanan pesanan;
  const UlasanFormScreen({super.key, required this.pesanan});

  @override
  State<UlasanFormScreen> createState() => _UlasanFormScreenState();
}

class _UlasanFormScreenState extends State<UlasanFormScreen> {
  static const _label = [
    'Ketuk bintang untuk menilai',
    'Kurang',
    'Cukup',
    'Enak',
    'Sangat enak',
    'Luar biasa!',
  ];

  late final List<ItemPesanan> _items;
  final Map<String, int> _rating = {};
  final Map<String, TextEditingController> _komentar = {};
  bool _memuat = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Menu yang sama (misalnya harga normal dan promo) dinilai sekali saja
    final unik = <String, ItemPesanan>{};
    for (final i in widget.pesanan.items) {
      unik.putIfAbsent(i.menuId, () => i);
    }
    _items = unik.values.toList();
    for (final i in _items) {
      _rating[i.menuId] = 0;
      _komentar[i.menuId] = TextEditingController();
    }
    _muat();
  }

  Future<void> _muat() async {
    try {
      final lama = await ReviewService().ulasanPesanan(widget.pesanan.id);
      for (final u in lama) {
        if (_rating.containsKey(u.menuId)) {
          _rating[u.menuId] = u.rating;
          _komentar[u.menuId]!.text = u.komentar;
        }
      }
    } catch (_) {
      // Jika gagal dimuat, form tetap bisa dipakai dari kosong
    }
    if (mounted) setState(() => _memuat = false);
  }

  @override
  void dispose() {
    for (final c in _komentar.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    final diisi =
        _items.where((i) => (_rating[i.menuId] ?? 0) > 0).toList();
    final messenger = ScaffoldMessenger.of(context);
    if (diisi.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Beri bintang untuk minimal satu menu')),
      );
      return;
    }
    final nav = Navigator.of(context);
    setState(() => _loading = true);
    try {
      final service = ReviewService();
      for (final i in diisi) {
        await service.kirim(
          pesanan: widget.pesanan,
          item: i,
          rating: _rating[i.menuId]!,
          komentar: _komentar[i.menuId]!.text.trim(),
        );
      }
      nav.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Terima kasih atas ulasannya! ⭐')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Ulasan ${widget.pesanan.nomor}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Text(
                    'Bagaimana masakan Ibu? Penilaianmu membantu pelanggan lain memilih.',
                    style: TextStyle(color: AppColors.muted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  ..._items.map((i) {
                    final nilai = _rating[i.menuId] ?? 0;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.light),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i.nama,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          BintangInput(
                            nilai: nilai,
                            onChanged: (v) =>
                                setState(() => _rating[i.menuId] = v),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _label[nilai],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight:
                                  nilai > 0 ? FontWeight.bold : FontWeight.normal,
                              color: nilai > 0
                                  ? AppColors.primary
                                  : AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _komentar[i.menuId],
                            maxLines: 3,
                            maxLength: 200,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              hintText: 'Tulis komentar (opsional)',
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 6),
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
                        : const Text('Kirim Ulasan'),
                  ),
                ],
              ),
            ),
    );
  }
}