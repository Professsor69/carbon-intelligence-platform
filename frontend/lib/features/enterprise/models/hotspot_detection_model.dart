import 'package:flutter/material.dart';

class ActivityBreakdownModel {
  final String activityName;
  final String category;
  final String scope;
  final double emissionsTco2e;
  final double percentageOfDepartment;
  final int activityCount;
  final String recommendedAction;

  ActivityBreakdownModel({
    required this.activityName,
    required this.category,
    required this.scope,
    required this.emissionsTco2e,
    required this.percentageOfDepartment,
    this.activityCount = 1,
    required this.recommendedAction,
  });

  factory ActivityBreakdownModel.fromJson(Map<String, dynamic> json) {
    return ActivityBreakdownModel(
      activityName: json['activity_name'] as String? ?? 'Operational Activity',
      category: json['category'] as String? ?? 'General',
      scope: json['scope'] as String? ?? 'Scope 1',
      emissionsTco2e: (json['emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      percentageOfDepartment: (json['percentage_of_department'] as num?)?.toDouble() ?? 0.0,
      activityCount: json['activity_count'] as int? ?? 1,
      recommendedAction: json['recommended_action'] as String? ??
          'Install IoT sub-metering and conduct engineering efficiency audit.',
    );
  }
}

class DepartmentHotspotModel {
  final int rank;
  final bool isTop3Hotspot;
  final String? hotspotBadge;
  final String department;
  final String? facility;
  final double totalEmissionsTco2e;
  final double percentageOfTotal;
  final double scope1Tco2e;
  final double scope2Tco2e;
  final double scope3Tco2e;
  final int activityCount;
  final String intensityLevel; // "critical", "high", "medium", "low"
  final double intensityScore; // 0.0 to 1.0
  final String topContributingActivity;
  final List<ActivityBreakdownModel> activitiesBreakdown;

  DepartmentHotspotModel({
    required this.rank,
    required this.isTop3Hotspot,
    this.hotspotBadge,
    required this.department,
    this.facility,
    required this.totalEmissionsTco2e,
    required this.percentageOfTotal,
    required this.scope1Tco2e,
    required this.scope2Tco2e,
    required this.scope3Tco2e,
    required this.activityCount,
    required this.intensityLevel,
    required this.intensityScore,
    required this.topContributingActivity,
    this.activitiesBreakdown = const [],
  });

  Color get intensityColor {
    switch (intensityLevel.toLowerCase()) {
      case 'critical':
        return const Color(0xFFDC2626); // Crimson Red
      case 'high':
        return const Color(0xFFEA580C); // Vivid Orange
      case 'medium':
        return const Color(0xFFD97706); // Amber
      default:
        return const Color(0xFF059669); // Emerald
    }
  }

  Color get intensityBgColor {
    switch (intensityLevel.toLowerCase()) {
      case 'critical':
        return const Color(0xFFFEF2F2);
      case 'high':
        return const Color(0xFFFFF7ED);
      case 'medium':
        return const Color(0xFFFEFCE8);
      default:
        return const Color(0xFFECFDF5);
    }
  }

  factory DepartmentHotspotModel.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['activities_breakdown'] as List<dynamic>? ?? [];
    return DepartmentHotspotModel(
      rank: json['rank'] as int? ?? 1,
      isTop3Hotspot: json['is_top_3_hotspot'] as bool? ?? false,
      hotspotBadge: json['hotspot_badge'] as String?,
      department: json['department'] as String? ?? 'Department',
      facility: json['facility'] as String?,
      totalEmissionsTco2e: (json['total_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      percentageOfTotal: (json['percentage_of_total'] as num?)?.toDouble() ?? 0.0,
      scope1Tco2e: (json['scope1_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2Tco2e: (json['scope2_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope3Tco2e: (json['scope3_tco2e'] as num?)?.toDouble() ?? 0.0,
      activityCount: json['activity_count'] as int? ?? 0,
      intensityLevel: json['intensity_level'] as String? ?? 'low',
      intensityScore: (json['intensity_score'] as num?)?.toDouble() ?? 0.0,
      topContributingActivity: json['top_contributing_activity'] as String? ?? 'Activity',
      activitiesBreakdown: rawBreakdown
          .map((e) => ActivityBreakdownModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HotspotAnalysisModel {
  final double totalEnterpriseEmissionsTco2e;
  final int totalDepartmentsAnalyzed;
  final List<DepartmentHotspotModel> top3Hotspots;
  final List<DepartmentHotspotModel> allDepartmentsRanked;
  final double analysisExecutionTimeMs;
  final Map<String, double> scopeBreakdown;
  final String period;
  final bool hasData;

  HotspotAnalysisModel({
    required this.totalEnterpriseEmissionsTco2e,
    required this.totalDepartmentsAnalyzed,
    required this.top3Hotspots,
    required this.allDepartmentsRanked,
    required this.analysisExecutionTimeMs,
    required this.scopeBreakdown,
    this.period = '2026',
    this.hasData = true,
  });

  factory HotspotAnalysisModel.fromJson(Map<String, dynamic> json) {
    final rawTop3 = json['top_3_hotspots'] as List<dynamic>? ?? [];
    final rawAll = json['all_departments_ranked'] as List<dynamic>? ?? [];
    final rawScopes = json['scope_breakdown'] as Map<String, dynamic>? ?? {};

    return HotspotAnalysisModel(
      totalEnterpriseEmissionsTco2e:
          (json['total_enterprise_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      totalDepartmentsAnalyzed: json['total_departments_analyzed'] as int? ?? 0,
      top3Hotspots: rawTop3
          .map((e) => DepartmentHotspotModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      allDepartmentsRanked: rawAll
          .map((e) => DepartmentHotspotModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      analysisExecutionTimeMs:
          (json['analysis_execution_time_ms'] as num?)?.toDouble() ?? 0.0,
      scopeBreakdown: rawScopes.map(
        (key, value) => MapEntry(key, (value as num).toDouble()),
      ),
      period: json['period'] as String? ?? '2026',
      hasData: json['has_data'] as bool? ?? true,
    );
  }
}

class CsvUploadResultModel {
  final int recordsUploaded;
  final int departmentsCount;
  final double totalEmissionsTco2e;
  final String message;

  CsvUploadResultModel({
    required this.recordsUploaded,
    required this.departmentsCount,
    required this.totalEmissionsTco2e,
    required this.message,
  });

  factory CsvUploadResultModel.fromJson(Map<String, dynamic> json) {
    return CsvUploadResultModel(
      recordsUploaded: json['records_uploaded'] as int? ?? 0,
      departmentsCount: json['departments_count'] as int? ?? 0,
      totalEmissionsTco2e: (json['total_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      message: json['message'] as String? ?? 'Upload completed',
    );
  }
}
