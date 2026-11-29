import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ulasan.dart';
import '../services/review_service.dart';
import '../utils/app_colors.dart';
import 'bintang.dart';

class UlasanMenuSection extends StatefulWidget {
  final String menuId;
  const UlasanMenuSection({super.key, required this.menuId});

  @override
  State<UlasanMenuSection> createState() => _UlasanMenuSectionState();
}

class _UlasanMenuSectionState extends State<UlasanMenuSection> {
  late final Stream<List<Ulasan>> _stream =
      ReviewService().ulasanMenu(widget.menuId);
  bool _semua = false;

  String _namaDepan(String n) {
    final p = n.trim().split(' ');
    return p.first.isEmpty ? 'Pelanggan' : p.first;
  }

  Widget _kartu(Ulasan u) {
    final fmt = DateFormat('d MMM yyyy', 'id_ID');
    final inisial = _namaDepan(u.namaPelanggan)[0].toUpperCase();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.light),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.light,
            child: Text(
              inisial,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _namaDepan(u.namaPelanggan),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.dark,
                        ),
                      ),
                    ),
                    if (u.createdAt != null)
                      Text(
                        fmt.format(u.createdAt!),
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted),
                      ),
                  ],
                ),
                BintangTampil(nilai: u.rating.toDouble(), ukuran: 15),
                if (u.komentar.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    u.komentar,
                    style: const TextStyle(color: AppColors.dark, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Ulasan>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Text(
            'Ulasan tidak dapat dimuat',
            style: TextStyle(color: AppColors.muted, fontSize: 12),
          );
        }
        if (!snap.hasData) return const SizedBox.shrink();

        final list = snap.data!;
        final tampil = _semua ? list : list.take(3).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Ulasan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.dark,
                  ),
                ),
                const Spacer(),
                if (list.isNotEmpty) ...[
                  const Icon(Icons.star_rounded,
                      color: AppColors.accent, size: 20),
                  const SizedBox(width: 2),
                  Text(
                    rataRataRating(list).toStringAsFixed(1),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  Text(
                    ' (${list.length} ulasan)',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            if (list.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.light),
                ),
                child: const Text(
                  'Belum ada ulasan. Ulasan bisa ditulis setelah pesanan selesai.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              )
            else ...[
              ...tampil.map(_kartu),
              if (list.length > 3)
                Center(
                  child: TextButton(
                    onPressed: () => setState(() => _semua = !_semua),
                    child: Text(_semua
                        ? 'Tampilkan lebih sedikit'
                        : 'Lihat semua ulasan (${list.length})'),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}