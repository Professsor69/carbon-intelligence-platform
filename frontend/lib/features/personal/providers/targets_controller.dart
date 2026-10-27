import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TargetSettingsModel {
  final int baselineYear;
  final double baselineEmissions;
  final int targetYear;
  final double overallReductionPct; // e.g. -42.0
  final double scope1TargetPct; // e.g. -50.0
  final double scope2TargetPct; // e.g. -45.0
  final double scope3TargetPct; // e.g. -30.0
  final String framework; // e.g. 'SBTi 1.5°C Aligned'
  final bool isConfigured;

  const TargetSettingsModel({
    this.baselineYear = 2019,
    this.baselineEmissions = 13980.0,
    this.targetYear = 2030,
    this.overallReductionPct = -42.0,
    this.scope1TargetPct = -50.0,
    this.scope2TargetPct = -45.0,
    this.scope3TargetPct = -30.0,
    this.framework = 'SBTi 1.5°C Aligned',
    this.isConfigured = true,
  });

  double get targetEmissions {
    final reductionFraction = overallReductionPct.abs() / 100.0;
    return max(0.0, baselineEmissions * (1.0 - reductionFraction));
  }

  double calculateRemainingReduction(double currentEmissions) {
    return max(0.0, currentEmissions - targetEmissions);
  }

  double calculateProgressPct(double currentEmissions) {
    final requiredReduction = baselineEmissions - targetEmissions;
    if (requiredReduction <= 0) return 0.0;
    final achievedReduction = baselineEmissions - currentEmissions;
    return (achievedReduction / requiredReduction).clamp(0.0, 1.0);
  }

  double get timeRemainingYears {
    final now = DateTime.now();
    final remaining = (targetYear - now.year) + (12 - now.month) / 12.0;
    return max(0.1, double.parse(remaining.toStringAsFixed(1)));
  }

  TargetSettingsModel copyWith({
    int? baselineYear,
    double? baselineEmissions,
    int? targetYear,
    double? overallReductionPct,
    double? scope1TargetPct,
    double? scope2TargetPct,
    double? scope3TargetPct,
    String? framework,
    bool? isConfigured,
  }) {
    return TargetSettingsModel(
      baselineYear: baselineYear ?? this.baselineYear,
      baselineEmissions: baselineEmissions ?? this.baselineEmissions,
      targetYear: targetYear ?? this.targetYear,
      overallReductionPct: overallReductionPct ?? this.overallReductionPct,
      scope1TargetPct: scope1TargetPct ?? this.scope1TargetPct,
      scope2TargetPct: scope2TargetPct ?? this.scope2TargetPct,
      scope3TargetPct: scope3TargetPct ?? this.scope3TargetPct,
      framework: framework ?? this.framework,
      isConfigured: isConfigured ?? this.isConfigured,
    );
  }
}

class TargetsController extends StateNotifier<TargetSettingsModel> {
  TargetsController() : super(const TargetSettingsModel());

  void updateTargets({
    required int baselineYear,
    required double baselineEmissions,
    required int targetYear,
    required double overallReductionPct,
    required double scope1TargetPct,
    required double scope2TargetPct,
    required double scope3TargetPct,
    required String framework,
  }) {
    state = TargetSettingsModel(
      baselineYear: baselineYear,
      baselineEmissions: baselineEmissions,
      targetYear: targetYear,
      overallReductionPct: overallReductionPct,
      scope1TargetPct: scope1TargetPct,
      scope2TargetPct: scope2TargetPct,
      scope3TargetPct: scope3TargetPct,
      framework: framework,
      isConfigured: true,
    );
  }

  void loadSampleTargets() {
    state = const TargetSettingsModel(
      baselineYear: 2019,
      baselineEmissions: 13980.0,
      targetYear: 2030,
      overallReductionPct: -42.0,
      scope1TargetPct: -50.0,
      scope2TargetPct: -45.0,
      scope3TargetPct: -30.0,
      framework: 'SBTi 1.5°C Aligned',
      isConfigured: true,
    );
  }

  void clearTargets() {
    state = const TargetSettingsModel(
      baselineYear: 2024,
      baselineEmissions: 0.0,
      targetYear: 2030,
      overallReductionPct: 0.0,
      scope1TargetPct: 0.0,
      scope2TargetPct: 0.0,
      scope3TargetPct: 0.0,
      framework: 'Not Configured',
      isConfigured: false,
    );
  }
}

final targetsProvider = StateNotifierProvider<TargetsController, TargetSettingsModel>((ref) {
  return TargetsController();
});
