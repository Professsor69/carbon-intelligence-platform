import 'package:flutter/material.dart';

class PersonalActivityModel {
  final String id;
  final String userId;
  final DateTime activityDate;
  final String category;
  final String activityType;
  final double amount;
  final String unit;
  final String? emissionFactorId;
  final double calculatedEmissionsKg;
  final Map<String, dynamic>? activityMetadata;
  final DateTime createdAt;
  final DateTime updatedAt;

  PersonalActivityModel({
    required this.id,
    required this.userId,
    required this.activityDate,
    required this.category,
    required this.activityType,
    required this.amount,
    required this.unit,
    this.emissionFactorId,
    required this.calculatedEmissionsKg,
    this.activityMetadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PersonalActivityModel.fromJson(Map<String, dynamic> json) {
    return PersonalActivityModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      activityDate: DateTime.parse(json['activity_date'] as String),
      category: json['category'] as String,
      activityType: json['activity_type'] as String,
      amount: (json['amount'] as num).toDouble(),
      unit: json['unit'] as String,
      emissionFactorId: json['emission_factor_id'] as String?,
      calculatedEmissionsKg: (json['calculated_emissions_kg'] as num).toDouble(),
      activityMetadata: json['activity_metadata'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  String get displayTitle {
    switch (activityType.toLowerCase()) {
      case 'car':
        return 'Car Commute / Travel';
      case 'motorcycle':
        return 'Motorcycle Ride';
      case 'bus':
        return 'Public Transit Bus';
      case 'train':
        return 'Train Transit';
      case 'metro':
        return 'Subway / Metro Transit';
      case 'bicycle':
        return 'Cycling (Zero Emission)';
      case 'walking':
        return 'Walking (Zero Emission)';
      case 'grid_electricity':
      case 'electricity':
        return 'Household Electricity';
      default:
        return activityType.replaceAll('_', ' ').toUpperCase();
    }
  }

  String get displayAmountWithUnit {
    return '${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 1)} $unit';
  }

  String get formattedEmissions {
    return '${calculatedEmissionsKg.toStringAsFixed(2)} kg CO₂e';
  }

  IconData get iconData {
    switch (activityType.toLowerCase()) {
      case 'car':
        return Icons.directions_car_outlined;
      case 'motorcycle':
        return Icons.two_wheeler_outlined;
      case 'bus':
        return Icons.directions_bus_outlined;
      case 'train':
        return Icons.directions_train_outlined;
      case 'metro':
      case 'subway':
        return Icons.subway_outlined;
      case 'bicycle':
        return Icons.pedal_bike_outlined;
      case 'walking':
        return Icons.directions_walk_outlined;
      case 'grid_electricity':
      case 'electricity':
        return Icons.bolt_outlined;
      default:
        return Icons.eco_outlined;
    }
  }

  String get scope {
    if (activityMetadata != null && activityMetadata!['scope'] != null) {
      return activityMetadata!['scope'].toString();
    }
    final t = activityType.toLowerCase();
    if (t == 'grid_electricity' || t == 'electricity') return 'Scope 2';
    if (t == 'bus' || t == 'train' || t == 'metro' || t == 'subway') return 'Scope 3';
    return 'Scope 1';
  }

  String get region {
    if (activityMetadata != null && activityMetadata!['region'] != null) {
      return activityMetadata!['region'].toString();
    }
    return 'GLOBAL';
  }
}
