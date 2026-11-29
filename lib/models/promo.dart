class Promo {
  final String id;
  final String judul;
  final String menuId;
  final int hargaPromo;
  final List<int> hari; // 1 = Senin ... 7 = Minggu
  final bool aktif;

  const Promo({
    required this.id,
    required this.judul,
    required this.menuId,
    required this.hargaPromo,
    required this.hari,
    required this.aktif,
  });

  static const namaHariPanjang = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  bool get berlakuHariIni => aktif && hari.contains(DateTime.now().weekday);

  String get ringkasHari {
    final h = [...hari]..sort();
    if (h.length == 7) return 'Setiap hari';
    if (h.isEmpty) return 'Belum diatur';
    return h.map((d) => namaHariPanjang[d - 1]).join(', ');
  }

  Map<String, dynamic> toMap() => {
        'judul': judul,
        'menuId': menuId,
        'hargaPromo': hargaPromo,
        'hari': hari,
        'aktif': aktif,
      };

  factory Promo.fromMap(Map<String, dynamic> m, String id) => Promo(
        id: id,
        judul: m['judul'] ?? '',
        menuId: m['menuId'] ?? '',
        hargaPromo: (m['hargaPromo'] ?? 0).toInt(),
        hari: ((m['hari'] ?? []) as List).map((e) => (e as num).toInt()).toList(),
        aktif: m['aktif'] ?? true,
      );
}