import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';

class CarbonIntelligenceApp extends StatelessWidget {
  const CarbonIntelligenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Carbon Intelligence',
      debugShowCheckedModeBanner: false,
      theme: CITheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
