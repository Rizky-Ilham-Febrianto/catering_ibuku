import 'package:flutter/foundation.dart';
import '../models/makanan.dart';

class CartItem {
  final Makanan makanan;
  final bool promo;
  int jumlah;

  CartItem({required this.makanan, required this.jumlah, this.promo = false});

  String get key => '${makanan.id}|${makanan.harga}';
  int get subtotal => makanan.harga * jumlah;
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  int get totalItem => _items.values.fold(0, (s, i) => s + i.jumlah);
  int get totalHarga => _items.values.fold(0, (s, i) => s + i.subtotal);
  bool get kosong => _items.isEmpty;

  void tambah(Makanan m, int jumlah, {bool promo = false}) {
    final key = '${m.id}|${m.harga}';
    if (_items.containsKey(key)) {
      _items[key]!.jumlah += jumlah;
    } else {
      _items[key] = CartItem(makanan: m, jumlah: jumlah, promo: promo);
    }
    notifyListeners();
  }

  void ubahJumlah(String key, int jumlah) {
    if (_items.containsKey(key) && jumlah > 0) {
      _items[key]!.jumlah = jumlah;
      notifyListeners();
    }
  }

  void hapus(String key) {
    _items.remove(key);
    notifyListeners();
  }

  void kosongkan() {
    _items.clear();
    notifyListeners();
  }
}