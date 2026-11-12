class SoftwareMeasurementSnapshot {
  final String id;
  final String resourceId;
  final DateTime timestamp;
  final double cpuUtilizationPct;
  final double memoryUtilizationPct;
  final double storageGb;
  final double dailyComputeKwh;
  final double dailyMemoryKwh;
  final double dailyStorageKwh;
  final double dailyTotalKwh;
  final double pueApplied;
  final double gridEmissionFactorKgPerKwh;
  final double dailyEmissionsKg;
  final double annualEmissionsTco2e;
  final String calculationMethod;
  final bool isLatest;

  const SoftwareMeasurementSnapshot({
    required this.id,
    required this.resourceId,
    required this.timestamp,
    required this.cpuUtilizationPct,
    required this.memoryUtilizationPct,
    required this.storageGb,
    required this.dailyComputeKwh,
    required this.dailyMemoryKwh,
    required this.dailyStorageKwh,
    required this.dailyTotalKwh,
    required this.pueApplied,
    required this.gridEmissionFactorKgPerKwh,
    required this.dailyEmissionsKg,
    required this.annualEmissionsTco2e,
    required this.calculationMethod,
    required this.isLatest,
  });

  factory SoftwareMeasurementSnapshot.fromJson(Map<String, dynamic> json) {
    return SoftwareMeasurementSnapshot(
      id: json['id'] as String? ?? '',
      resourceId: json['resource_id'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      cpuUtilizationPct: (json['cpu_utilization_pct'] as num?)?.toDouble() ?? 0.0,
      memoryUtilizationPct: (json['memory_utilization_pct'] as num?)?.toDouble() ?? 0.0,
      storageGb: (json['storage_gb'] as num?)?.toDouble() ?? 0.0,
      dailyComputeKwh: (json['daily_compute_kwh'] as num?)?.toDouble() ?? 0.0,
      dailyMemoryKwh: (json['daily_memory_kwh'] as num?)?.toDouble() ?? 0.0,
      dailyStorageKwh: (json['daily_storage_kwh'] as num?)?.toDouble() ?? 0.0,
      dailyTotalKwh: (json['daily_total_kwh'] as num?)?.toDouble() ?? 0.0,
      pueApplied: (json['pue_applied'] as num?)?.toDouble() ?? 1.15,
      gridEmissionFactorKgPerKwh:
          (json['grid_emission_factor_kg_per_kwh'] as num?)?.toDouble() ?? 0.436,
      dailyEmissionsKg: (json['daily_emissions_kg'] as num?)?.toDouble() ?? 0.0,
      annualEmissionsTco2e: (json['annual_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      calculationMethod: json['calculation_method'] as String? ?? 'SPECPOWER_CLOUD_PUE_V1',
      isLatest: json['is_latest'] as bool? ?? true,
    );
  }
}

class SoftwareResourceModel {
  final String id;
  final String organizationId;
  final String name;
  final String resourceType;
  final String cloudProvider;
  final String region;
  final int cpuCores;
  final double cpuUtilizationPct;
  final double memoryGb;
  final double memoryUtilizationPct;
  final double storageGb;
  final String storageType;
  final bool isActive;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SoftwareMeasurementSnapshot? latestMeasurement;

  const SoftwareResourceModel({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.resourceType,
    required this.cloudProvider,
    required this.region,
    required this.cpuCores,
    required this.cpuUtilizationPct,
    required this.memoryGb,
    required this.memoryUtilizationPct,
    required this.storageGb,
    required this.storageType,
    required this.isActive,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.latestMeasurement,
  });

  factory SoftwareResourceModel.fromJson(Map<String, dynamic> json) {
    return SoftwareResourceModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      resourceType: json['resource_type'] as String? ?? 'SERVER',
      cloudProvider: json['cloud_provider'] as String? ?? 'AWS',
      region: json['region'] as String? ?? 'us-east-1',
      cpuCores: (json['cpu_cores'] as num?)?.toInt() ?? 4,
      cpuUtilizationPct: (json['cpu_utilization_pct'] as num?)?.toDouble() ?? 40.0,
      memoryGb: (json['memory_gb'] as num?)?.toDouble() ?? 16.0,
      memoryUtilizationPct: (json['memory_utilization_pct'] as num?)?.toDouble() ?? 50.0,
      storageGb: (json['storage_gb'] as num?)?.toDouble() ?? 250.0,
      storageType: json['storage_type'] as String? ?? 'SSD',
      isActive: json['is_active'] as bool? ?? true,
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      latestMeasurement: json['latest_measurement'] != null
          ? SoftwareMeasurementSnapshot.fromJson(
              json['latest_measurement'] as Map<String, dynamic>)
          : null,
    );
  }
}

class MeasurementComparisonModel {
  final String resourceId;
  final String resourceName;
  final double beforeDailyKwh;
  final double afterDailyKwh;
  final double deltaDailyKwh;
  final double beforeAnnualTco2e;
  final double afterAnnualTco2e;
  final double deltaAnnualTco2e;
  final double pctChange;
  final Map<String, dynamic> details;

  const MeasurementComparisonModel({
    required this.resourceId,
    required this.resourceName,
    required this.beforeDailyKwh,
    required this.afterDailyKwh,
    required this.deltaDailyKwh,
    required this.beforeAnnualTco2e,
    required this.afterAnnualTco2e,
    required this.deltaAnnualTco2e,
    required this.pctChange,
    required this.details,
  });

  factory MeasurementComparisonModel.fromJson(Map<String, dynamic> json) {
    return MeasurementComparisonModel(
      resourceId: json['resource_id'] as String? ?? '',
      resourceName: json['resource_name'] as String? ?? '',
      beforeDailyKwh: (json['before_daily_kwh'] as num?)?.toDouble() ?? 0.0,
      afterDailyKwh: (json['after_daily_kwh'] as num?)?.toDouble() ?? 0.0,
      deltaDailyKwh: (json['delta_daily_kwh'] as num?)?.toDouble() ?? 0.0,
      beforeAnnualTco2e: (json['before_annual_tco2e'] as num?)?.toDouble() ?? 0.0,
      afterAnnualTco2e: (json['after_annual_tco2e'] as num?)?.toDouble() ?? 0.0,
      deltaAnnualTco2e: (json['delta_annual_tco2e'] as num?)?.toDouble() ?? 0.0,
      pctChange: (json['pct_change'] as num?)?.toDouble() ?? 0.0,
      details: json['details'] as Map<String, dynamic>? ?? {},
    );
  }
}

class SoftwareFootprintSummaryModel {
  final double totalAnnualTco2e;
  final double totalDailyKwh;
  final double computeEmissionsTco2e;
  final double computeSharePct;
  final double memoryEmissionsTco2e;
  final double memorySharePct;
  final double storageEmissionsTco2e;
  final double storageSharePct;
  final int activeResourcesCount;
  final DateTime? lastSyncTimestamp;
  final String syncStatus;
  final String methodologyNote;

  const SoftwareFootprintSummaryModel({
    required this.totalAnnualTco2e,
    required this.totalDailyKwh,
    required this.computeEmissionsTco2e,
    required this.computeSharePct,
    required this.memoryEmissionsTco2e,
    required this.memorySharePct,
    required this.storageEmissionsTco2e,
    required this.storageSharePct,
    required this.activeResourcesCount,
    this.lastSyncTimestamp,
    required this.syncStatus,
    required this.methodologyNote,
  });

  factory SoftwareFootprintSummaryModel.fromJson(Map<String, dynamic> json) {
    return SoftwareFootprintSummaryModel(
      totalAnnualTco2e: (json['total_annual_tco2e'] as num?)?.toDouble() ?? 0.0,
      totalDailyKwh: (json['total_daily_kwh'] as num?)?.toDouble() ?? 0.0,
      computeEmissionsTco2e: (json['compute_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      computeSharePct: (json['compute_share_pct'] as num?)?.toDouble() ?? 0.0,
      memoryEmissionsTco2e: (json['memory_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      memorySharePct: (json['memory_share_pct'] as num?)?.toDouble() ?? 0.0,
      storageEmissionsTco2e: (json['storage_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      storageSharePct: (json['storage_share_pct'] as num?)?.toDouble() ?? 0.0,
      activeResourcesCount: (json['active_resources_count'] as num?)?.toInt() ?? 0,
      lastSyncTimestamp: json['last_sync_timestamp'] != null
          ? DateTime.tryParse(json['last_sync_timestamp'] as String)
          : null,
      syncStatus: json['sync_status'] as String? ?? 'ACTIVE',
      methodologyNote: json['methodology_note'] as String? ?? '',
    );
  }
}

class HistoricalDataPointModel {
  final String date;
  final double totalTco2e;
  final double computeTco2e;
  final double memoryTco2e;
  final double storageTco2e;

  const HistoricalDataPointModel({
    required this.date,
    required this.totalTco2e,
    required this.computeTco2e,
    required this.memoryTco2e,
    required this.storageTco2e,
  });

  factory HistoricalDataPointModel.fromJson(Map<String, dynamic> json) {
    return HistoricalDataPointModel(
      date: json['date'] as String? ?? '',
      totalTco2e: (json['total_tco2e'] as num?)?.toDouble() ?? 0.0,
      computeTco2e: (json['compute_tco2e'] as num?)?.toDouble() ?? 0.0,
      memoryTco2e: (json['memory_tco2e'] as num?)?.toDouble() ?? 0.0,
      storageTco2e: (json['storage_tco2e'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

