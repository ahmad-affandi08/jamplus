import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../app/routing/route_names.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/overtime/presentation/screens/overtime_history_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'widgets/jamplus_mark.dart';

final StateProvider<int> appShellTabIndexProvider = StateProvider<int>(
  (Ref ref) => 0,
);

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const List<Widget> _tabs = [
    DashboardScreen(),
    OvertimeHistoryScreen(),
    ReportsScreen(),
    SettingsScreen(),
  ];

  Future<void> _openAddOvertime(BuildContext context, WidgetRef ref) async {
    final Object? result = await Navigator.of(context)
        .pushNamed(RouteNames.addOvertime);
    if (result != true) {
      return;
    }
    notifyOvertimeDataChanged(ref);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan lembur sudah disimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int selectedIndex = ref.watch(appShellTabIndexProvider);

    void selectTab(int index) {
      ref.read(appShellTabIndexProvider.notifier).state = index;
    }

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: _tabs),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddOvertime(context, ref),
        tooltip: 'Tambah lembur',
        child: const Icon(Icons.add_rounded),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            Expanded(
              child: _BottomNavItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Beranda',
                selected: selectedIndex == 0,
                onTap: () => selectTab(0),
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.history_rounded,
                selectedIcon: Icons.history_rounded,
                label: 'Riwayat',
                selected: selectedIndex == 1,
                onTap: () => selectTab(1),
              ),
            ),
            const SizedBox(width: 64),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.bar_chart_outlined,
                selectedIcon: Icons.bar_chart_rounded,
                label: 'Rekap',
                selected: selectedIndex == 2,
                onTap: () => selectTab(2),
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.settings_outlined,
                selectedIcon: Icons.settings_rounded,
                label: 'Pengaturan',
                selected: selectedIndex == 3,
                onTap: () => selectTab(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.appColors;
    final Color color = selected ? colors.primary : colors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? selectedIcon : icon, color: color),
              const SizedBox(height: 2),
              Text(label, style: AppTypography.caption(color)),
            ],
          ),
        ),
      ),
    );
  }
}

class AppShellScaffold extends StatelessWidget {
  const AppShellScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.showLogo = false,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          title: showLogo
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const JamPlusMark(size: 26),
                    const SizedBox(width: AppSpacing.sm),
                    Text(title),
                  ],
                )
              : Text(title),
          floating: true,
          actions: actions,
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontalPhone,
            AppSpacing.lg,
            AppSpacing.pageHorizontalPhone,
            AppSpacing.xl,
          ),
          sliver: SliverToBoxAdapter(child: body),
        ),
      ],
    );
  }
}
