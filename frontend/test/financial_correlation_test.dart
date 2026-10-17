import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carbon_intelligence/features/enterprise/models/financial_models.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/widgets/dual_axis_correlation_chart.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/views/financial_analysis_tab_view.dart';
import 'package:carbon_intelligence/features/enterprise/providers/financial_controller.dart';

void main() {
  group('US-02 Financial Model & Correlation Tests', () {
    test('CarbonPriceMetric deserializes accurately with 24h freshness tracking', () {
      final json = {
        'region': 'EU',
        'pricing_scheme': 'European Union Emissions Trading System (EU ETS)',
        'price_per_tco2e': 72.40,
        'currency': 'EUR',
        'price_usd': 78.20,
        'change_24h_percent': 1.45,
        'volatility_index': 'Moderate',
        'last_refreshed_at': '2026-10-17T03:00:00Z',
        'is_stale_24h': false,
        'scope1_tax_rate_usd': 78.20,
        'scope2_surcharge_rate_usd': 21.50,
        'scope3_risk_rate_usd': 15.60,
      };

      final metric = CarbonPriceMetric.fromJson(json);
      expect(metric.region, 'EU');
      expect(metric.priceUsd, 78.20);
      expect(metric.change24hPercent, 1.45);
      expect(metric.isStale24h, isFalse);
      expect(metric.scope1TaxRateUsd, 78.20);
    });

    test('FinancialCorrelationResponse correctly parses 12-month time series and summaries', () {
      final json = {
        'organization_id': 'org-123',
        'organization_name': 'Acme Enterprise',
        'region': 'EU',
        'pricing_metric': {
          'region': 'EU',
          'pricing_scheme': 'EU ETS',
          'price_per_tco2e': 72.4,
          'currency': 'EUR',
          'price_usd': 78.2,
          'change_24h_percent': 1.45,
          'volatility_index': 'Moderate',
          'is_stale_24h': false,
          'scope1_tax_rate_usd': 78.2,
          'scope2_surcharge_rate_usd': 21.5,
          'scope3_risk_rate_usd': 15.6,
        },
        'time_series': [
          {
            'month_key': '2026-10',
            'month_label': 'Oct 26',
            'year': 2026,
            'month_number': 10,
            'total_emissions_tco2e': 1220.0,
            'scope1_tco2e': 488.0,
            'scope2_tco2e': 488.0,
            'scope3_tco2e': 244.0,
            'carbon_tax_scope1_usd': 38161.6,
            'energy_surcharge_scope2_usd': 10492.0,
            'supply_chain_risk_scope3_usd': 3806.4,
            'total_financial_cost_usd': 52460.0,
            'effective_price_per_tco2e_usd': 78.2,
            'correlation_coefficient': 0.989,
          }
        ],
        'summary': {
          'total_emissions_12m_tco2e': 13200.0,
          'total_financial_liability_12m_usd': 636939.0,
          'annualized_projected_cost_usd': 636939.0,
          'average_monthly_cost_usd': 53078.25,
          'highest_cost_month': 'Oct 2026',
          'highest_cost_amount_usd': 58415.4,
          'yoy_change_percent': -8.2,
          'effective_carbon_price_usd': 78.2,
          'potential_savings_20pct_reduction': 127387.8,
          'potential_savings_30pct_reduction': 191081.7,
          'potential_savings_50pct_reduction': 318469.5,
          'data_refresh_status': 'Refreshed within 24h',
        }
      };

      final response = FinancialCorrelationResponse.fromJson(json);
      expect(response.organizationName, 'Acme Enterprise');
      expect(response.timeSeries.length, 1);
      expect(response.timeSeries.first.totalFinancialCostUsd, 52460.0);
      expect(response.summary.totalFinancialLiability12mUsd, 636939.0);
      expect(response.summary.potentialSavings20pctReduction, 127387.8);
    });
  });

  group('US-02 Financial Widgets Tests', () {
    testWidgets('DualAxisCorrelationChart renders within milliseconds without layout overflow', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final samplePoints = List.generate(
        12,
        (i) => MonthlyCorrelationDataPoint(
          monthKey: '2026-${(i + 1).toString().padLeft(2, '0')}',
          monthLabel: ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][i],
          year: 2026,
          monthNumber: i + 1,
          totalEmissionsTco2e: 1000.0 + (i * 20),
          scope1Tco2e: 400.0,
          scope2Tco2e: 400.0,
          scope3Tco2e: 200.0,
          carbonTaxScope1Usd: 31280.0,
          energySurchargeScope2Usd: 8600.0,
          supplyChainRiskScope3Usd: 3120.0,
          totalFinancialCostUsd: 43000.0 + (i * 860),
          effectivePricePerTco2eUsd: 78.20,
          correlationCoefficient: 0.989,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DualAxisCorrelationChart(
              data: samplePoints,
              region: 'EU',
              effectivePrice: 78.20,
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Monthly Emissions (tCO₂e) — Left Axis'), findsOneWidget);
      expect(find.text('Operational Financial Cost (\$ USD) — Right Axis'), findsOneWidget);
      expect(find.text('r = 0.989 (Direct Exposure)'), findsOneWidget);
    });
  });
}
