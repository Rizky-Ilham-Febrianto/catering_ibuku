import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_colors.dart';

bool lolosFilterTanggal(DateTime tgl, String preset, DateTimeRange? rentang) {
  final now = DateTime.now();
  final hariIni = DateTime(now.year, now.month, now.day);
  final d = DateTime(tgl.year, tgl.month, tgl.day);
  switch (preset) {
    case 'hari':
      return d == hariIni;
    case '7':
      return !d.isBefore(hariIni.subtract(const Duration(days: 6)));
    case '30':
      return !d.isBefore(hariIni.subtract(const Duration(days: 29)));
    case 'pilih':
      if (rentang == null) return true;
      final a = DateTime(rentang.start.year, rentang.start.month, rentang.start.day);
      final b = DateTime(rentang.end.year, rentang.end.month, rentang.end.day);
      return !d.isBefore(a) && !d.isAfter(b);
    default:
      return true;
  }
}

class FilterTanggalBar extends StatelessWidget {
  final String preset; // semua, hari, 7, 30, pilih
  final DateTimeRange? rentang;
  final Color warnaAktif;
  final void Function(String preset, DateTimeRange? rentang) onChanged;

  const FilterTanggalBar({
    super.key,
    required this.preset,
    required this.rentang,
    required this.onChanged,
    this.warnaAktif = AppColors.primary,
  });

  Future<void> _pilihRentang(BuildContext context) async {
    final now = DateTime.now();
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: rentang,
    );
    if (r != null) onChanged('pilih', r);
  }

  Widget _chip(String kode, String label) {
    final aktif = preset == kode;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: aktif,
        showCheckmark: false,
        selectedColor: warnaAktif,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: aktif ? Colors.white : AppColors.dark,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        onSelected: (_) => onChanged(kode, null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM', 'id_ID');
    final aktifPilih = preset == 'pilih';
    final labelPilih = aktifPilih && rentang != null
        ? '${fmt.format(rentang!.start)} - ${fmt.format(rentang!.end)}'
        : 'Pilih Tanggal';

    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          _chip('semua', 'Semua'),
          _chip('hari', 'Hari Ini'),
          _chip('7', '7 Hari'),
          _chip('30', '30 Hari'),
          ChoiceChip(
            avatar: Icon(
              Icons.date_range,
              size: 16,
              color: aktifPilih ? Colors.white : AppColors.dark,
            ),
            label: Text(labelPilih),
            selected: aktifPilih,
            showCheckmark: false,
            selectedColor: warnaAktif,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: aktifPilih ? Colors.white : AppColors.dark,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            onSelected: (_) => _pilihRentang(context),
          ),
        ],
      ),
    );
  }
}