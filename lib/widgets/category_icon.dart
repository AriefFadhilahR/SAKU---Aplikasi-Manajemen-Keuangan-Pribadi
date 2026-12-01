import 'package:flutter/material.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';

class CategoryIcon extends StatelessWidget {
  const CategoryIcon({
    super.key,
    required this.category,
    required this.type,
    this.size = 44,
  });

  final String category;
  final TransactionType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = Categories.find(category, type);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.color.withAlpha(34),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(c.icon, color: c.color, size: size * 0.5),
    );
  }
}
