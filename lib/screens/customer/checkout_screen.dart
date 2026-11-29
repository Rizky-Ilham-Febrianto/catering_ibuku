import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../models/pengaturan.dart';
import '../../providers/cart_provider.dart';
import '../../services/order_service.dart';
import '../../services/settings_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../utils/image_helper.dart';

class CheckoutScreen extends StatefulWidget {
  final AppUser user;
  const CheckoutScreen({super.key, required this.user});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _alamatC;
  final _catatanC = TextEditingController();
  DateTime? _tanggal;
  String _metode = 'Bayar di Tempat';
  Pengaturan? _p;
  String? _bukti;
  bool _loading = false;

  static const _metodeList = ['Transfer Bank', 'QRIS', 'Bayar di Tempat'];

  bool get _perluBukti => _metode == 'Transfer Bank' || _metode == 'QRIS';

  @override
  void initState() {
    super.initState();
    _alamatC = TextEditingController(text: widget.user.alamat);
    _muatPengaturan();
  }

  Future<void> _muatPengaturan() async {
    try {
      final p = await SettingsService().ambil();
      if (!mounted) return;
      setState(() {
        _p = p;
        if (p.noRekening.isNotEmpty) {
          _metode = 'Transfer Bank';
        } else if (p.qris.isNotEmpty) {
          _metode = 'QRIS';
        }
      });
    } catch (_) {
      // Jika gagal dimuat, hanya "Bayar di Tempat" yang tersedia
    }
  }

  bool _tersedia(String m) {
    final p = _p;
    if (p == null) return m == 'Bayar di Tempat';
    if (m == 'Transfer Bank') return p.noRekening.isNotEmpty;
    if (m == 'QRIS') return p.qris.isNotEmpty;
    return true;
  }

  @override
  void dispose() {
    _alamatC.dispose();
    _catatanC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final besok = DateTime.now().add(const Duration(days: 1));
    final tgl = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? besok,
      firstDate: DateTime(besok.year, besok.month, besok.day),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (tgl == null || !mounted) return;
    final jam = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 12, minute: 0),
    );
    if (jam == null) return;
    setState(() {
      _tanggal = DateTime(tgl.year, tgl.month, tgl.day, jam.hour, jam.minute);
    });
  }

  Future<void> _pilihBukti() async {
    final g = await pilihGambarBase64(
      context,
      maxWidth: 800,
      quality: 70,
      batas: 700000,
    );
    if (g != null) setState(() => _bukti = g);
  }

  Future<void> _pesan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal dan jam antar dulu')),
      );
      return;
    }
    if (_perluBukti && _bukti == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unggah bukti pembayaran dulu')),
      );
      return;
    }
    final cart = context.read<CartProvider>();
    if (cart.kosong) return;

    setState(() => _loading = true);
    try {
      await OrderService().buat(
        user: widget.user,
        items: cart.items,
        alamat: _alamatC.text.trim(),
        tanggalAntar: _tanggal!,
        catatan: _catatanC.text.trim(),
        metodeBayar: _metode,
        bukti: _perluBukti ? _bukti : null,
      );
      cart.kosongkan();
      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dibuat 🎉')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat pesanan: $e')),
      );
    }
  }

  Widget _judul(String teks) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(
          teks,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: AppColors.dark,
          ),
        ),
      );

  Widget _baris(String kiri, String kanan, {bool tebal = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(
                kiri,
                style: TextStyle(
                  color: tebal ? AppColors.dark : AppColors.muted,
                  fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            Text(
              kanan,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: tebal ? 17 : 14,
                color: tebal ? AppColors.primary : AppColors.dark,
              ),
            ),
          ],
        ),
      );

  Widget _kotak({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.light),
        ),
        child: child,
      );

  Widget _panelBayar(int total) {
    final p = _p;
    if (_metode == 'Bayar di Tempat' || p == null) {
      return const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
          'Pembayaran dilakukan saat pesanan diterima.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      );
    }

    if (_metode == 'Transfer Bank') {
      return _kotak(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Transfer ke rekening',
                style: TextStyle(fontSize: 11, color: AppColors.muted)),
            Text(
              p.namaBank.isEmpty ? 'Bank' : p.namaBank,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: AppColors.dark),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.noRekening,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: p.noRekening));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nomor rekening disalin')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Salin'),
                ),
              ],
            ),
            if (p.atasNama.isNotEmpty)
              Text('a.n. ${p.atasNama}',
                  style: const TextStyle(color: AppColors.dark)),
            const Divider(height: 20),
            Text(
              'Jumlah transfer: ${formatRupiah(total)}',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: AppColors.dark),
            ),
          ],
        ),
      );
    }

    // QRIS
    return _kotak(
      child: Column(
        children: [
          const Text('Scan QRIS berikut',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.light),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(
                base64Decode(p.qris),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Center(child: Text('QRIS tidak dapat dimuat')),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Bayar sesuai total: ${formatRupiah(total)}',
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.dark),
          ),
        ],
      ),
    );
  }

  Widget _bagianBukti() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judul('Bukti pembayaran'),
        GestureDetector(
          onTap: _pilihBukti,
          child: Container(
            width: double.infinity,
            height: _bukti == null ? 110 : 230,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _bukti == null ? AppColors.accent : AppColors.light,
                width: 1.5,
              ),
            ),
            child: _bukti == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.upload_file,
                          size: 34, color: AppColors.primary),
                      SizedBox(height: 4),
                      Text('Ketuk untuk unggah bukti pembayaran'),
                      Text('Wajib diisi',
                          style: TextStyle(
                              fontSize: 11, color: AppColors.muted)),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      base64Decode(_bukti!),
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Text('Gambar rusak')),
                    ),
                  ),
          ),
        ),
        if (_bukti != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _pilihBukti,
                icon: const Icon(Icons.swap_horiz),
                label: const Text('Ganti'),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _bukti = null),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final subtotal = cart.totalHarga;
    const ongkir = OrderService.ongkir;
    final total = subtotal + ongkir;
    final adaYangMati = _p != null && _metodeList.any((m) => !_tersedia(m));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _judul('Alamat pengantaran'),
                TextFormField(
                  controller: _alamatC,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Alamat lengkap (jalan, nomor, patokan)',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Isi alamat dengan lengkap'
                      : null,
                ),
                _judul('Tanggal dan jam antar'),
                InkWell(
                  onTap: _pilihTanggal,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                    child: Text(
                      _tanggal == null
                          ? 'Pilih tanggal dan jam'
                          : formatTanggal(_tanggal!),
                      style: TextStyle(
                        color:
                            _tanggal == null ? AppColors.muted : AppColors.dark,
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    'Pemesanan minimal H-1 (besok).',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
                _judul('Catatan (opsional)'),
                TextFormField(
                  controller: _catatanC,
                  maxLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Misalnya: sambal dipisah, tanpa pedas',
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                ),
                _judul('Metode pembayaran'),
                Wrap(
                  spacing: 8,
                  children: _metodeList.map((m) {
                    final aktif = _metode == m;
                    final bisa = _tersedia(m);
                    return ChoiceChip(
                      label: Text(m),
                      selected: aktif,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : AppColors.dark,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected:
                          bisa ? (_) => setState(() => _metode = m) : null,
                    );
                  }).toList(),
                ),
                if (adaYangMati)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Metode berwarna abu-abu belum disiapkan Ibu.',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                  ),
                const SizedBox(height: 10),
                _panelBayar(total),
                if (_perluBukti) _bagianBukti(),
                _judul('Ringkasan pesanan'),
                _kotak(
                  child: Column(
                    children: [
                      ...cart.items.map((i) => _baris(
                            '${i.jumlah}x ${i.makanan.nama}',
                            formatRupiah(i.subtotal),
                          )),
                      const Divider(),
                      _baris('Subtotal', formatRupiah(subtotal)),
                      _baris('Ongkos kirim', formatRupiah(ongkir)),
                      const Divider(),
                      _baris('Total', formatRupiah(total), tebal: true),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loading ? null : _pesan,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Buat Pesanan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}