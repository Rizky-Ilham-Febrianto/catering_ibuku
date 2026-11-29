import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/pesanan.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';

class LaporanScreen extends StatefulWidget {
  final List<Pesanan> pesanan;
  const LaporanScreen({super.key, required this.pesanan});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  int _hari = 7;

  Widget _judul(String teks) => Text(
        teks,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppColors.dark,
        ),
      );

  Widget _tileHari(DateTime d, List<Pesanan> list) {
    final now = DateTime.now();
    final hariIni = sameDay(d, now);
    final omzet = list
        .where((p) => p.status == 'selesai')
        .fold<int>(0, (s, p) => s + p.total);
    final namaHari = DateFormat('EEEE, d MMM', 'id_ID').format(d);
    final urut = [...list]
      ..sort((a, b) => b.tanggalMasuk.compareTo(a.tanggalMasuk));
    final jam = DateFormat('HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.light),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey('hari-${d.toIso8601String()}'),
          initiallyExpanded: hariIni,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(
            hariIni ? 'Hari ini • $namaHari' : namaHari,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.dark,
            ),
          ),
          subtitle: Text(
            '${list.length} pesanan',
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          trailing: Text(
            formatRupiah(omzet),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: omzet > 0 ? AppColors.green : AppColors.muted,
            ),
          ),
          children: urut
              .map(
                (p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          jam.format(p.tanggalMasuk),
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.nomor} • ${p.namaPelanggan}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: AppColors.dark,
                              ),
                            ),
                            Text(
                              p.ringkasan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatRupiah(p.total),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppColors.dark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          StatusBadge(status: p.status),
                        ],
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final mulai = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: _hari - 1));

    final periode = widget.pesanan
        .where((p) => !p.tanggalMasuk.isBefore(mulai))
        .toList();
    final selesai = periode.where((p) => p.status == 'selesai').toList();

    final omzet = selesai.fold<int>(0, (s, p) => s + p.total);
    final jumlah = selesai.length;
    final rata = jumlah == 0 ? 0 : omzet ~/ jumlah;

    // Pendapatan per hari (untuk grafik)
    final tanggalList =
        List.generate(_hari, (i) => mulai.add(Duration(days: i)));
    final omzetHari = tanggalList
        .map((d) => selesai
            .where((p) => sameDay(p.tanggalMasuk, d))
            .fold<int>(0, (s, p) => s + p.total))
        .toList();
    final maks = omzetHari.fold<int>(0, (a, b) => b > a ? b : a);

    // Menu terlaris
    final porsi = <String, int>{};
    for (final p in selesai) {
      for (final i in p.items) {
        porsi[i.nama] = (porsi[i.nama] ?? 0) + i.jumlah;
      }
    }
    final terlaris = porsi.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final teratas = terlaris.take(5).toList();
    final maksPorsi = teratas.isEmpty ? 1 : teratas.first.value;

    // Rincian per hari (semua status, hanya hari yang ada pesanan)
    final perHari = <DateTime, List<Pesanan>>{};
    for (final p in periode) {
      final t = p.tanggalMasuk;
      perHari.putIfAbsent(DateTime(t.year, t.month, t.day), () => []).add(p);
    }
    final hariUrut = perHari.keys.toList()..sort((a, b) => b.compareTo(a));

    final fmt = DateFormat('d MMM', 'id_ID');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [7, 30].map((h) {
            final aktif = _hari == h;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('$h Hari'),
                selected: aktif,
                showCheckmark: false,
                selectedColor: AppColors.dark,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: aktif ? Colors.white : AppColors.dark,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _hari = h),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                ikon: Icons.payments_outlined,
                nilai: formatRupiah(omzet),
                label: 'Total pendapatan',
                warna: AppColors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(
                ikon: Icons.check_circle_outline,
                nilai: '$jumlah',
                label: 'Pesanan selesai',
                warna: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StatCard(
          ikon: Icons.trending_up,
          nilai: formatRupiah(rata),
          label: 'Rata-rata per pesanan',
          warna: const Color(0xFF3D85C6),
        ),
        const SizedBox(height: 20),
        _judul('Pendapatan per Hari'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.light),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 130,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_hari, (i) {
                    final v = omzetHari[i];
                    final tinggi = maks == 0 ? 4.0 : 4 + (v / maks) * 100;
                    final tertinggi = v > 0 && v == maks;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: _hari == 7 ? 4 : 1),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: tinggi,
                              decoration: BoxDecoration(
                                color: tertinggi
                                    ? AppColors.primary
                                    : AppColors.accent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            if (_hari == 7) ...[
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('E', 'id_ID')
                                    .format(tanggalList[i]),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(fmt.format(tanggalList.first),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
                  Text(fmt.format(tanggalList.last),
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _judul('Menu Terlaris'),
        const SizedBox(height: 10),
        if (teratas.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'Belum ada pesanan selesai pada periode ini.\n'
                'Tandai pesanan sebagai "Selesai" agar masuk laporan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.light),
            ),
            child: Column(
              children: List.generate(teratas.length, (i) {
                final e = teratas[i];
                return Padding(
                  padding: EdgeInsets.only(
                      bottom: i == teratas.length - 1 ? 0 : 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${i + 1}. ${e.key}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.dark,
                              ),
                            ),
                          ),
                          Text(
                            '${e.value} porsi',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: e.value / maksPorsi,
                          minHeight: 8,
                          backgroundColor: AppColors.light,
                          color: i == 0 ? AppColors.primary : AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        const SizedBox(height: 20),
        _judul('Rincian per Hari'),
        const SizedBox(height: 2),
        const Text(
          'Angka hijau = pendapatan dari pesanan Selesai. Ketuk untuk melihat pesanan hari itu.',
          style: TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: 10),
        if (hariUrut.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'Belum ada pesanan pada periode ini.',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          )
        else
          ...hariUrut.map((d) => _tileHari(d, perHari[d]!)),
      ],
    );
  }
}