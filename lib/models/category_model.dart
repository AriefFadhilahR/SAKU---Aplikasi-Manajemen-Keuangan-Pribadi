import 'package:flutter/material.dart';

import 'transaction_model.dart';

/// Kategori transaksi. [id] disimpan di storage, [label] ditampilkan di UI.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.type,
  });

  final String id;
  final String label;
  final IconData icon;
  final Color color;
  final TransactionType type;
}

class Categories {
  Categories._();

  static const List<CategoryModel> income = [
    CategoryModel(id: 'Salary', label: 'Gaji', icon: Icons.account_balance_wallet_rounded, color: Color(0xFF238B68), type: TransactionType.income),
    CategoryModel(id: 'Allowance', label: 'Uang Saku', icon: Icons.savings_rounded, color: Color(0xFF3F7CAC), type: TransactionType.income),
    CategoryModel(id: 'Freelance', label: 'Freelance', icon: Icons.laptop_mac_rounded, color: Color(0xFF7A6BC4), type: TransactionType.income),
    CategoryModel(id: 'Business', label: 'Bisnis', icon: Icons.storefront_rounded, color: Color(0xFFC4A46C), type: TransactionType.income),
    CategoryModel(id: 'Investment', label: 'Investasi', icon: Icons.trending_up_rounded, color: Color(0xFF2A9D8F), type: TransactionType.income),
    CategoryModel(id: 'Other Income', label: 'Pemasukan Lain', icon: Icons.add_circle_outline_rounded, color: Color(0xFF8A919C), type: TransactionType.income),
  ];

  static const List<CategoryModel> expense = [
    CategoryModel(id: 'Food', label: 'Makanan', icon: Icons.restaurant_rounded, color: Color(0xFFE08A4B), type: TransactionType.expense),
    CategoryModel(id: 'Transportation', label: 'Transportasi', icon: Icons.directions_bus_rounded, color: Color(0xFF4C8BC4), type: TransactionType.expense),
    CategoryModel(id: 'Education', label: 'Pendidikan', icon: Icons.menu_book_rounded, color: Color(0xFF6C63B5), type: TransactionType.expense),
    CategoryModel(id: 'Shopping', label: 'Belanja', icon: Icons.shopping_bag_rounded, color: Color(0xFFC8638F), type: TransactionType.expense),
    CategoryModel(id: 'Entertainment', label: 'Hiburan', icon: Icons.movie_rounded, color: Color(0xFFD9A03F), type: TransactionType.expense),
    CategoryModel(id: 'Bills', label: 'Tagihan', icon: Icons.receipt_long_rounded, color: Color(0xFF5B6B7F), type: TransactionType.expense),
    CategoryModel(id: 'Health', label: 'Kesehatan', icon: Icons.favorite_rounded, color: Color(0xFFD96868), type: TransactionType.expense),
    CategoryModel(id: 'Other Expense', label: 'Pengeluaran Lain', icon: Icons.more_horiz_rounded, color: Color(0xFF8A919C), type: TransactionType.expense),
  ];

  static List<CategoryModel> forType(TransactionType type) =>
      type == TransactionType.income ? income : expense;

  /// Mencari kategori; jika tidak ditemukan kembalikan kategori "lainnya".
  static CategoryModel find(String id, TransactionType type) {
    final list = forType(type);
    for (final c in list) {
      if (c.id == id) return c;
    }
    return list.last;
  }
}
