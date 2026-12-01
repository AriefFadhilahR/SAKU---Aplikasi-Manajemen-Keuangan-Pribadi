import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/category_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/category_icon.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/responsive_body.dart';

class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final t = p.byId(transactionId);

    if (t == null) {
      // Transaksi sudah dihapus; layar akan segera tertutup.
      return const Scaffold(body: SizedBox.shrink());
    }

    final cat = Categories.find(t.category, t.type);
    final color = t.isIncome ? AppColors.emerald : AppColors.expense;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 600,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withAlpha(50),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CategoryIcon(category: t.category, type: t.type, size: 56),
                    const SizedBox(height: 14),
                    Text(
                      t.title,
                      textAlign: TextAlign.center,
                      style: AppTypography.section(color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${t.isIncome ? '+' : '-'}${CurrencyFormatter.format(t.amount)}',
                        style: AppTypography.display(
                          color: t.isIncome ? const Color(0xFF6FD3AE) : const Color(0xFFF09A9A),
                          size: 34,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        t.isIncome ? 'Pemasukan' : 'Pengeluaran',
                        style: AppTypography.caption(color: Colors.white.withAlpha(210)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _DetailRow(label: 'Kategori', value: cat.label),
                    const Divider(height: 1, color: AppColors.border),
                    _DetailRow(label: 'Tanggal', value: DateFormatter.withWeekday(t.date)),
                    const Divider(height: 1, color: AppColors.border),
                    _DetailRow(
                      label: 'Jenis',
                      value: t.isIncome ? 'Pemasukan' : 'Pengeluaran',
                      valueColor: color,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _DetailRow(
                      label: 'Deskripsi',
                      value: t.description.isEmpty ? '-' : t.description,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final navigator = Navigator.of(context);
                        final ok = await showConfirmDialog(
                          context,
                          title: 'Hapus transaksi?',
                          message: '"${t.title}" akan dihapus permanen.',
                        );
                        if (!ok) return;
                        final success = await p.delete(t.id);
                        navigator.pop();
                        messenger.hideCurrentSnackBar();
                        messenger.showSnackBar(SnackBar(
                          content: Text(success ? 'Transaksi dihapus' : 'Gagal menghapus transaksi'),
                        ));
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      label: const Text('Hapus'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.expense,
                        side: const BorderSide(color: AppColors.expense),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => AppRoutes.openAdd(context, edit: t),
                      icon: const Icon(Icons.edit_rounded, size: 20),
                      label: const Text('Ubah'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: AppTypography.caption())),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTypography.bodyStrong(color: valueColor ?? AppColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
