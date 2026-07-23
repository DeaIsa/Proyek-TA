import 'package:flutter/material.dart';
import 'models.dart';
import 'detail_kategori_page.dart';

// Data kategori utama dan sub-kategori
final List<MainBudgetCategory> mainCategories = [
  MainBudgetCategory(
    title: 'Kebutuhan Primer',
    icon: Icons.home,
    subCategories: [
      BudgetCategory(title: 'Tagihan', iconAsset: 'tagihan', spent: 400000, allocated: 1200000),
      BudgetCategory(title: 'Belanja', iconAsset: 'belanja', spent: 300000, allocated: 800000),
      BudgetCategory(title: 'Kesehatan', iconAsset: 'kesehatan', spent: 200000, allocated: 400000),
      BudgetCategory(title: 'Edukasi', iconAsset: 'edukasi', spent: 100000, allocated: 300000),
    ],
  ),

  MainBudgetCategory(
    title: 'Kebutuhan Sekunder',
    icon: Icons.shopping_bag,
    subCategories: [
      BudgetCategory(title: 'Perjalanan', iconAsset: 'perjalanan', spent: 0, allocated: 1000000),
      BudgetCategory(title: 'Hadiah', iconAsset: 'hadiah', spent: 50000, allocated: 100000),
    ],
  ),

  MainBudgetCategory(
    title: 'Tabungan & Investasi',
    icon: Icons.savings,
    subCategories: [
      BudgetCategory(title: 'Investasi', iconAsset: 'investasi', spent: 0, allocated: 500000),
    ],
  ),

  MainBudgetCategory(
    title: 'Utang',
    icon: Icons.credit_card,
    subCategories: [
      BudgetCategory(title: 'Cicilan Rumah', iconAsset: 'cicilan_rumah', spent: 2000000, allocated: 2000000),
    ],
  ),
];

class AddBudgetCategoryPage extends StatelessWidget {
  const AddBudgetCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Anggaran'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // teks deskripsi
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Pilih kategori anggaran untuk menambahkan atau mengelola pengeluaran.',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
          ),

          // daftar kategori
          Expanded(
            child: ListView.builder(
              itemCount: mainCategories.length,
              itemBuilder: (context, index) {
                final category = mainCategories[index];
                return _buildCategoryTile(context, category);
              },
            ),
          ),
        ],
      ),
    );
  }

  // item kategori utama
  Widget _buildCategoryTile(BuildContext context, MainBudgetCategory category) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.green.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(category.icon, color: Colors.white),
        title: Text(
          category.title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),

        // pindah ke halaman detail
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BudgetDetailCategoryPage(mainCategory: category),
            ),
          );
        },
      ),
    );
  }
}
