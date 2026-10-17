import 'package:flutter/material.dart';

class HotspotActivityBreakdownModel {
  final String activityType;
  final double totalEmissionsKg;
  final double percentage;
  final int activityCount;

  HotspotActivityBreakdownModel({
    required this.activityType,
    required this.totalEmissionsKg,
    required this.percentage,
    required this.activityCount,
  });

  factory HotspotActivityBreakdownModel.fromJson(Map<String, dynamic> json) {
    return HotspotActivityBreakdownModel(
      activityType: json['activity_type'] as String? ?? 'other',
      totalEmissionsKg: (json['total_emissions_kg'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      activityCount: json['activity_count'] as int? ?? 0,
    );
  }
}

class HotspotItemModel {
  final String category;
  final double totalEmissionsKg;
  final double percentage;
  final int activityCount;
  final String trendStatus; // "improving", "stable", "worsening"
  final double trendPercentage;
  final String badgeText;
  final String? topActivityType;
  final List<HotspotActivityBreakdownModel> activitiesBreakdown;

  HotspotItemModel({
    required this.category,
    required this.totalEmissionsKg,
    required this.percentage,
    required this.activityCount,
    required this.trendStatus,
    required this.trendPercentage,
    required this.badgeText,
    this.topActivityType,
    this.activitiesBreakdown = const [],
  });

  Color get badgeBg {
    switch (trendStatus.toLowerCase()) {
      case 'worsening':
        return const Color(0xFFFEE2E2);
      case 'improving':
        return const Color(0xFFD1FAE5);
      default:
        return const Color(0xFFF3F4F6);
    }
  }

  Color get badgeColor {
    switch (trendStatus.toLowerCase()) {
      case 'worsening':
        return const Color(0xFF991B1B);
      case 'improving':
        return const Color(0xFF065F46);
      default:
        return const Color(0xFF4B5563);
    }
  }

  String get displayTitle {
    if (topActivityType != null && topActivityType!.isNotEmpty) {
      final formatted = topActivityType!.replaceAll('_', ' ');
      final cap = formatted[0].toUpperCase() + formatted.substring(1);
      return '$category ($cap)';
    }
    return category;
  }

  factory HotspotItemModel.fromJson(Map<String, dynamic> json) {
    final rawBreakdown = json['activities_breakdown'] as List<dynamic>? ?? [];
    return HotspotItemModel(
      category: json['category'] as String? ?? 'Unknown',
      totalEmissionsKg: (json['total_emissions_kg'] as num?)?.toDouble() ?? 0.0,
      percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      activityCount: json['activity_count'] as int? ?? 0,
      trendStatus: json['trend_status'] as String? ?? 'stable',
      trendPercentage: (json['trend_percentage'] as num?)?.toDouble() ?? 0.0,
      badgeText: json['badge_text'] as String? ?? 'Stable (0.0%)',
      topActivityType: json['top_activity_type'] as String?,
      activitiesBreakdown: rawBreakdown
          .map((e) => HotspotActivityBreakdownModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HotspotsResponseModel {
  final double totalEmissionsKg;
  final int periodDays;
  final List<HotspotItemModel> hotspots;
  final bool hasData;

  HotspotsResponseModel({
    required this.totalEmissionsKg,
    required this.periodDays,
    required this.hotspots,
    required this.hasData,
  });

  factory HotspotsResponseModel.fromJson(Map<String, dynamic> json) {
    final list = (json['hotspots'] as List<dynamic>? ?? [])
        .map((e) => HotspotItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return HotspotsResponseModel(
      totalEmissionsKg: (json['total_emissions_kg'] as num?)?.toDouble() ?? 0.0,
      periodDays: json['period_days'] as int? ?? 30,
      hotspots: list,
      hasData: json['has_data'] as bool? ?? false,
    );
  }

  static HotspotsResponseModel empty() {
    return HotspotsResponseModel(
      totalEmissionsKg: 0.0,
      periodDays: 30,
      hotspots: const [],
      hasData: false,
    );
  }
}
