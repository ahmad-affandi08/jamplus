import 'package:flutter/material.dart';

import 'routing/app_router.dart';
import 'routing/route_names.dart';
import 'theme/app_theme.dart';

class JamPlusApp extends StatelessWidget {
  const JamPlusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JamPlus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: RouteNames.shell,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
