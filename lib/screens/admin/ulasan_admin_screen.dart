import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/ulasan.dart';
import '../../services/review_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/bintang.dart';

class UlasanAdminScreen extends StatefulWidget {
  const UlasanAdminScreen({super.key});

  @override
  State<UlasanAdminScreen> createState() => _UlasanAdminScreenState();
}

class _UlasanAdminScreenState extends State<UlasanAdminScreen> {
  final Stream<List<Ulasan>> _stream = ReviewService().semua();

  Future<void> _hapus(Ulasan u) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus ulasan?'),
        content: Text('Ulasan dari ${u.namaPelanggan} akan dihapus permanen.'),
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
    if (ya == true) await ReviewService().hapus(u.id);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM yyyy', 'id_ID');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ulasan Pelanggan'),
        backgroundColor: AppColors.dark,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Ulasan>>(
        stream: _stream,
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
                  'Belum ada ulasan.\nUlasan muncul setelah pelanggan menilai pesanan yang selesai.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.light),
                ),
                child: Row(
                  children: [
                    Text(
                      rataRataRating(list).toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BintangTampil(nilai: rataRataRating(list), ukuran: 20),
                        Text(
                          'dari ${list.length} ulasan',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ...list.map(
                (u) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.light),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              u.menuNama,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.dark,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Hapus ulasan',
                            onPressed: () => _hapus(u),
                            icon: Icon(Icons.delete_outline,
                                color: Colors.red.shade700, size: 20),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          BintangTampil(nilai: u.rating.toDouble()),
                          const SizedBox(width: 8),
                          Text(
                            u.createdAt == null ? '' : fmt.format(u.createdAt!),
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        u.komentar.isEmpty ? 'Tanpa komentar' : u.komentar,
                        style: TextStyle(
                          color: u.komentar.isEmpty
                              ? AppColors.muted
                              : AppColors.dark,
                          fontStyle: u.komentar.isEmpty
                              ? FontStyle.italic
                              : FontStyle.normal,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'oleh ${u.namaPelanggan}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}