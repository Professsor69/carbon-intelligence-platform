class TodayCarbonModel {
  final DateTime date;
  final double totalEmissionsKg;
  final int activityCount;

  TodayCarbonModel({
    required this.date,
    required this.totalEmissionsKg,
    required this.activityCount,
  });

  factory TodayCarbonModel.fromJson(Map<String, dynamic> json) {
    return TodayCarbonModel(
      date: DateTime.parse(json['date'] as String),
      totalEmissionsKg: (json['total_emissions_kg'] as num).toDouble(),
      activityCount: json['activity_count'] as int,
    );
  }
}

class HistoryDataPointModel {
  final String date;
  final double emissionsKg;

  HistoryDataPointModel({
    required this.date,
    required this.emissionsKg,
  });

  factory HistoryDataPointModel.fromJson(Map<String, dynamic> json) {
    return HistoryDataPointModel(
      date: json['date'] as String,
      emissionsKg: (json['emissions_kg'] as num).toDouble(),
    );
  }
}

class HistoryCarbonModel {
  final List<HistoryDataPointModel> data;
  final double totalEmissionsKg;
  final int days;

  HistoryCarbonModel({
    required this.data,
    required this.totalEmissionsKg,
    required this.days,
  });

  factory HistoryCarbonModel.fromJson(Map<String, dynamic> json) {
    final list = (json['data'] as List<dynamic>)
        .map((e) => HistoryDataPointModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return HistoryCarbonModel(
      data: list,
      totalEmissionsKg: (json['total_emissions_kg'] as num).toDouble(),
      days: json['days'] as int? ?? 7,
    );
  }
}

class BreakdownCarbonModel {
  final double transportation;
  final double electricity;
  final double total;
  final Map<String, double> percentages;

  BreakdownCarbonModel({
    required this.transportation,
    required this.electricity,
    required this.total,
    required this.percentages,
  });

  factory BreakdownCarbonModel.fromJson(Map<String, dynamic> json) {
    final rawPct = json['percentages'] as Map<String, dynamic>? ?? {};
    final pctMap = <String, double>{};
    rawPct.forEach((k, v) {
      pctMap[k] = (v as num).toDouble();
    });

    return BreakdownCarbonModel(
      transportation: (json['transportation'] as num).toDouble(),
      electricity: (json['electricity'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      percentages: pctMap,
    );
  }
}

class EmissionFactorModel {
  final String id;
  final String category;
  final String activityType;
  final String unit;
  final double factor;
  final String factorUnit;
  final String source;
  final String region;

  EmissionFactorModel({
    required this.id,
    required this.category,
    required this.activityType,
    required this.unit,
    required this.factor,
    required this.factorUnit,
    required this.source,
    required this.region,
  });

  factory EmissionFactorModel.fromJson(Map<String, dynamic> json) {
    return EmissionFactorModel(
      id: json['id'] as String,
      category: json['category'] as String,
      activityType: json['activity_type'] as String,
      unit: json['unit'] as String,
      factor: (json['factor'] as num).toDouble(),
      factorUnit: json['factor_unit'] as String,
      source: json['source'] as String,
      region: json['region'] as String,
    );
  }
}
