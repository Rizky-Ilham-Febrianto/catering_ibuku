import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/promo.dart';

class PromoService {
  final _col = FirebaseFirestore.instance.collection('promos');

  Stream<List<Promo>> semua() => _col.snapshots().map(
        (s) => s.docs.map((d) => Promo.fromMap(d.data(), d.id)).toList(),
      );

  Future<void> tambah(Promo p) =>
      _col.add({...p.toMap(), 'createdAt': FieldValue.serverTimestamp()});

  Future<void> ubah(Promo p) => _col.doc(p.id).update(p.toMap());

  Future<void> hapus(String id) => _col.doc(id).delete();

  Future<void> setAktif(String id, bool nilai) =>
      _col.doc(id).update({'aktif': nilai});
}