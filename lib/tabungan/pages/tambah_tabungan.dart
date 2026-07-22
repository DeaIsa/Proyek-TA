import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tabungan_provider.dart';


class TambahTabunganPage extends StatefulWidget {
  const TambahTabunganPage({super.key});

  @override
  State<TambahTabunganPage> createState() => _TambahTabunganPageState();
}

class _TambahTabunganPageState extends State<TambahTabunganPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _initialController = TextEditingController();
  bool _isLoading = false;

  // Variabel warna (Gunakan final, bukan const)
  final Color akmilDark = const Color(0xFF064E3B);
  final Color emeraldMain = const Color(0xFF10B981);

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final provider = context.read<TabunganProvider>();
        await provider.tambahTabungan(
          namaTabungan: _nameController.text.trim(),
          targetNominal: int.tryParse(_targetController.text.trim()) ?? 0,
          saldo: int.tryParse(_initialController.text.trim()) ?? 0,
        );
        await provider.fetchTabungan();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tabungan berhasil ditambahkan!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Rencana Tabungan',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderDecoration(),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("Informasi Dasar"),
                    _buildCustomField(
                      controller: _nameController,
                      label: "Nama Tabungan",
                      hint: "Misal: Dana Darurat atau Liburan",
                      icon: Icons.edit_note_rounded,
                      validator: (v) => v!.isEmpty ? "Nama tidak boleh kosong" : null,
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle("Target Keuangan"),
                    _buildCustomField(
                      controller: _targetController,
                      label: "Target Nominal (Rp)",
                      hint: "Berapa jumlah yang ingin dicapai?",
                      icon: Icons.flag_rounded,
                      isNumber: true,
                      validator: (v) => v!.isEmpty ? "Target tidak boleh kosong" : null,
                    ),
                    const SizedBox(height: 20),
                    _buildCustomField(
                      controller: _initialController,
                      label: "Setoran Awal (Rp)",
                      hint: "Saldo awal saat ini",
                      icon: Icons.account_balance_wallet_rounded,
                      isNumber: true,
                    ),
                    const SizedBox(height: 48),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderDecoration() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration( // Di sini aman pakai const karena tidak ada variabel
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: akmilDark.withOpacity(0.1), // Memakai variabel akmilDark
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.savings_rounded, color: akmilDark, size: 40),
          ),
          const SizedBox(height: 16),
          Text(
            "Wujudkan Impianmu",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: akmilDark),
          ),
          const Text(
            "Tentukan target dan mulai menabung sekarang.",
            style: TextStyle(fontSize: 13, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Colors.blueGrey,
            letterSpacing: 1.2
        ),
      ),
    );
  }

  Widget _buildCustomField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isNumber = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4)
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: validator,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.blueGrey, fontSize: 13, fontWeight: FontWeight.w500),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
          prefixIcon: Icon(icon, color: akmilDark, size: 22),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration( // Hapus 'const' di sini karena ada variabel di dalamnya
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(colors: [akmilDark, emeraldMain]),
        boxShadow: [
          BoxShadow(
              color: akmilDark.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6)
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: _isLoading
            ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
        )
            : const Text(
          'Simpan Rencana Tabungan',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}