import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../providers/transaction_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/responsive_body.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _clearAll(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final provider = context.read<TransactionProvider>();
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus semua data?',
      message: 'Seluruh transaksi akan dihapus permanen dan tidak dapat dikembalikan.',
      confirmLabel: 'Hapus Semua',
    );
    if (!ok) return;
    final success = await provider.clearAll();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text(success ? 'Semua data transaksi dihapus' : 'Gagal menghapus data'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final count = context.select<TransactionProvider, int>((p) => p.count);

    return SafeArea(
      bottom: false,
      child: ResponsiveBody(
        maxWidth: 600,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 130),
          children: [
            Text('Profil', style: AppTypography.title(size: 26)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        AppConstants.appName,
                        style: AppTypography.title(color: Colors.white, size: 28)
                            .copyWith(letterSpacing: 3),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppConstants.tagline,
                    style: AppTypography.body(color: Colors.white.withAlpha(190)),
                  ),
                  const SizedBox(height: 18),
                  Container(height: 1, color: AppColors.gold.withAlpha(110)),
                  const SizedBox(height: 14),
                  Text(
                    AppConstants.description,
                    style: AppTypography.caption(color: Colors.white.withAlpha(170)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('PENGATURAN', style: AppTypography.label()),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.payments_rounded,
                    label: 'Mata uang',
                    value: '${AppConstants.currencyCode} (Rp)',
                  ),
                  const Divider(height: 1, indent: 60, color: AppColors.border),
                  _InfoRow(
                    icon: Icons.receipt_long_rounded,
                    label: 'Jumlah transaksi',
                    value: '$count',
                  ),
                  const Divider(height: 1, indent: 60, color: AppColors.border),
                  _InfoRow(
                    icon: Icons.verified_rounded,
                    label: 'Versi aplikasi',
                    value: AppConstants.version,
                  ),
                  const Divider(height: 1, indent: 60, color: AppColors.border),
                  _InfoRow(
                    icon: Icons.info_outline_rounded,
                    label: 'Tentang aplikasi',
                    trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: AppConstants.appName,
                      applicationVersion: AppConstants.version,
                      applicationLegalese: AppConstants.tagline,
                      children: [
                        const SizedBox(height: 12),
                        Text(AppConstants.description, style: AppTypography.body()),
                        const SizedBox(height: 8),
                        Text(
                          'Dibuat dengan Flutter, Provider, SharedPreferences, dan fl_chart.',
                          style: AppTypography.caption(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('ZONA BERBAHAYA', style: AppTypography.label()),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _clearAll(context),
              icon: const Icon(Icons.delete_sweep_rounded),
              label: const Text('Hapus Semua Data Transaksi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.expense,
                side: const BorderSide(color: AppColors.expense),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.sand,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 18, color: AppColors.navy2),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: AppTypography.body())),
            if (value != null) Text(value!, style: AppTypography.bodyStrong()),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
