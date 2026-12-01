import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/segmented_control.dart';
import '../../widgets/transaction_tile.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Object> _entries(List<TransactionModel> list) {
    final out = <Object>[];
    String? last;
    for (final t in list) {
      final g = DateFormatter.groupLabel(t.date);
      if (g != last) {
        out.add(g);
        last = g;
      }
      out.add(t);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TransactionProvider>();
    final list = p.filtered;
    final entries = _entries(list);

    return SafeArea(
      bottom: false,
      child: ResponsiveBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(child: Text('Transaksi', style: AppTypography.title(size: 26))),
                  Text('${p.count} catatan', style: AppTypography.caption()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: TextField(
                controller: _search,
                textInputAction: TextInputAction.search,
                onChanged: (v) {
                  setState(() {});
                  p.setQuery(v);
                },
                style: AppTypography.body(),
                decoration: InputDecoration(
                  hintText: 'Cari judul transaksi',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                            p.setQuery('');
                          },
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: SegmentedControl<TransactionFilter>(
                value: p.filter,
                onChanged: p.setFilter,
                options: const [
                  (TransactionFilter.all, 'Semua'),
                  (TransactionFilter.income, 'Pemasukan'),
                  (TransactionFilter.expense, 'Pengeluaran'),
                ],
              ),
            ),
            Expanded(
              child: p.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.navy))
                  : entries.isEmpty
                      ? (p.count == 0
                          ? EmptyState(
                              icon: Icons.receipt_long_rounded,
                              title: 'Belum ada transaksi',
                              message: 'Mulai catat pemasukan dan pengeluaranmu.',
                              actionLabel: 'Tambah Transaksi',
                              onAction: () => AppRoutes.openAdd(context),
                            )
                          : const EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'Tidak ditemukan',
                              message: 'Coba ubah kata kunci atau filter yang dipilih.',
                            ))
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 130),
                          itemCount: entries.length,
                          itemBuilder: (context, i) {
                            final e = entries[i];
                            if (e is String) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 18, bottom: 10),
                                child: Text(e.toUpperCase(), style: AppTypography.label()),
                              );
                            }
                            return _buildItem(context, p, e as TransactionModel);
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(BuildContext context, TransactionProvider p, TransactionModel t) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey(t.id),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) => showConfirmDialog(
          context,
          title: 'Hapus transaksi?',
          message: '"${t.title}" akan dihapus permanen.',
        ),
        onDismissed: (_) async {
          final messenger = ScaffoldMessenger.of(context);
          final ok = await p.delete(t.id);
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(SnackBar(
            content: Text(ok ? 'Transaksi dihapus' : 'Gagal menghapus transaksi'),
          ));
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          decoration: BoxDecoration(
            color: AppColors.expense,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.delete_rounded, color: Colors.white),
        ),
        child: Material(
          color: AppColors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.border),
          ),
          child: TransactionTile(
            transaction: t,
            onTap: () => AppRoutes.openDetail(context, t.id),
          ),
        ),
      ),
    );
  }
}
