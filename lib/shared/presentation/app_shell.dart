import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dependencies.dart';
import '../../app/routing/route_names.dart';
import '../../app/theme/app_spacing.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/overtime/presentation/screens/overtime_history_screen.dart';
import '../../features/reports/presentation/screens/reports_screen.dart';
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
  ];

  Future<void> _openAddOvertime(BuildContext context, WidgetRef ref) async {
    final Object? result = await Navigator.of(context)
        .pushNamed(RouteNames.addOvertime);
    if (result == true) {
      notifyOvertimeDataChanged(ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int selectedIndex = ref.watch(appShellTabIndexProvider);
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: _tabs),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddOvertime(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah lembur'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (int index) {
          ref.read(appShellTabIndexProvider.notifier).state = index;
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Rekap',
          ),
        ],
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
            0,
            AppSpacing.pageHorizontalPhone,
            96,
          ),
          sliver: SliverToBoxAdapter(child: body),
        ),
      ],
    );
  }
}
