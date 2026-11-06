/// Phase 3 — Canonical Auditable Emissions Ledger Model
class EmissionsLedgerEntryModel {
  final String id;
  final String organizationId;
  final String? unitId;
  final String? activityRecordId;
  final String scope; // SCOPE_1, SCOPE_2_LOCATION, SCOPE_2_MARKET, SCOPE_3
  final String category;
  final String? subcategory;
  final double originalQuantity;
  final String originalUnit;
  final double normalizedQuantity;
  final String normalizedUnit;
  final String emissionFactorId;
  final String emissionFactorVersion;
  final double emissionFactorValue;
  final String factorSource;
  final String factorGeography;
  final String gwpVersion;
  final double? co2Kg;
  final double? ch4Kg;
  final double? n2oKg;
  final Map<String, dynamic>? gasEmissions;
  final double emissionsKgCo2e;
  final double emissionsTco2e;
  final String calculationMethod;
  final String? marketBasedInstrument;
  final String? marketBasedEvidenceUrl;
  final String reportingPeriod;
  final String? activityDate;
  final bool isVerified;
  final bool isOfficialInventory;
  final bool isSuperseded;
  final String? supersededById;
  final String? recalculationReason;
  final Map<String, dynamic>? calculationProvenance;
  final String? createdAt;

  EmissionsLedgerEntryModel({
    required this.id,
    required this.organizationId,
    this.unitId,
    this.activityRecordId,
    required this.scope,
    required this.category,
    this.subcategory,
    required this.originalQuantity,
    required this.originalUnit,
    required this.normalizedQuantity,
    required this.normalizedUnit,
    required this.emissionFactorId,
    required this.emissionFactorVersion,
    required this.emissionFactorValue,
    required this.factorSource,
    required this.factorGeography,
    required this.gwpVersion,
    this.co2Kg,
    this.ch4Kg,
    this.n2oKg,
    this.gasEmissions,
    required this.emissionsKgCo2e,
    required this.emissionsTco2e,
    required this.calculationMethod,
    this.marketBasedInstrument,
    this.marketBasedEvidenceUrl,
    required this.reportingPeriod,
    this.activityDate,
    required this.isVerified,
    required this.isOfficialInventory,
    required this.isSuperseded,
    this.supersededById,
    this.recalculationReason,
    this.calculationProvenance,
    this.createdAt,
  });

  factory EmissionsLedgerEntryModel.fromJson(Map<String, dynamic> json) {
    return EmissionsLedgerEntryModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      unitId: json['unit_id'] as String?,
      activityRecordId: json['activity_record_id'] as String?,
      scope: json['scope'] as String? ?? 'SCOPE_1',
      category: json['category'] as String? ?? '',
      subcategory: json['subcategory'] as String?,
      originalQuantity: (json['original_quantity'] as num?)?.toDouble() ?? 0.0,
      originalUnit: json['original_unit'] as String? ?? '',
      normalizedQuantity: (json['normalized_quantity'] as num?)?.toDouble() ?? 0.0,
      normalizedUnit: json['normalized_unit'] as String? ?? '',
      emissionFactorId: json['emission_factor_id'] as String? ?? '',
      emissionFactorVersion: json['emission_factor_version'] as String? ?? '',
      emissionFactorValue: (json['emission_factor_value'] as num?)?.toDouble() ?? 0.0,
      factorSource: json['factor_source'] as String? ?? '',
      factorGeography: json['factor_geography'] as String? ?? '',
      gwpVersion: json['gwp_version'] as String? ?? 'AR6',
      co2Kg: (json['co2_kg'] as num?)?.toDouble(),
      ch4Kg: (json['ch4_kg'] as num?)?.toDouble(),
      n2oKg: (json['n2o_kg'] as num?)?.toDouble(),
      gasEmissions: json['gas_emissions'] != null
          ? Map<String, dynamic>.from(json['gas_emissions'] as Map)
          : null,
      emissionsKgCo2e: (json['emissions_kg_co2e'] as num?)?.toDouble() ?? 0.0,
      emissionsTco2e: (json['emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      calculationMethod: json['calculation_method'] as String? ?? 'DETERMINISTIC_FACTOR',
      marketBasedInstrument: json['market_based_instrument'] as String?,
      marketBasedEvidenceUrl: json['market_based_evidence_url'] as String?,
      reportingPeriod: json['reporting_period'] as String? ?? '',
      activityDate: json['activity_date'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      isOfficialInventory: json['is_official_inventory'] as bool? ?? true,
      isSuperseded: json['is_superseded'] as bool? ?? false,
      supersededById: json['superseded_by_id'] as String?,
      recalculationReason: json['recalculation_reason'] as String?,
      calculationProvenance: json['calculation_provenance'] != null
          ? Map<String, dynamic>.from(json['calculation_provenance'] as Map)
          : null,
      createdAt: json['created_at'] as String?,
    );
  }
}

/// Organization Emissions Summary Aggregation
class EmissionsSummaryModel {
  final String organizationId;
  final String? reportingPeriod;
  final String consolidationMethod;
  final double totalEmissionsLocationTco2e;
  final double totalEmissionsMarketTco2e;
  final double scope1Tco2e;
  final double scope2LocationTco2e;
  final double scope2MarketTco2e;
  final double scope3Tco2e;
  final Map<String, double> scope1Breakdown;
  final Map<String, double> scope2LocationBreakdown;
  final Map<String, double> scope3Breakdown;
  final String calculatedAt;

  EmissionsSummaryModel({
    required this.organizationId,
    this.reportingPeriod,
    required this.consolidationMethod,
    required this.totalEmissionsLocationTco2e,
    required this.totalEmissionsMarketTco2e,
    required this.scope1Tco2e,
    required this.scope2LocationTco2e,
    required this.scope2MarketTco2e,
    required this.scope3Tco2e,
    required this.scope1Breakdown,
    required this.scope2LocationBreakdown,
    required this.scope3Breakdown,
    required this.calculatedAt,
  });

  factory EmissionsSummaryModel.fromJson(Map<String, dynamic> json) {
    Map<String, double> parseMap(dynamic map) {
      if (map == null || map is! Map) return {};
      return map.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
    }

    return EmissionsSummaryModel(
      organizationId: json['organization_id'] as String? ?? '',
      reportingPeriod: json['reporting_period'] as String?,
      consolidationMethod: json['consolidation_method'] as String? ?? 'OPERATIONAL_CONTROL',
      totalEmissionsLocationTco2e: ((json['total_emissions_location_tco2e'] ?? json['total_emissions_location_based_tco2e']) as num?)?.toDouble() ?? 0.0,
      totalEmissionsMarketTco2e: ((json['total_emissions_market_tco2e'] ?? json['total_emissions_market_based_tco2e']) as num?)?.toDouble() ?? 0.0,
      scope1Tco2e: (json['scope1_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2LocationTco2e: (json['scope2_location_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2MarketTco2e: (json['scope2_market_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope3Tco2e: (json['scope3_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope1Breakdown: parseMap(json['scope1_breakdown']),
      scope2LocationBreakdown: parseMap(json['scope2_location_breakdown'] ?? json['scope2_breakdown']),
      scope3Breakdown: parseMap(json['scope3_breakdown']),
      calculatedAt: json['calculated_at'] as String? ?? DateTime.now().toIso8601String(),
    );
  }
}

/// Scope 2 Dual-Reporting Independent Comparison Model
class Scope2ComparisonModel {
  final String? reportingPeriod;
  final String organizationId;
  final double locationBasedTco2e;
  final double marketBasedTco2e;
  final double varianceTco2e;
  final double variancePercentage;
  final List<String> instrumentsUsed;
  final int marketInstrumentsCount;
  final String methodologyNotes;

  Scope2ComparisonModel({
    this.reportingPeriod,
    required this.organizationId,
    required this.locationBasedTco2e,
    required this.marketBasedTco2e,
    required this.varianceTco2e,
    required this.variancePercentage,
    required this.instrumentsUsed,
    required this.marketInstrumentsCount,
    required this.methodologyNotes,
  });

  factory Scope2ComparisonModel.fromJson(Map<String, dynamic> json) {
    return Scope2ComparisonModel(
      reportingPeriod: json['reporting_period'] as String?,
      organizationId: json['organization_id'] as String? ?? '',
      locationBasedTco2e: (json['location_based_tco2e'] as num?)?.toDouble() ?? 0.0,
      marketBasedTco2e: (json['market_based_tco2e'] as num?)?.toDouble() ?? 0.0,
      varianceTco2e: (json['variance_tco2e'] as num?)?.toDouble() ?? 0.0,
      variancePercentage: (json['variance_percentage'] as num?)?.toDouble() ?? 0.0,
      instrumentsUsed: ((json['instruments_used'] ?? json['active_market_instruments']) as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      marketInstrumentsCount: json['market_instruments_count'] as int? ?? 0,
      methodologyNotes: json['methodology_notes'] as String? ?? '',
    );
  }
}

/// Calculation Run Audit Record Model
class CalculationRunModel {
  final String id;
  final String organizationId;
  final String reportingPeriod;
  final String scope;
  final String consolidationMethod;
  final String gwpVersion;
  final int totalActivitiesProcessed;
  final double totalEmissionsTco2e;
  final double scope1Tco2e;
  final double scope2LocationTco2e;
  final double scope2MarketTco2e;
  final double scope3Tco2e;
  final String status;
  final List<dynamic>? warnings;
  final String? executionNotes;
  final String? createdAt;

  CalculationRunModel({
    required this.id,
    required this.organizationId,
    required this.reportingPeriod,
    required this.scope,
    required this.consolidationMethod,
    required this.gwpVersion,
    required this.totalActivitiesProcessed,
    required this.totalEmissionsTco2e,
    required this.scope1Tco2e,
    required this.scope2LocationTco2e,
    required this.scope2MarketTco2e,
    required this.scope3Tco2e,
    required this.status,
    this.warnings,
    this.executionNotes,
    this.createdAt,
  });

  factory CalculationRunModel.fromJson(Map<String, dynamic> json) {
    return CalculationRunModel(
      id: json['id'] as String? ?? '',
      organizationId: json['organization_id'] as String? ?? '',
      reportingPeriod: json['reporting_period'] as String? ?? '',
      scope: json['scope'] as String? ?? 'ALL',
      consolidationMethod: json['consolidation_method'] as String? ?? 'OPERATIONAL_CONTROL',
      gwpVersion: json['gwp_version'] as String? ?? 'AR6',
      totalActivitiesProcessed: json['total_activities_processed'] as int? ?? 0,
      totalEmissionsTco2e: (json['total_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope1Tco2e: (json['scope1_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2LocationTco2e: (json['scope2_location_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2MarketTco2e: (json['scope2_market_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope3Tco2e: (json['scope3_tco2e'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'SUCCESS',
      warnings: json['warnings'] as List<dynamic>?,
      executionNotes: json['execution_notes'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}
