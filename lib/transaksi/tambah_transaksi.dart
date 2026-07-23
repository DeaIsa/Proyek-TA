import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'transaksi_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:google_fonts/google_fonts.dart';

class TambahTransaksiModal extends StatefulWidget {
  const TambahTransaksiModal({super.key});

  @override
  State<TambahTransaksiModal> createState() => _TambahTransaksiModalState();
}

class _TambahTransaksiModalState extends State<TambahTransaksiModal> {
  final _formKey = GlobalKey<FormState>();
  final _amountC = TextEditingController();
  final _descC = TextEditingController();
  String type = "income";
  String category = "Gaji";

  @override
  void dispose() {
    _amountC.dispose();
    _descC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(6)),
              ),
              const SizedBox(height: 12),
              Text("Tambah Transaksi", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 18),
              DropdownButtonFormField(
                value: type,
                items: const [
                  DropdownMenuItem(value: "income", child: Text("Income")),
                  DropdownMenuItem(value: "expense", child: Text("Expense")),
                ],
                onChanged: (v) => setState(() => type = v!),
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Jenis'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField(
                value: category,
                items: ["Gaji", "Belanja", "Makanan", "Transport", "Lainnya"]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v!),
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Kategori'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Jumlah"),
                validator: (v) => v == null || v.isEmpty ? "Jumlah tidak boleh kosong" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descC,
                decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "Deskripsi"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2ECC71),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;

                  final trx = TransactionModel(
                    id: const Uuid().v4(),
                    type: type,
                    category: category,
                    amount: double.tryParse(_amountC.text) ?? 0,
                    date: DateTime.now(),
                    description: _descC.text,
                  );

                  Provider.of<TransactionProvider>(context, listen: false).addTransaction(trx);
                  Navigator.pop(context);
                },
                child: Text("Simpan", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}