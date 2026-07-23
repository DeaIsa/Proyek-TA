import 'package:flutter/material.dart';
import 'models.dart';
import '/utils.dart';

class BudgetDetailCategoryPage extends StatelessWidget {
  final MainBudgetCategory mainCategory;

  const BudgetDetailCategoryPage({super.key, required this.mainCategory});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(mainCategory.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        // Tombol kembali otomatis
      ),
      body: Stack(
        children: [
          ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: mainCategory.subCategories.length,
            itemBuilder: (context, index) {
              final category = mainCategory.subCategories[index];
              return _buildSubCategoryTile(category);
            },
          ),
          // Tombol tambah di kanan bawah
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              onPressed: () {
                // Aksi: Menambah sub-kategori baru
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Menambah kategori baru di ${mainCategory.title}')),
                );
              },
              backgroundColor: Colors.green.shade900,
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubCategoryTile(BudgetCategory category) {
    final progress = category.spent / category.allocated;
    final progressColor = category.remaining < 0 ? Colors.red : Colors.green.shade600;

    // Meniru ikon-ikon dari screenshot
    IconData getIcon(String title) {
      if (title.contains('Tagihan')) return Icons.receipt_long;
      if (title.contains('Belanja')) return Icons.shopping_cart;
      if (title.contains('Kesehatan')) return Icons.favorite_border;
      if (title.contains('Edukasi')) return Icons.phone_android; // Ikon mirip tablet
      if (title.contains('Perjalanan')) return Icons.flight;
      if (title.contains('Hadiah')) return Icons.card_giftcard;
      if (title.contains('Investasi')) return Icons.bar_chart;
      return Icons.category;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ikon Kategori
              Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Icon(getIcon(category.title), color: Colors.grey.shade600),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatRupiah(category.spent)} / ${formatRupiah(category.allocated)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
              // Nominal Sisa
              Text(
                formatRupiah(category.remaining),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: progressColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Progress Bar
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: Colors.grey.shade200,
            color: progressColor,
            minHeight: 5,
          ),
          const Divider(height: 25, thickness: 1),
        ],
      ),
    );
  }
}