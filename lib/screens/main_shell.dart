import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../widgets/custom_bottom_navigation.dart';
import 'dashboard/dashboard_screen.dart';
import 'profile/profile_screen.dart';
import 'statistics/statistics_screen.dart';
import 'transactions/transaction_screen.dart';

/// Kerangka utama: 4 tab + tombol tambah. IndexedStack menjaga state tiap tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    value: 1,
  );
  late final Animation<double> _fadeAnim =
      CurvedAnimation(parent: _fade, curve: Curves.easeOut);

  void _select(int i) {
    if (i == _index) return;
    setState(() => _index = i);
    _fade.forward(from: 0.2);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: IndexedStack(
          index: _index,
          children: [
            DashboardScreen(onNavigate: _select),
            const TransactionScreen(),
            const StatisticsScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: _index,
        onTap: _select,
        onAdd: () => AppRoutes.openAdd(context),
      ),
    );
  }
}
