import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:genzfin/anggaran/providers/anggaran_provider.dart';
import 'package:genzfin/anggaran/providers/detail_anggaran_provider.dart';

class FilterModal extends StatefulWidget {
  const FilterModal({super.key});

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  String _jenisTransaksi = "Semua"; // "Semua", "Pengeluaran", "Pemasukan"
  String? _kategoriId; 
  String? _detailAnggaranId;
  DateTimeRange? _selectedDateRange;
  final TextEditingController _minNominalController = TextEditingController();
  final TextEditingController _maxNominalController = TextEditingController();
  String _sorting = "Terbaru";

  final List<String> _jenisList = ["Semua", "Pengeluaran", "Pemasukan"];
  final List<String> _sortingList = [
    "Terbaru",
    "Terlama",
    "Nominal Terbesar",
    "Nominal Terkecil"
  ];

  @override
  void dispose() {
    _minNominalController.dispose();
    _maxNominalController.dispose();
    super.dispose();
  }

  void _resetFilter() {
    setState(() {
      _jenisTransaksi = "Semua";
      _kategoriId = null;
      _detailAnggaranId = null;
      _selectedDateRange = null;
      _minNominalController.clear();
      _maxNominalController.clear();
      _sorting = "Terbaru";
    });
  }

  @override
  Widget build(BuildContext context) {
    final anggaranProvider = Provider.of<AnggaranProvider>(context);
    final detailAnggaranProvider = Provider.of<DetailAnggaranProvider>(context);

    // Filter detail anggaran sesuai dengan kategori yang dipilih
    final filteredDetailAnggaran = _kategoriId != null
        ? detailAnggaranProvider.detailAnggaranList
            .where((da) => da.anggaranId == _kategoriId)
            .toList()
        : detailAnggaranProvider.detailAnggaranList;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // HEADER
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Filter Transaksi",
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(),
          
          // BODY SCROLLABLE
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                // 1. Jenis Transaksi
                _buildLabel("Jenis Transaksi"),
                Wrap(
                  spacing: 10,
                  children: _jenisList.map((jenis) {
                    final isSelected = _jenisTransaksi == jenis;
                    return ChoiceChip(
                      label: Text(jenis),
                      selected: isSelected,
                      selectedColor: const Color(0xFF3B82F6).withOpacity(0.2),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _jenisTransaksi = jenis;
                            if (jenis == "Pemasukan") {
                              _kategoriId = null;
                              _detailAnggaranId = null;
                            }
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // 2. Kategori Anggaran (Sembunyikan jika Pemasukan)
                if (_jenisTransaksi != "Pemasukan") ...[
                  _buildLabel("Kategori (Induk)"),
                  DropdownButtonFormField<String>(
                    value: _kategoriId,
                    hint: const Text("Semua Kategori"),
                    decoration: _inputDecoration(),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text("Semua Kategori"),
                      ),
                      ...anggaranProvider.anggaranList.map((anggaran) {
                        return DropdownMenuItem<String>(
                          value: anggaran.id,
                          child: Text(anggaran.namaAnggaran),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _kategoriId = val;
                        // Reset subkategori karena kategori induk berubah
                        _detailAnggaranId = null;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // 3. Detail Anggaran
                  _buildLabel("Subkategori (Detail)"),
                  DropdownButtonFormField<String>(
                    value: _detailAnggaranId,
                    hint: const Text("Semua Subkategori"),
                    decoration: _inputDecoration(),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text("Semua Subkategori"),
                      ),
                      ...filteredDetailAnggaran.map((da) {
                        return DropdownMenuItem<String>(
                          value: da.id,
                          child: Text(da.namaKategori),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _detailAnggaranId = val;
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // 4. Rentang Tanggal
                _buildLabel("Rentang Tanggal"),
                InkWell(
                  onTap: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                      initialDateRange: _selectedDateRange,
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedDateRange = picked;
                      });
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedDateRange == null
                              ? "Pilih Tanggal Mulai - Sampai"
                              : "${_selectedDateRange!.start.toString().substring(0, 10)} s/d ${_selectedDateRange!.end.toString().substring(0, 10)}",
                          style: GoogleFonts.poppins(
                            color: _selectedDateRange == null ? Colors.grey.shade600 : Colors.black,
                          ),
                        ),
                        const Icon(Icons.calendar_month, color: Colors.grey),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 5. Nominal Min Max
                _buildLabel("Nominal"),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _minNominalController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: _inputDecoration().copyWith(
                          hintText: "Min (Rp)",
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _maxNominalController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: _inputDecoration().copyWith(
                          hintText: "Max (Rp)",
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // 6. Sorting
                _buildLabel("Urutkan Berdasarkan"),
                DropdownButtonFormField<String>(
                  value: _sorting,
                  decoration: _inputDecoration(),
                  items: _sortingList.map((sort) {
                    return DropdownMenuItem<String>(
                      value: sort,
                      child: Text(sort),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _sorting = val;
                      });
                    }
                  },
                ),
                const SizedBox(height: 40), // spacer bottom
              ],
            ),
          ),

          // BOTTOM BUTTONS
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: _resetFilter,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "Reset",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      final int? minNominal = int.tryParse(_minNominalController.text);
                      final int? maxNominal = int.tryParse(_maxNominalController.text);

                      Navigator.pop(context, {
                        "jenisTransaksi": _jenisTransaksi,
                        "kategoriId": _kategoriId,
                        "detailAnggaranId": _detailAnggaranId,
                        "tanggalAwal": _selectedDateRange?.start,
                        "tanggalAkhir": _selectedDateRange?.end,
                        "nominalMin": minNominal,
                        "nominalMax": maxNominal,
                        "sorting": _sorting,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      "Terapkan Filter",
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF3B82F6)),
      ),
    );
  }
}