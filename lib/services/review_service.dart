import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pesanan.dart';
import '../models/ulasan.dart';

class ReviewService {
  final _col = FirebaseFirestore.instance.collection('reviews');

  // Diurutkan di aplikasi supaya tidak perlu membuat index Firestore
  List<Ulasan> _urut(QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map((d) => Ulasan.fromMap(d.data(), d.id)).toList();
    list.sort((a, b) => (b.createdAt ?? DateTime.now())
        .compareTo(a.createdAt ?? DateTime.now()));
    return list;
  }

  Stream<List<Ulasan>> ulasanMenu(String menuId) =>
      _col.where('menuId', isEqualTo: menuId).snapshots().map(_urut);

  Stream<List<Ulasan>> semua() => _col.snapshots().map(_urut);

  Future<List<Ulasan>> ulasanPesanan(String orderId) async {
    final s = await _col.where('orderId', isEqualTo: orderId).get();
    return _urut(s);
  }

  Future<void> kirim({
    required Pesanan pesanan,
    required ItemPesanan item,
    required int rating,
    required String komentar,
  }) {
    return _col.doc('${pesanan.id}_${item.menuId}').set({
      'orderId': pesanan.id,
      'menuId': item.menuId,
      'menuNama': item.nama,
      'userId': pesanan.userId,
      'namaPelanggan': pesanan.namaPelanggan,
      'rating': rating,
      'komentar': komentar,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> hapus(String id) => _col.doc(id).delete();
}