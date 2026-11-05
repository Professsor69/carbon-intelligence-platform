import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_intelligence/features/enterprise/models/hotspot_detection_model.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/widgets/hotspot_drilldown_dialog.dart';
import 'package:carbon_intelligence/features/enterprise/presentation/widgets/heatmap_grid_widget.dart';

void main() {
  group('US-03 Hotspot Detection Model & Criteria Tests', () {
    final sampleHotspotJson = {
      'organization_id': 'org-test',
      'organization_name': 'Acme Enterprise',
      'period': '2026',
      'total_enterprise_emissions_tco2e': 10000.0,
      'total_departments_analyzed': 4,
      'total_activities_recorded': 8,
      'analysis_execution_time_ms': 18.5,
      'scope_breakdown': {'Scope 1': 4270.0, 'Scope 2': 3240.0, 'Scope 3': 2490.0},
      'top_3_hotspots': [
        {
          'rank': 1,
          'is_top_3_hotspot': true,
          'hotspot_badge': '🔥 Top 1 Hotspot (Primary Focus)',
          'department': 'Manufacturing Plant A',
          'facility': 'Munich Gigafactory',
          'total_emissions_tco2e': 3730.0,
          'percentage_of_total': 37.3,
          'scope1_tco2e': 2450.0,
          'scope2_tco2e': 1280.0,
          'scope3_tco2e': 0.0,
          'activity_count': 2,
          'intensity_level': 'critical',
          'intensity_score': 1.0,
          'top_contributing_activity': 'Industrial Gas Turbines',
          'activities_breakdown': [
            {
              'activity_name': 'Industrial Gas Turbines',
              'category': 'Stationary Combustion',
              'scope': 'Scope 1',
              'emissions_tco2e': 2450.0,
              'percentage_of_department': 65.68,
              'recommended_action': 'Upgrade to hydrogen-ready low-NOx microturbines.'
            },
            {
              'activity_name': 'Heavy Machinery Power',
              'category': 'Purchased Electricity',
              'scope': 'Scope 2',
              'emissions_tco2e': 1280.0,
              'percentage_of_department': 34.32,
              'recommended_action': 'Execute VPPA for on-site solar.'
            }
          ]
        },
        {
          'rank': 2,
          'is_top_3_hotspot': true,
          'hotspot_badge': '⚡ Top 2 Hotspot',
          'department': 'Supply Chain Logistics',
          'facility': 'Rotterdam Hub',
          'total_emissions_tco2e': 2800.0,
          'percentage_of_total': 28.0,
          'scope1_tco2e': 1820.0,
          'scope2_tco2e': 0.0,
          'scope3_tco2e': 980.0,
          'activity_count': 2,
          'intensity_level': 'high',
          'intensity_score': 0.75,
          'top_contributing_activity': 'Diesel Heavy Trucks',
          'activities_breakdown': []
        },
        {
          'rank': 3,
          'is_top_3_hotspot': true,
          'hotspot_badge': '⚠️ Top 3 Hotspot',
          'department': 'Enterprise Cloud & Data Centers',
          'facility': 'Frankfurt DC-1',
          'total_emissions_tco2e': 2270.0,
          'percentage_of_total': 22.7,
          'scope1_tco2e': 0.0,
          'scope2_tco2e': 2270.0,
          'scope3_tco2e': 0.0,
          'activity_count': 2,
          'intensity_level': 'high',
          'intensity_score': 0.61,
          'top_contributing_activity': 'Server Computation',
          'activities_breakdown': []
        }
      ],
      'all_departments_ranked': [
        {
          'rank': 1,
          'is_top_3_hotspot': true,
          'hotspot_badge': '🔥 Top 1 Hotspot (Primary Focus)',
          'department': 'Manufacturing Plant A',
          'facility': 'Munich Gigafactory',
          'total_emissions_tco2e': 3730.0,
          'percentage_of_total': 37.3,
          'scope1_tco2e': 2450.0,
          'scope2_tco2e': 1280.0,
          'scope3_tco2e': 0.0,
          'activity_count': 2,
          'intensity_level': 'critical',
          'intensity_score': 1.0,
          'top_contributing_activity': 'Industrial Gas Turbines',
          'activities_breakdown': [
            {
              'activity_name': 'Industrial Gas Turbines',
              'category': 'Stationary Combustion',
              'scope': 'Scope 1',
              'emissions_tco2e': 2450.0,
              'percentage_of_department': 65.68,
              'recommended_action': 'Upgrade to hydrogen-ready low-NOx microturbines.'
            }
          ]
        },
        {
          'rank': 2,
          'is_top_3_hotspot': true,
          'hotspot_badge': '⚡ Top 2 Hotspot',
          'department': 'Supply Chain Logistics',
          'facility': 'Rotterdam Hub',
          'total_emissions_tco2e': 2800.0,
          'percentage_of_total': 28.0,
          'scope1_tco2e': 1820.0,
          'scope2_tco2e': 0.0,
          'scope3_tco2e': 980.0,
          'activity_count': 2,
          'intensity_level': 'high',
          'intensity_score': 0.75,
          'top_contributing_activity': 'Diesel Heavy Trucks',
          'activities_breakdown': []
        },
        {
          'rank': 3,
          'is_top_3_hotspot': true,
          'hotspot_badge': '⚠️ Top 3 Hotspot',
          'department': 'Enterprise Cloud & Data Centers',
          'facility': 'Frankfurt DC-1',
          'total_emissions_tco2e': 2270.0,
          'percentage_of_total': 22.7,
          'scope1_tco2e': 0.0,
          'scope2_tco2e': 2270.0,
          'scope3_tco2e': 0.0,
          'activity_count': 2,
          'intensity_level': 'high',
          'intensity_score': 0.61,
          'top_contributing_activity': 'Server Computation',
          'activities_breakdown': []
        },
        {
          'rank': 4,
          'is_top_3_hotspot': false,
          'hotspot_badge': null,
          'department': 'Facilities HQ Complex',
          'facility': 'Berlin HQ',
          'total_emissions_tco2e': 1200.0,
          'percentage_of_total': 12.0,
          'scope1_tco2e': 480.0,
          'scope2_tco2e': 720.0,
          'scope3_tco2e': 0.0,
          'activity_count': 2,
          'intensity_level': 'medium',
          'intensity_score': 0.32,
          'top_contributing_activity': 'Commercial HVAC',
          'activities_breakdown': []
        }
      ]
    };

    test('AC-01: Correctly identifies and highlights Top 3 departments generating highest emissions', () {
      final analysis = HotspotAnalysisModel.fromJson(sampleHotspotJson);

      expect(analysis.top3Hotspots.length, 3);
      expect(analysis.top3Hotspots[0].department, 'Manufacturing Plant A');
      expect(analysis.top3Hotspots[0].rank, 1);
      expect(analysis.top3Hotspots[0].isTop3Hotspot, isTrue);
      expect(analysis.top3Hotspots[0].hotspotBadge, contains('Top 1'));

      expect(analysis.top3Hotspots[1].department, 'Supply Chain Logistics');
      expect(analysis.top3Hotspots[1].rank, 2);
      expect(analysis.top3Hotspots[1].isTop3Hotspot, isTrue);

      expect(analysis.top3Hotspots[2].department, 'Enterprise Cloud & Data Centers');
      expect(analysis.top3Hotspots[2].rank, 3);
      expect(analysis.top3Hotspots[2].isTop3Hotspot, isTrue);

      // Rank 4 department should NOT be in top 3
      final dept4 = analysis.allDepartmentsRanked.firstWhere((d) => d.rank == 4);
      expect(dept4.isTop3Hotspot, isFalse);
      expect(dept4.department, 'Facilities HQ Complex');
    });

    test('AC-02: Provides detailed breakdown of activities contributing to hotspot emission level', () {
      final analysis = HotspotAnalysisModel.fromJson(sampleHotspotJson);
      final top1 = analysis.top3Hotspots.first;

      expect(top1.activitiesBreakdown.length, 2);
      final act1 = top1.activitiesBreakdown.first;
      expect(act1.activityName, 'Industrial Gas Turbines');
      expect(act1.scope, 'Scope 1');
      expect(act1.emissionsTco2e, 2450.0);
      expect(act1.percentageOfDepartment, 65.68);
      expect(act1.recommendedAction, contains('hydrogen-ready'));
    });

    testWidgets('AC-02 UI: HotspotDrillDownDialog renders contributing activities and mitigation guidance',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final analysis = HotspotAnalysisModel.fromJson(sampleHotspotJson);
      final hotspot = analysis.top3Hotspots.first;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HotspotDrillDownDialog(hotspot: hotspot),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify department header
      expect(find.text('Manufacturing Plant A'), findsWidgets);
      expect(find.textContaining('3,730'), findsWidgets);

      // Verify drill-down activities
      expect(find.text('Industrial Gas Turbines'), findsOneWidget);
      expect(find.text('Heavy Machinery Power'), findsOneWidget);
      expect(find.textContaining('65.7%'), findsOneWidget);
      expect(find.textContaining('hydrogen-ready'), findsOneWidget);
    });

    testWidgets('HeatmapGridWidget renders department cells and triggers onSelectHotspot',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final analysis = HotspotAnalysisModel.fromJson(sampleHotspotJson);
      DepartmentHotspotModel? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HeatmapGridWidget(
              departments: analysis.allDepartmentsRanked,
              onSelectHotspot: (h) => selected = h,
            ),
          ),
        ),
      );

      expect(find.text('Manufacturing Plant A'), findsOneWidget);
      expect(find.text('Supply Chain Logistics'), findsOneWidget);

      // Tap on Manufacturing Plant A cell
      await tester.tap(find.text('Manufacturing Plant A'));
      await tester.pumpAndSettle();

      expect(selected, isNotNull);
      expect(selected?.department, 'Manufacturing Plant A');
    });
  });
}
