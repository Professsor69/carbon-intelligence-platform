class CarbonPriceMetric {
  final String region;
  final String pricingScheme;
  final double pricePerTco2e;
  final String currency;
  final double priceUsd;
  final double change24hPercent;
  final String volatilityIndex;
  final DateTime lastRefreshedAt;
  final bool isStale24h;
  final double scope1TaxRateUsd;
  final double scope2SurchargeRateUsd;
  final double scope3RiskRateUsd;

  CarbonPriceMetric({
    required this.region,
    required this.pricingScheme,
    required this.pricePerTco2e,
    required this.currency,
    required this.priceUsd,
    required this.change24hPercent,
    required this.volatilityIndex,
    required this.lastRefreshedAt,
    required this.isStale24h,
    required this.scope1TaxRateUsd,
    required this.scope2SurchargeRateUsd,
    required this.scope3RiskRateUsd,
  });

  factory CarbonPriceMetric.fromJson(Map<String, dynamic> json) {
    return CarbonPriceMetric(
      region: json['region'] ?? 'GLOBAL',
      pricingScheme: json['pricing_scheme'] ?? 'Global Voluntary Carbon Market Benchmark',
      pricePerTco2e: (json['price_per_tco2e'] as num?)?.toDouble() ?? 28.50,
      currency: json['currency'] ?? 'USD',
      priceUsd: (json['price_usd'] as num?)?.toDouble() ?? 28.50,
      change24hPercent: (json['change_24h_percent'] as num?)?.toDouble() ?? 0.0,
      volatilityIndex: json['volatility_index'] ?? 'Moderate',
      lastRefreshedAt: json['last_refreshed_at'] != null
          ? DateTime.tryParse(json['last_refreshed_at']) ?? DateTime.now()
          : DateTime.now(),
      isStale24h: json['is_stale_24h'] ?? false,
      scope1TaxRateUsd: (json['scope1_tax_rate_usd'] as num?)?.toDouble() ?? 28.50,
      scope2SurchargeRateUsd: (json['scope2_surcharge_rate_usd'] as num?)?.toDouble() ?? 8.50,
      scope3RiskRateUsd: (json['scope3_risk_rate_usd'] as num?)?.toDouble() ?? 5.70,
    );
  }
}

class MonthlyCorrelationDataPoint {
  final String monthKey;
  final String monthLabel;
  final int year;
  final int monthNumber;
  final double totalEmissionsTco2e;
  final double scope1Tco2e;
  final double scope2Tco2e;
  final double scope3Tco2e;
  final double carbonTaxScope1Usd;
  final double energySurchargeScope2Usd;
  final double supplyChainRiskScope3Usd;
  final double totalFinancialCostUsd;
  final double effectivePricePerTco2eUsd;
  final double? costVariancePercent;
  final double? correlationCoefficient;

  MonthlyCorrelationDataPoint({
    required this.monthKey,
    required this.monthLabel,
    required this.year,
    required this.monthNumber,
    required this.totalEmissionsTco2e,
    required this.scope1Tco2e,
    required this.scope2Tco2e,
    required this.scope3Tco2e,
    required this.carbonTaxScope1Usd,
    required this.energySurchargeScope2Usd,
    required this.supplyChainRiskScope3Usd,
    required this.totalFinancialCostUsd,
    required this.effectivePricePerTco2eUsd,
    this.costVariancePercent,
    this.correlationCoefficient,
  });

  factory MonthlyCorrelationDataPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyCorrelationDataPoint(
      monthKey: json['month_key'] ?? json['month'] ?? '',
      monthLabel: json['month_label'] ?? '',
      year: json['year'] ?? 2026,
      monthNumber: json['month_number'] ?? 1,
      totalEmissionsTco2e: (json['total_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope1Tco2e: (json['scope1_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope2Tco2e: (json['scope2_tco2e'] as num?)?.toDouble() ?? 0.0,
      scope3Tco2e: (json['scope3_tco2e'] as num?)?.toDouble() ?? 0.0,
      carbonTaxScope1Usd: (json['direct_tax_liability_usd'] ?? json['carbon_tax_scope1_usd'] as num?)?.toDouble() ?? 0.0,
      energySurchargeScope2Usd: (json['energy_surcharge_cost_usd'] ?? json['energy_surcharge_scope2_usd'] as num?)?.toDouble() ?? 0.0,
      supplyChainRiskScope3Usd: (json['supply_chain_exposure_usd'] ?? json['supply_chain_risk_scope3_usd'] as num?)?.toDouble() ?? 0.0,
      totalFinancialCostUsd: (json['total_financial_cost_usd'] as num?)?.toDouble() ?? 0.0,
      effectivePricePerTco2eUsd: (json['carbon_price_per_tco2e'] ?? json['effective_price_per_tco2e_usd'] as num?)?.toDouble() ?? 0.0,
      costVariancePercent: (json['cost_variance_percent'] as num?)?.toDouble(),
      correlationCoefficient: (json['correlation_coefficient'] as num?)?.toDouble(),
    );
  }
}

class FinancialSummaryMetrics {
  final double totalEmissions12mTco2e;
  final double totalFinancialLiability12mUsd;
  final double annualizedProjectedCostUsd;
  final double averageMonthlyCostUsd;
  final String highestCostMonth;
  final double highestCostAmountUsd;
  final double yoyChangePercent;
  final double effectiveCarbonPriceUsd;
  final double potentialSavings20pctReduction;
  final double potentialSavings30pctReduction;
  final double potentialSavings50pctReduction;
  final String dataRefreshStatus;

  FinancialSummaryMetrics({
    required this.totalEmissions12mTco2e,
    required this.totalFinancialLiability12mUsd,
    required this.annualizedProjectedCostUsd,
    required this.averageMonthlyCostUsd,
    required this.highestCostMonth,
    required this.highestCostAmountUsd,
    required this.yoyChangePercent,
    required this.effectiveCarbonPriceUsd,
    required this.potentialSavings20pctReduction,
    required this.potentialSavings30pctReduction,
    required this.potentialSavings50pctReduction,
    required this.dataRefreshStatus,
  });

  factory FinancialSummaryMetrics.fromJson(Map<String, dynamic> json) {
    return FinancialSummaryMetrics(
      totalEmissions12mTco2e: (json['total_emissions_12m_tco2e'] as num?)?.toDouble() ?? 0.0,
      totalFinancialLiability12mUsd: (json['total_financial_liability_12m_usd'] as num?)?.toDouble() ?? 0.0,
      annualizedProjectedCostUsd: (json['annualized_projected_cost_usd'] as num?)?.toDouble() ?? 0.0,
      averageMonthlyCostUsd: (json['average_monthly_cost_usd'] as num?)?.toDouble() ?? 0.0,
      highestCostMonth: json['highest_cost_month'] ?? 'N/A',
      highestCostAmountUsd: (json['highest_cost_amount_usd'] as num?)?.toDouble() ?? 0.0,
      yoyChangePercent: (json['yoy_change_percent'] as num?)?.toDouble() ?? 0.0,
      effectiveCarbonPriceUsd: (json['effective_carbon_price_usd'] as num?)?.toDouble() ?? 0.0,
      potentialSavings20pctReduction: (json['potential_savings_20pct_reduction'] as num?)?.toDouble() ?? 0.0,
      potentialSavings30pctReduction: (json['potential_savings_30pct_reduction'] as num?)?.toDouble() ?? 0.0,
      potentialSavings50pctReduction: (json['potential_savings_50pct_reduction'] as num?)?.toDouble() ?? 0.0,
      dataRefreshStatus: json['data_refresh_status'] ?? 'Refreshed within 24h',
    );
  }
}

class FinancialCorrelationResponse {
  final String organizationId;
  final String organizationName;
  final String region;
  final CarbonPriceMetric pricingMetric;
  final List<MonthlyCorrelationDataPoint> timeSeries;
  final FinancialSummaryMetrics summary;

  FinancialCorrelationResponse({
    required this.organizationId,
    required this.organizationName,
    required this.region,
    required this.pricingMetric,
    required this.timeSeries,
    required this.summary,
  });

  factory FinancialCorrelationResponse.fromJson(Map<String, dynamic> json) {
    return FinancialCorrelationResponse(
      organizationId: json['organization_id'] ?? '',
      organizationName: json['organization_name'] ?? 'Enterprise',
      region: json['region'] ?? 'GLOBAL',
      pricingMetric: CarbonPriceMetric.fromJson(json['pricing_metric'] ?? {}),
      timeSeries: (json['time_series'] as List<dynamic>? ?? [])
          .map((item) => MonthlyCorrelationDataPoint.fromJson(item as Map<String, dynamic>))
          .toList(),
      summary: FinancialSummaryMetrics.fromJson(json['summary'] ?? {}),
    );
  }
}

class ScenarioSimulationResult {
  final double reductionPercentage;
  final String region;
  final double effectivePricePerTco2eUsd;
  final double baselineEmissionsTco2e;
  final double baselineAnnualCostUsd;
  final double targetEmissionsTco2e;
  final double projectedAnnualCostUsd;
  final double annualFinancialSavingsUsd;
  final double monthlyFinancialSavingsUsd;

  ScenarioSimulationResult({
    required this.reductionPercentage,
    required this.region,
    required this.effectivePricePerTco2eUsd,
    required this.baselineEmissionsTco2e,
    required this.baselineAnnualCostUsd,
    required this.targetEmissionsTco2e,
    required this.projectedAnnualCostUsd,
    required this.annualFinancialSavingsUsd,
    required this.monthlyFinancialSavingsUsd,
  });

  factory ScenarioSimulationResult.fromJson(Map<String, dynamic> json) {
    final annualSavings = (json['estimated_annual_savings_usd'] ?? json['annual_financial_savings_usd'] as num?)?.toDouble() ?? 0.0;
    return ScenarioSimulationResult(
      reductionPercentage: (json['reduction_percentage'] as num?)?.toDouble() ?? 0.0,
      region: json['region'] ?? 'GLOBAL',
      effectivePricePerTco2eUsd: (json['carbon_price_used'] ?? json['effective_price_per_tco2e_usd'] as num?)?.toDouble() ?? 0.0,
      baselineEmissionsTco2e: (json['baseline_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      baselineAnnualCostUsd: (json['baseline_financial_cost_usd'] ?? json['baseline_annual_cost_usd'] as num?)?.toDouble() ?? 0.0,
      targetEmissionsTco2e: (json['simulated_emissions_tco2e'] ?? json['target_emissions_tco2e'] as num?)?.toDouble() ?? 0.0,
      projectedAnnualCostUsd: (json['simulated_financial_cost_usd'] ?? json['projected_annual_cost_usd'] as num?)?.toDouble() ?? 0.0,
      annualFinancialSavingsUsd: annualSavings,
      monthlyFinancialSavingsUsd: (json['monthly_financial_savings_usd'] as num?)?.toDouble() ?? (annualSavings / 12.0),
    );
  }
}
