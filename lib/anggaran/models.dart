import 'package:flutter/material.dart';

/// Model Sub-Kategori (Tagihan, Belanja, dll)
class BudgetCategory {
  final String title;
  final String iconAsset; // path ke icon asset
  final double spent;
  final double allocated;

  BudgetCategory({
    required this.title,
    required this.iconAsset,
    required this.spent,
    required this.allocated,
  });

  double get remaining => allocated - spent;
}

/// Model Kategori Utama (Primer, Sekunder, dsb)
class MainBudgetCategory {
  final String title;
  final IconData icon;
  final List<BudgetCategory> subCategories;

  MainBudgetCategory({
    required this.title,
    required this.icon,
    required this.subCategories,
  });
}
