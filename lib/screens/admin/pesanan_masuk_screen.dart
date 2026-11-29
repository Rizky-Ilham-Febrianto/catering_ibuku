import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/pesanan.dart';
import '../../services/bukti_service.dart';
import '../../services/order_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/phone_helper.dart';
import '../../widgets/filter_tanggal.dart';
import '../../widgets/status_badge.dart';

class PesananMasukScreen extends StatefulWidget {
  final List<Pesanan> pesanan;
  const PesananMasukScreen({super.key, required this.pesanan});

  @override
  State<PesananMasukScreen> createState() => _PesananMasukScreenState();
}

class _PesananMasukScreenState extends State<PesananMasukScreen> {
  String _filter = 'semua';
  String _preset = 'semua';
  DateTimeRange? _rentang;

  static const _filters = [
    'semua',
    'menunggu',
    'diproses',
    'diantar',
    'selesai',
    'dibatalkan',
  ];

  String _label(String f) => f == 'semua' ? 'Semua' : StatusBadge.label(f);

  void _buka(Pesanan p) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _DetailAdmin(pesanan: p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tanggalList = widget.pesanan
        .where((p) => lolosFilterTanggal(p.tanggalMasuk, _preset, _rentang))
        .toList();

    int hitung(String f) => f == 'semua'
        ? tanggalList.length
        : tanggalList.where((p) => p.status == f).length;

    final list = _filter == 'semua'
        ? tanggalList
        : tanggalList.where((p) => p.status == _filter).toList();

    return Column(
      children: [
        FilterTanggalBar(
          preset: _preset,
          rentang: _rentang,
          warnaAktif: AppColors.dark,
          onChanged: (pr, r) => setState(() {
            _preset = pr;
            _rentang = r;
          }),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _filters.map((f) {
              final aktif = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text('${_label(f)} (${hitung(f)})'),
                  selected: aktif,
                  showCheckmark: false,
                  selectedColor: f == 'semua'
                      ? AppColors.dark
                      : StatusBadge.warna(f),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: aktif ? Colors.white : AppColors.dark,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _filter = f),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada pesanan',
                    style: TextStyle(color: AppColors.muted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = list[i];
                    final menunggu = p.status == 'menunggu';
                    return Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: menunggu
                              ? const Color(0xFFD98A12)
                              : AppColors.light,
                          width: menunggu ? 1.5 : 1,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _buka(p),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${p.nomor} • ${p.namaPelanggan}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.dark,
                                      ),
                                    ),
                                  ),
                                  StatusBadge(status: p.status),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                p.ringkasan,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    const TextStyle(color: AppColors.muted),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.event,
                                      size: 14, color: AppColors.muted),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Antar: ${formatTanggal(p.tanggalAntar)}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted),
                                  ),
                                  const Spacer(),
                                  Text(
                                    formatRupiah(p.total),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _DetailAdmin extends StatelessWidget {
  final Pesanan pesanan;
  const _DetailAdmin({required this.pesanan});

  bool get _perluBukti =>
      pesanan.metodeBayar == 'Transfer Bank' || pesanan.metodeBayar == 'QRIS';

  Widget _info(String label, String isi) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            Text(isi, style: const TextStyle(color: AppColors.dark)),
          ],
        ),
      );

  Widget _baris(String kiri, String kanan, {bool tebal = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(kiri)),
            Text(
              kanan,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: tebal ? AppColors.primary : AppColors.dark,
              ),
            ),
          ],
        ),
      );

  Future<void> _ubah(BuildContext context, String status, String pesan) async {
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await OrderService().ubahStatus(pesanan.id, status);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(pesan)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal: $e')));
    }
  }

  Future<void> _tolak(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak pesanan?'),
        content: Text('Pesanan ${pesanan.nomor} akan dibatalkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Kembali'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, tolak',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ya == true && context.mounted) {
      await _ubah(context, 'dibatalkan', 'Pesanan ditolak');
    }
  }

  Future<void> _hubungiWa(BuildContext context) async {
    final p = pesanan;
    final messenger = ScaffoldMessenger.of(context);
    final pesan = 'Halo Kak ${p.namaPelanggan}, kami dari Catering Ibuku ya. '
        'Ini terkait pesanan ${p.nomor} (${p.ringkasan}) '
        'dengan total ${formatRupiah(p.total)}, '
        'untuk diantar pada ${formatTanggal(p.tanggalAntar)}.';
    try {
      final ok = await bukaWhatsApp(p.noHp, pesan);
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(content: Text('WhatsApp tidak dapat dibuka')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('WhatsApp tidak dapat dibuka')),
      );
    }
  }

  Widget _aksi(BuildContext context) {
    switch (pesanan.status) {
      case 'menunggu':
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _tolak(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  minimumSize: const Size(0, 48),
                ),
                child: const Text('Tolak'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green),
                onPressed: () =>
                    _ubah(context, 'diproses', 'Pesanan diterima'),
                child: const Text('Terima'),
              ),
            ),
          ],
        );
      case 'diproses':
        return ElevatedButton(
          onPressed: () => _ubah(context, 'diantar', 'Status: sedang diantar'),
          child: const Text('Tandai Diantar'),
        );
      case 'diantar':
        return ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.green),
          onPressed: () => _ubah(context, 'selesai', 'Pesanan selesai'),
          child: const Text('Tandai Selesai'),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = pesanan;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Text(
                'Pesanan ${p.nomor}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const Spacer(),
              StatusBadge(status: p.status),
            ],
          ),
          const SizedBox(height: 16),
          _info('Pelanggan', p.namaPelanggan),
          Row(
            children: [
              Expanded(child: _info('No. HP / WhatsApp', p.noHp)),
              IconButton(
                tooltip: 'Salin nomor',
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: p.noHp));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No. HP disalin')),
                  );
                },
              ),
            ],
          ),
          if (p.noHp.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: ElevatedButton.icon(
                onPressed: () => _hubungiWa(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25A244),
                  minimumSize: const Size(double.infinity, 46),
                ),
                icon: const Icon(Icons.chat, size: 20),
                label: const Text('Hubungi via WhatsApp'),
              ),
            ),
          _info('Dipesan pada', formatTanggal(p.tanggalMasuk)),
          _info('Tanggal antar', formatTanggal(p.tanggalAntar)),
          _info('Alamat', p.alamat),
          _info('Metode pembayaran', p.metodeBayar),
          if (p.catatan.isNotEmpty) _info('Catatan', p.catatan),
          if (_perluBukti) _BuktiBayar(orderId: p.id),
          const Divider(),
          ...p.items.map((i) =>
              _baris('${i.jumlah}x ${i.nama}', formatRupiah(i.subtotal))),
          const Divider(),
          _baris('Subtotal', formatRupiah(p.subtotal)),
          _baris('Ongkos kirim', formatRupiah(p.ongkir)),
          _baris('Total', formatRupiah(p.total), tebal: true),
          const SizedBox(height: 20),
          _aksi(context),
        ],
      ),
    );
  }
}

class _BuktiBayar extends StatefulWidget {
  final String orderId;
  const _BuktiBayar({required this.orderId});

  @override
  State<_BuktiBayar> createState() => _BuktiBayarState();
}

class _BuktiBayarState extends State<_BuktiBayar> {
  late final Future<String?> _future = BuktiService().ambil(widget.orderId);

  void _perbesar(String b64) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            InteractiveViewer(
              child: Image.memory(base64Decode(b64), fit: BoxFit.contain),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.pop(ctx),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bukti pembayaran',
              style: TextStyle(fontSize: 11, color: AppColors.muted)),
          const SizedBox(height: 6),
          FutureBuilder<String?>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snap.hasError) {
                return Text(
                  'Gagal memuat bukti: ${snap.error}',
                  style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                );
              }
              final b64 = snap.data;
              if (b64 == null || b64.isEmpty) {
                return const Text(
                  'Pelanggan belum mengunggah bukti pembayaran.',
                  style: TextStyle(color: AppColors.muted),
                );
              }
              return GestureDetector(
                onTap: () => _perbesar(b64),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.light),
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            base64Decode(b64),
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) =>
                                const Center(child: Text('Gambar rusak')),
                          ),
                        ),
                      ),
                      const Positioned(
                        right: 8,
                        bottom: 8,
                        child: Icon(Icons.zoom_in, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}