import 'package:flutter/material.dart';
import '../utils.dart';
import 'tambah_anggaran.dart';
import 'models.dart';

// IMPORT HEADER - DRAWER - FOOTER
import '../components/app_header2.dart';
import '../components/app_drawer.dart';
import '../components/app_footer2.dart';

// Dummy Data
final List<BudgetCategory> homeCategories = [
  BudgetCategory(title: 'Makanan & Minuman', spent: 1500000, allocated: 2000000, iconAsset: 'food'),
  BudgetCategory(title: 'Transportasi', spent: 700000, allocated: 1000000, iconAsset: 'car'),
  BudgetCategory(title: 'Hiburan', spent: 1100000, allocated: 1000000, iconAsset: 'tv'),
];

const totalAllocated = 5500000.0;
const totalSpent = 3900000.0;
final remainingBudget = totalAllocated - totalSpent;

class BudgetHomePage extends StatelessWidget {
  const BudgetHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      // HEADER CUSTOM
      appBar: const AppHeader(
        title: "Anggaran",
      ),

      // DRAWER CUSTOM
      drawer: const AppDrawer(),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildSummarySection(context),
              const SizedBox(height: 12),
              _buildTotalBoxSection(),
              const SizedBox(height: 16),
              _buildCategoryHeader(),
              _buildCategoryList(),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),

      // FOOTER CUSTOM
      bottomNavigationBar: AppFooter(
        onHomeTap: () {
          Navigator.pushReplacementNamed(context, '/dashboard');
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green.shade800,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddBudgetCategoryPage()),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // SECTION SUMMARY
  Widget _buildSummarySection(BuildContext context) {
    final progress = totalSpent / totalAllocated;
    final progressColor = remainingBudget < 0 ? Colors.red : Colors.green.shade700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Column(
        children: [
          const Text('Anggaran Bulanan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 170,
                height: 170,
                child: CircularProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  strokeWidth: 12,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(progressColor),
                ),
              ),
              Column(
                children: [
                  const Text('Sisa Anggaran', style: TextStyle(color: Colors.grey)),
                  Text(
                    formatRupiah(remainingBudget),
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  Text('dari ${formatRupiah(totalAllocated)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TOTAL BOX SECTION
  Widget _buildTotalBoxSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _totalBox('Total Dialokasikan', formatRupiah(totalAllocated)),
        _totalBox('Total Dibebankan', formatRupiah(totalSpent)),
      ],
    );
  }

  Widget _totalBox(String title, String total) {
    return Container(
      padding: const EdgeInsets.all(12),
      width: 160,
      decoration: BoxDecoration(
        color: Colors.green.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: Colors.green.shade900)),
          const SizedBox(height: 5),
          Text(total, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.green.shade900)),
        ],
      ),
    );
  }


  // CATEGORY HEADER
  Widget _buildCategoryHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text("Kategori Anggaran", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // CATEGORY LIST
  Widget _buildCategoryList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: homeCategories.length,
      itemBuilder: (context, index) {
        final category = homeCategories[index];
        final progress = category.spent / category.allocated;
        final remaining = category.remaining;
        final isOverBudget = remaining < 0;
        final color = isOverBudget ? Colors.red.shade700 : Colors.green.shade800;

        IconData getIcon(String title) {
          if (title.contains('Makanan')) return Icons.restaurant_menu;
          if (title.contains('Transportasi')) return Icons.directions_car;
          if (title.contains('Hiburan')) return Icons.movie;
          return Icons.category;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.grey.shade200,
                      child: Icon(getIcon(category.title), color: Colors.green.shade900),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(category.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                    Text(formatRupiah(remaining), style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                  ],
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.shade200,
                  color: color,
                  minHeight: 6,
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "${formatRupiah(category.spent)} / ${formatRupiah(category.allocated)}",
                    style: TextStyle(fontSize: 12, color: isOverBudget ? Colors.red.shade700 : Colors.grey.shade600),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
