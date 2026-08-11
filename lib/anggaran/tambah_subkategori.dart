import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/currency_formatter.dart';

class TambahSubKategoriModal extends StatefulWidget {
  const TambahSubKategoriModal({
    super.key,
  });

  @override
  State<TambahSubKategoriModal> createState() =>
      _TambahSubKategoriModalState();
}

class _TambahSubKategoriModalState
    extends State<TambahSubKategoriModal> {

  final namaC    = TextEditingController();
  final nominalC = TextEditingController();

  String kategori = 'primer';

  DateTime? periodeAwal;
  DateTime? periodeBerakhir;

  bool isLoading = false;

  // =======================
  // DESIGN TOKEN
  // =======================

  static const Color _primaryGreen = Color(0xFF16A34A);
  static const Color _primaryGreenDark = Color(0xFF15803D);
  static const Color _softGreenBg = Color(0xFFE7F8ED);
  static const Color _fieldFill = Color(0xFFF7F9FA);
  static const Color _borderColor = Color(0xFFE5E7EB);
  static const Color _textDark = Color(0xFF111827);
  static const Color _textGray = Color(0xFF6B7280);

  @override
  void dispose() {
    namaC.dispose();
    nominalC.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isAwal) async {
    final initialDate = isAwal
        ? (periodeAwal ?? DateTime.now())
        : (periodeBerakhir ?? periodeAwal ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryGreen,
              onPrimary: Colors.white,
              onSurface: _textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isAwal) {
          periodeAwal = picked;
          if (periodeBerakhir != null && periodeBerakhir!.isBefore(periodeAwal!)) {
            periodeBerakhir = null;
          }
        } else {
          periodeBerakhir = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Pilih Tanggal";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  InputDecoration _fieldDecoration({
    required String label,
    required IconData icon,
    String? hintText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      hintStyle: const TextStyle(
        color: Color(0xFFAEB4BB),
        fontSize: 13,
      ),
      labelStyle: const TextStyle(
        color: _textGray,
        fontSize: 13,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(
          left: 4,
          right: 8,
        ),
        child: Icon(
          icon,
          color: _primaryGreen,
          size: 20,
        ),
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 40,
        minHeight: 40,
      ),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: _borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: _borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: _primaryGreen,
          width: 1.6,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFEF4444),
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFEF4444),
          width: 1.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final provider = Provider.of<AnggaranProvider>(
      context,
      listen: false,
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 14,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _softGreenBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.category_rounded,
                      color: _primaryGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Tambah Kategori",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          "Tambahkan kategori anggaran baru",
                          style: TextStyle(
                            fontSize: 12,
                            color: _textGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: namaC,
                style: const TextStyle(
                  fontSize: 14,
                  color: _textDark,
                ),
                decoration: _fieldDecoration(
                  label: "Nama Kategori",
                  icon: Icons.edit_note_rounded,
                  hintText: "Contoh : Makanan",
                ),
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: nominalC,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _textDark,
                ),
                decoration: _fieldDecoration(
                  label: "Nominal",
                  icon: Icons.payments_outlined,
                  hintText: "0",
                ),
              ),

              AnimatedBuilder(
                animation: nominalC,
                builder: (context, _) {
                  final nominal = int.tryParse(nominalC.text);
                  if (nominal == null) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(
                      top: 6,
                      left: 4,
                    ),
                    child: Text(
                      formatRupiah(nominal),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _primaryGreenDark,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectDate(context, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: _fieldFill,
                          border: Border.all(color: _borderColor),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, color: _primaryGreen, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Periode Mulai", style: TextStyle(fontSize: 10, color: _textGray)),
                                  const SizedBox(height: 2),
                                  Text(_formatDate(periodeAwal), style: TextStyle(fontSize: 13, color: periodeAwal == null ? Colors.grey : _textDark)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _selectDate(context, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          color: _fieldFill,
                          border: Border.all(color: _borderColor),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.event_busy, color: _primaryGreen, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Periode Berakhir", style: TextStyle(fontSize: 10, color: _textGray)),
                                  const SizedBox(height: 2),
                                  Text(_formatDate(periodeBerakhir), style: TextStyle(fontSize: 13, color: periodeBerakhir == null ? Colors.grey : _textDark)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                value: kategori,
                isExpanded: true,
                dropdownColor: Colors.white,
                borderRadius: BorderRadius.circular(16),
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: _primaryGreen,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  color: _textDark,
                  fontWeight: FontWeight.w500,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'primer',
                    child: Text('Primer'),
                  ),
                  DropdownMenuItem(
                    value: 'sekunder',
                    child: Text('Sekunder'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    kategori = value!;
                  });
                },
                decoration: _fieldDecoration(
                  label: "Jenis Kategori",
                  icon: Icons.filter_list_rounded,
                  hintText: "Pilih jenis kategori",
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 4, top: 8),
                child: Text(
                  "Sisa alokasi ${kategori == 'primer' ? 'Primer' : 'Sekunder'}: ${formatRupiah(kategori == 'primer' ? (provider.totalAnggaranPrimer - provider.terisiPrimer) : (provider.totalAnggaranSekunder - provider.terisiSekunder))}",
                  style: const TextStyle(
                    fontSize: 12,
                    color: _textGray,
                  ),
                ),
              ),

              const SizedBox(height: 26),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final nama    = namaC.text.trim();
                          final nominal = int.tryParse(nominalC.text) ?? 0;

                          if (nama.isEmpty || nominal <= 0) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Nama dan nominal wajib diisi"),
                              ),
                            );
                            return;
                          }

                          if (periodeAwal == null || periodeBerakhir == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Periode mulai dan berakhir wajib diisi"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          if (periodeBerakhir!.isBefore(periodeAwal!)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Periode berakhir tidak boleh lebih kecil dari periode mulai"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          
                          final sisaLimit = kategori == 'primer' 
                              ? (provider.totalAnggaranPrimer - provider.terisiPrimer)
                              : (provider.totalAnggaranSekunder - provider.terisiSekunder);
                              
                          debugPrint("totalAnggaranPrimer = ${provider.totalAnggaranPrimer}");
                          debugPrint("terpakaiPrimer = ${provider.terpakaiPrimer}");
                          debugPrint("sisaAnggaranPrimer = ${provider.sisaAnggaranPrimer}");
                          debugPrint("filteredAnggaran.length = ${provider.filteredAnggaran.length}");

                          if (nominal > sisaLimit) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Nominal melebihi sisa alokasi ${kategori == 'primer' ? 'Primer' : 'Sekunder'}."),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          String targetAnggaranId = "";
                          try {
                            final targetAnggaran = provider.filteredAnggaran.firstWhere(
                              (a) => a.namaAnggaran.toLowerCase() == kategori.toLowerCase(),
                              orElse: () => provider.anggaranList.firstWhere(
                                (a) => a.namaAnggaran.toLowerCase() == kategori.toLowerCase(),
                              ),
                            );
                            targetAnggaranId = targetAnggaran.id;
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Data parent anggaran tidak ditemukan!"),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          setState(() => isLoading = true);

                          final success = await provider.tambahKategori(
                            anggaranId: targetAnggaranId,
                            kategori: kategori,
                            namaKategori: nama,
                            nominalDialokasikan: nominal,
                            periodeAwal: periodeAwal!.toIso8601String(),
                            periodeBerakhir: periodeBerakhir!.toIso8601String(),
                          );

                          setState(() => isLoading = false);

                          if (success && context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryGreen,
                    disabledBackgroundColor: _primaryGreen.withOpacity(0.5),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.4,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.save_rounded,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Simpan",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}