import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'models.dart';

class DetailTabunganPage extends StatefulWidget {
  final SavingsGoal goal;
  const DetailTabunganPage({super.key, required this.goal});

  @override
  State<DetailTabunganPage> createState() => _DetailTabunganPageState();
}

class _DetailTabunganPageState extends State<DetailTabunganPage> {
  static const Color akmilDark = Color(0xFF064E3B);
  static const Color emeraldDeep = Color(0xFF059669);

  List<Map<String, dynamic>> _riwayatAlokasi = [];
  bool _isLoading = true;

  // Simpan saldo terkini agar bisa diupdate setelah setor
  late int _saldoTerkini;

  @override
  void initState() {
    super.initState();
    _saldoTerkini = widget.goal.saldosaatini;
    if (widget.goal.isWajib) {
      _fetchRiwayatAlokasi();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchRiwayatAlokasi() async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser!.id;

      final data = await supabase
          .from('alokasi')
          .select('porsitabunganwajib, tanggal')
          .eq('userid', userId)
          .order('tanggal', ascending: true);

      if (mounted) {
        setState(() {
          _riwayatAlokasi = List<Map<String, dynamic>>.from(data);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetch riwayat: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatRupiah(int value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  String _formatTanggal(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd MMMM yyyy', 'id_ID').format(dt);
    } catch (_) {
      return '-';
    }
  }

  String _getBulanSebutan(int index) {
    const sebutan = [
      "Pertama", "Kedua", "Ketiga", "Keempat", "Kelima",
      "Keenam", "Ketujuh", "Kedelapan", "Kesembilan", "Kesepuluh",
    ];
    if (index < sebutan.length) return "Alokasi Bulan ${sebutan[index]}";
    return "Alokasi Bulan Ke-${index + 1}";
  }

  // Bottom sheet tambah saldo untuk tabungan tambahan
  Future<void> _showSetor() async {
    final controller = TextEditingController();

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius:
            BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Tambah Saldo Tabungan",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Setoran masuk ke: ${widget.goal.labelTampil}",
                style: TextStyle(color: Colors.grey[500], fontSize: 13),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _ThousandsFormatter(),
                ],
                decoration: InputDecoration(
                  labelText: "Jumlah Setoran (Rp)",
                  prefixText: "Rp ",
                  prefixStyle: const TextStyle(
                    color: akmilDark,
                    fontWeight: FontWeight.bold,
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide:
                    const BorderSide(color: akmilDark, width: 2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: akmilDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () async {
                    final int nominal = int.tryParse(
                        controller.text.replaceAll('.', '')) ?? 0;
                    if (nominal <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Masukkan jumlah yang valid"),
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    try {
                      final supabase = Supabase.instance.client;
                      final saldoBaru = _saldoTerkini + nominal;

                      // Update saldosaatini di database
                      await supabase
                          .from('targettabungan')
                          .update({'saldosaatini': saldoBaru})
                          .eq('id', widget.goal.id);

                      // Update state lokal agar langsung berubah
                      if (mounted) {
                        setState(() => _saldoTerkini = saldoBaru);
                      }

                      if (context.mounted) {
                        Navigator.pop(context, true);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                "Berhasil menambah ${_formatRupiah(nominal)}"),
                            backgroundColor: Colors.green,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Gagal setor: $e"),
                            backgroundColor: Colors.red,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text(
                    "Simpan Setoran",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    // Refresh halaman jika setor berhasil
    if (result == true && mounted) setState(() {});
  }

  // Hitung persentase dari saldo terkini (bukan dari widget.goal)
  double get _persentase {
    if (widget.goal.targetnominal <= 0) return 0.0;
    return (_saldoTerkini / widget.goal.targetnominal).clamp(0.0, 1.0);
  }

  bool get _tercapai =>
      widget.goal.targetnominal > 0 &&
          _saldoTerkini >= widget.goal.targetnominal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          widget.goal.labelTampil,
          style:
          const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: akmilDark))
          : SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPremiumHeader(),

            if (widget.goal.isWajib) ...[
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Row(
                  children: [
                    Icon(Icons.event_available_rounded,
                        size: 20, color: Colors.blueGrey),
                    SizedBox(width: 8),
                    Text(
                      'Riwayat Alokasi Bulanan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
              _buildAllocationList(),
            ] else ...[
              _buildInfoTambahan(),
            ],

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [akmilDark, emeraldDeep],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: akmilDark.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.goal.isWajib
                ? 'TOTAL TABUNGAN WAJIB'
                : 'SALDO TERKUMPUL',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          // Pakai _saldoTerkini agar langsung update setelah setor
          Text(
            _formatRupiah(_saldoTerkini),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Dibuat: ${_formatTanggal(widget.goal.dibuatpada.toIso8601String())}",
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              widget.goal.isWajib
                  ? 'Terupdate otomatis tiap alokasi'
                  : 'Tabungan Tambahan',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllocationList() {
    if (_riwayatAlokasi.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 20),
          child: Text(
            'Belum ada data alokasi masuk',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: _riwayatAlokasi.length,
      itemBuilder: (context, index) {
        final item = _riwayatAlokasi[index];
        final int nominal = item['porsitabunganwajib'] ?? 0;
        final String tanggal = _formatTanggal(item['tanggal'] ?? '');

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Colors.green,
                size: 20,
              ),
            ),
            title: Text(
              _getBulanSebutan(index),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1E293B),
              ),
            ),
            subtitle: Text(
              "Berhasil masuk: $tanggal",
              style: const TextStyle(
                  fontSize: 12, color: Colors.blueGrey),
            ),
            trailing: Text(
              _formatRupiah(nominal),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: akmilDark,
              ),
            ),
          ),
        );
      },
    );
  }

  // Section tabungan tambahan: progress bar + tombol setor
  Widget _buildInfoTambahan() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress bar — hanya tampil jika ada target
            if (widget.goal.targetnominal > 0) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Progress Menuju Target",
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  Text(
                    "${(_persentase * 100).toStringAsFixed(1)}%",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: akmilDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: _persentase,
                  minHeight: 10,
                  color: _tercapai ? Colors.green : akmilDark,
                  backgroundColor: Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatRupiah(_saldoTerkini),
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    "Target: ${_formatRupiah(widget.goal.targetnominal)}",
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
              // Badge target tercapai
              if (_tercapai)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle,
                            color: Colors.green, size: 16),
                        SizedBox(width: 6),
                        Text(
                          "Target tercapai! 🎉",
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
            ],

            // Tombol tambah saldo
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showSetor,
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text(
                  "Tambah Saldo",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: akmilDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Formatter ribuan
class _ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) return newValue;
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final number = int.tryParse(digits);
    if (number == null) return oldValue;
    final formatted = _format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _format(int value) {
    final chars = value.toString().split('').reversed.toList();
    final buffer = StringBuffer();
    for (int i = 0; i < chars.length; i++) {
      if (i != 0 && i % 3 == 0) buffer.write('.');
      buffer.write(chars[i]);
    }
    return buffer.toString().split('').reversed.join();
  }
}