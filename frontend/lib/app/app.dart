import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import 'routes.dart';

class CarbonIntelligenceApp extends ConsumerStatefulWidget {
  const CarbonIntelligenceApp({super.key});

  @override
  ConsumerState<CarbonIntelligenceApp> createState() =>
      _CarbonIntelligenceAppState();
}

class _CarbonIntelligenceAppState
    extends ConsumerState<CarbonIntelligenceApp> {
  late final _router = createAppRouter(ref);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Carbon Intelligence',
      debugShowCheckedModeBanner: false,
      theme: CITheme.lightTheme,
      routerConfig: _router,
    );
  }
}

