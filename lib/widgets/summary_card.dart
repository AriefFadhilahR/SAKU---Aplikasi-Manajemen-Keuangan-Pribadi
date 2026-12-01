import 'package:flutter/material.dart';

import '../app/theme/app_colors.dart';
import '../app/theme/app_typography.dart';
import '../utils/currency_formatter.dart';

/// Kartu ringkasan. Pemasukan: permukaan hijau lembut. Pengeluaran: putih berbingkai.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.isIncome,
  });

  final String title;
  final int amount;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    final accent = isIncome ? AppColors.emerald : AppColors.expense;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isIncome ? AppColors.softGreen : AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: isIncome ? null : Border.all(color: AppColors.border),
        boxShadow: isIncome
            ? null
            : [
                BoxShadow(
                  color: AppColors.navy.withAlpha(10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isIncome ? AppColors.white : AppColors.softRed,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
              size: 18,
              color: accent,
            ),
          ),
          const SizedBox(height: 14),
          Text(title, style: AppTypography.caption()),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(amount),
              style: AppTypography.title(color: AppColors.navy, size: 19),
            ),
          ),
        ],
      ),
    );
  }
}
