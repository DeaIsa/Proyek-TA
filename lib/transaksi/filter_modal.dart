import 'package:flutter/material.dart';

class FilterModal extends StatefulWidget {
  const FilterModal({super.key});

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  String? selectedType;
  String? selectedCategory;

  final List<String> types = ["Income", "Expense"];
  final List<String> categories = [
    "Food",
    "Shopping",
    "Transport",
    "School",
    "Salary",
    "Other"
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20, bottom: 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Filter Transaksi",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            ],
          ),
          const SizedBox(height: 16),

          // Select Type
          const Text("Tipe", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            children: types.map((t) {
              return ChoiceChip(
                label: Text(t),
                selected: selectedType == t,
                onSelected: (value) {
                  setState(() => selectedType = value ? t : null);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          // Select Category
          const Text("Kategori", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: categories.map((c) {
              return ChoiceChip(
                label: Text(c),
                selected: selectedCategory == c,
                onSelected: (value) {
                  setState(() => selectedCategory = value ? c : null);
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 25),

          // Apply Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context, {
                  "type": selectedType,
                  "category": selectedCategory,
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Apply Filter"),
            ),
          )
        ],
      ),
    );
  }
}