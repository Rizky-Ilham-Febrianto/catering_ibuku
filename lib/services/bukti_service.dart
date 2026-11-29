import 'package:cloud_firestore/cloud_firestore.dart';

class BuktiService {
  Future<String?> ambil(String orderId) async {
    final d = await FirebaseFirestore.instance
        .collection('bukti')
        .doc(orderId)
        .get();
    if (!d.exists) return null;
    return d.data()?['foto'] as String?;
  }
}