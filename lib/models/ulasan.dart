import 'package:cloud_firestore/cloud_firestore.dart';

class Ulasan {
  final String id;
  final String orderId;
  final String menuId;
  final String menuNama;
  final String userId;
  final String namaPelanggan;
  final int rating;
  final String komentar;
  final DateTime? createdAt;

  const Ulasan({
    required this.id,
    required this.orderId,
    required this.menuId,
    required this.menuNama,
    required this.userId,
    required this.namaPelanggan,
    required this.rating,
    required this.komentar,
    required this.createdAt,
  });

  factory Ulasan.fromMap(Map<String, dynamic> m, String id) => Ulasan(
        id: id,
        orderId: m['orderId'] ?? '',
        menuId: m['menuId'] ?? '',
        menuNama: m['menuNama'] ?? '',
        userId: m['userId'] ?? '',
        namaPelanggan: m['namaPelanggan'] ?? '',
        rating: (m['rating'] ?? 0).toInt(),
        komentar: m['komentar'] ?? '',
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );
}

double rataRataRating(List<Ulasan> list) => list.isEmpty
    ? 0
    : list.fold<int>(0, (s, u) => s + u.rating) / list.length;