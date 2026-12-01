import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/transaction_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Dipakai untuk berpindah tab (1 = Transaksi, 3 = Profil).
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();

    return SafeArea(
      bottom: false,
      child: ResponsiveBody(
        child: p.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.navy))
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
                children: [
                  _Header(onProfile: () => onNavigate(3)),
                  const SizedBox(height: 22),
                  BalanceCard(
                    balance: p.balance,
                    hidden: p.balanceHidden,
                    onToggle: p.toggleBalanceHidden,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: SummaryCard(
                          title: 'Pemasukan',
                          amount: p.totalIncome,
                          isIncome: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SummaryCard(
                          title: 'Pengeluaran',
                          amount: p.totalExpense,
                          isIncome: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Aksi Cepat'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.add_rounded,
                          label: 'Tambah\nPemasukan',
                          color: AppColors.emerald,
                          background: AppColors.softGreen,
                          onTap: () => AppRoutes.openAdd(context, type: TransactionType.income),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.remove_rounded,
                          label: 'Tambah\nPengeluaran',
                          color: AppColors.expense,
                          background: AppColors.softRed,
                          onTap: () => AppRoutes.openAdd(context, type: TransactionType.expense),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.list_alt_rounded,
                          label: 'Lihat Semua\nTransaksi',
                          color: AppColors.navy,
                          background: AppColors.sand,
                          onTap: () => onNavigate(1),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SectionHeader(
                    title: 'Transaksi Terbaru',
                    actionLabel: 'Lihat semua',
                    onAction: () => onNavigate(1),
                  ),
                  const SizedBox(height: 10),
                  if (p.recent.isEmpty)
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: EmptyState(
                        icon: Icons.receipt_long_rounded,
                        title: 'Belum ada transaksi',
                        message: 'Catat pemasukan atau pengeluaran pertamamu.',
                        actionLabel: 'Tambah Transaksi',
                        onAction: () => AppRoutes.openAdd(context),
                      ),
                    )
                  else
                    Material(
                      color: AppColors.white,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < p.recent.length; i++) ...[
                            TransactionTile(
                              transaction: p.recent[i],
                              onTap: () => AppRoutes.openDetail(context, p.recent[i].id),
                            ),
                            if (i != p.recent.length - 1)
                              const Divider(height: 1, indent: 72, color: AppColors.border),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onProfile});

  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('SAKU', style: AppTypography.title(size: 20).copyWith(letterSpacing: 2)),
                  const SizedBox(width: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${DateFormatter.greeting()} • ${DateFormatter.withWeekday(DateTime.now())}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption(),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onProfile,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(Icons.person_rounded, color: AppColors.navy, size: 22),
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: background, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.caption(color: AppColors.navy).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
