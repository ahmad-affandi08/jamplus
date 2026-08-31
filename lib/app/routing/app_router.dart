import 'package:flutter/material.dart';

import '../../features/overtime/presentation/screens/overtime_detail_screen.dart';
import '../../features/overtime/presentation/screens/overtime_form_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../shared/presentation/app_shell.dart';
import 'route_names.dart';

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.shell:
        return MaterialPageRoute(
          builder: (_) => const AppShell(),
          settings: settings,
        );
      case RouteNames.addOvertime:
        return MaterialPageRoute(
          builder: (_) => const OvertimeFormScreen(),
          settings: settings,
        );
      case RouteNames.editOvertime:
        return MaterialPageRoute(
          builder: (_) =>
              OvertimeFormScreen(entryId: settings.arguments! as int),
          settings: settings,
        );
      case RouteNames.overtimeDetail:
        return MaterialPageRoute(
          builder: (_) =>
              OvertimeDetailScreen(entryId: settings.arguments! as int),
          settings: settings,
        );
      case RouteNames.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const AppShell(),
          settings: settings,
        );
    }
  }
}
