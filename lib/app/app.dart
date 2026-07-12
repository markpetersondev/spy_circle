import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../theme/app_theme.dart';
import 'router.dart';

class SpyCircleApp extends StatelessWidget {
  const SpyCircleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: onGenerateRoute,
    );
  }
}
