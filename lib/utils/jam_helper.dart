import '../models/pengaturan.dart';

int _menit(String s) {
  final p = s.split(':');
  return (int.tryParse(p[0]) ?? 0) * 60 +
      (int.tryParse(p.length > 1 ? p[1] : '0') ?? 0);
}

bool sedangBuka(Pengaturan p, DateTime now) {
  if (!p.hariBuka.contains(now.weekday)) return false;
  final buka = _menit(p.jamBuka);
  final tutup = _menit(p.jamTutup);
  final sekarang = now.hour * 60 + now.minute;
  if (tutup > buka) return sekarang >= buka && sekarang < tutup;
  return sekarang >= buka || sekarang < tutup;
}