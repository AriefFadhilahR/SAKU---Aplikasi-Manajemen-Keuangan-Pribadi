import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/currency_formatter.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/segmented_control.dart';
import '../../widgets/summary_card.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final hasData = p.periodTransactions.isNotEmpty;

    return SafeArea(
      bottom: false,
      child: ResponsiveBody(
        maxWidth: 1000,
        child: p.isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.navy))
            : LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 760;
                  final donut = _Panel(
                    title: 'Distribusi Pengeluaran',
                    child: _DonutSection(entries: p.expenseByCategory, total: p.periodExpense),
                  );
                  final bars = _Panel(
                    title: 'Pemasukan vs Pengeluaran',
                    subtitle: switch (p.period) {
                      StatsPeriod.week => 'Per hari minggu ini',
                      StatsPeriod.month => 'Per minggu bulan ini',
                      StatsPeriod.year => 'Per bulan tahun ini',
                    },
                    child: _BarSection(buckets: p.chartBuckets),
                  );

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
                    children: [
                      Text('Statistik', style: AppTypography.title(size: 26)),
                      const SizedBox(height: 16),
                      SegmentedControl<StatsPeriod>(
                        value: p.period,
                        onChanged: p.setPeriod,
                        options: const [
                          (StatsPeriod.week, 'Minggu Ini'),
                          (StatsPeriod.month, 'Bulan Ini'),
                          (StatsPeriod.year, 'Tahun Ini'),
                        ],
                      ),
                      const SizedBox(height: 18),
                      if (!hasData)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: EmptyState(
                            icon: Icons.insights_rounded,
                            title: 'Belum ada data',
                            message: 'Tidak ada transaksi pada periode ini. Tambahkan transaksi untuk melihat statistik.',
                            actionLabel: 'Tambah Transaksi',
                            onAction: () => AppRoutes.openAdd(context),
                          ),
                        )
                      else ...[
                        _NetCard(net: p.periodNet),
                        const SizedBox(height: 14),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: SummaryCard(title: 'Total Pemasukan', amount: p.periodIncome, isIncome: true),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SummaryCard(title: 'Total Pengeluaran', amount: p.periodExpense, isIncome: false),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: donut),
                              const SizedBox(width: 16),
                              Expanded(child: bars),
                            ],
                          )
                        else ...[
                          donut,
                          const SizedBox(height: 16),
                          bars,
                        ],
                        const SizedBox(height: 16),
                        _InsightCard(top: p.mostUsedExpenseCategory),
                      ],
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _NetCard extends StatelessWidget {
  const _NetCard({required this.net});

  final int net;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SALDO BERSIH PERIODE', style: AppTypography.label(color: Colors.white.withAlpha(160))),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    CurrencyFormatter.format(net),
                    style: AppTypography.display(color: Colors.white, size: 30),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.gold.withAlpha(160)),
            ),
            child: Icon(
              net >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
              color: AppColors.gold,
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.subtitle});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withAlpha(10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.section()),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!, style: AppTypography.caption()),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _DonutSection extends StatelessWidget {
  const _DonutSection({required this.entries, required this.total});

  final List<MapEntry<String, int>> entries;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty || total <= 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: EmptyState(
          icon: Icons.donut_large_rounded,
          title: 'Belum ada pengeluaran',
          message: 'Grafik muncul setelah ada pengeluaran pada periode ini.',
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 62,
                  startDegreeOffset: -90,
                  sections: [
                    for (final e in entries)
                      PieChartSectionData(
                        value: e.value.toDouble(),
                        color: Categories.find(e.key, TransactionType.expense).color,
                        radius: 26,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total', style: AppTypography.caption()),
                  const SizedBox(height: 2),
                  Text(
                    CurrencyFormatter.compact(total),
                    style: AppTypography.title(size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Categories.find(e.key, TransactionType.expense).color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    Categories.find(e.key, TransactionType.expense).label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body(),
                  ),
                ),
                Text(CurrencyFormatter.format(e.value), style: AppTypography.bodyStrong()),
                const SizedBox(width: 8),
                SizedBox(
                  width: 38,
                  child: Text(
                    '${(e.value / total * 100).toStringAsFixed(0)}%',
                    textAlign: TextAlign.right,
                    style: AppTypography.caption(),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BarSection extends StatelessWidget {
  const _BarSection({required this.buckets});

  final List<ChartBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final maxValue = buckets.fold<int>(
      0,
      (m, b) => math.max(m, math.max(b.income, b.expense)),
    );
    if (maxValue == 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: EmptyState(
          icon: Icons.bar_chart_rounded,
          title: 'Belum ada data',
          message: 'Grafik muncul setelah ada transaksi pada periode ini.',
        ),
      );
    }

    final maxY = maxValue * 1.25;
    final rodWidth = buckets.length > 8 ? 6.0 : (buckets.length > 5 ? 9.0 : 11.0);

    return Column(
      children: [
        Row(
          children: const [
            _LegendDot(color: AppColors.emerald, label: 'Pemasukan'),
            SizedBox(width: 16),
            _LegendDot(color: AppColors.expense, label: 'Pengeluaran'),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: AppColors.border, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    interval: maxY / 4,
                    getTitlesWidget: (value, meta) => Text(
                      CurrencyFormatter.compact(value),
                      style: AppTypography.caption().copyWith(fontSize: 10),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final i = value.toInt();
                      if (i < 0 || i >= buckets.length) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          buckets[i].label,
                          style: AppTypography.caption().copyWith(fontSize: 10),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => AppColors.navy,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final label = rodIndex == 0 ? 'Pemasukan' : 'Pengeluaran';
                    return BarTooltipItem(
                      '$label\n${CurrencyFormatter.format(rod.toY)}',
                      AppTypography.caption(color: Colors.white),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < buckets.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 3,
                    barRods: [
                      BarChartRodData(
                        toY: buckets[i].income.toDouble(),
                        color: AppColors.emerald,
                        width: rodWidth,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      BarChartRodData(
                        toY: buckets[i].expense.toDouble(),
                        color: AppColors.expense,
                        width: rodWidth,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTypography.caption()),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.top});

  final MapEntry<String, int>? top;

  @override
  Widget build(BuildContext context) {
    final cat = top == null ? null : Categories.find(top!.key, TransactionType.expense);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withAlpha(140)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.gold.withAlpha(40),
              shape: BoxShape.circle,
            ),
            child: Icon(cat?.icon ?? Icons.lightbulb_outline_rounded, color: AppColors.gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('KATEGORI PALING SERING', style: AppTypography.label()),
                const SizedBox(height: 4),
                Text(
                  cat == null ? 'Belum ada pengeluaran' : cat.label,
                  style: AppTypography.section(),
                ),
                if (top != null)
                  Text('${top!.value} transaksi pada periode ini', style: AppTypography.caption()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
