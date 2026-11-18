import 'package:flutter/foundation.dart';

class ApiEndpoints {
  ApiEndpoints._();

  /// Resolves the base API URL dynamically based on platform and environment:
  /// - Command-line override: --dart-define=API_BASE_URL=http://<host>:8000/api/v1
  /// - Flutter Web: http://localhost:8000/api/v1
  /// - Android Emulator: http://10.0.2.2:8000/api/v1 (10.0.2.2 routes to the host machine's loopback)
  /// - iOS Simulator / Desktop: http://localhost:8000/api/v1
  static String get baseUrl {
    const fromEnv = String.fromEnvironment('API_BASE_URL');
    if (fromEnv.isNotEmpty) {
      return fromEnv;
    }

    if (kIsWeb) {
      return 'http://localhost:8000/api/v1';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }

    return 'http://localhost:8000/api/v1';
  }

  // Auth endpoints
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String registerPersonal = '/auth/register/personal';
  static const String registerEnterprise = '/auth/register/enterprise';
  static const String refresh = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String authMe = '/auth/me';

  // User endpoints
  static const String userMe = '/users/me';

  // Organization endpoints
  static const String organizations = '/organizations';
  static String organization(String id) => '/organizations/$id';
  static String orgMembers(String id) => '/organizations/$id/members';
  static String orgMemberDetail(String id, String memberId) => '/organizations/$id/members/$memberId';
  static String orgInvite(String id) => '/organizations/$id/invite';
  static String orgWorkspaces(String id) => '/organizations/$id/workspaces';
  static String orgUnits(String id) => '/organizations/$id/units';
  static String orgTree(String id) => '/organizations/$id/tree';
  static String orgUnitDetail(String id, String unitId) => '/organizations/$id/units/$unitId';

  // Financial Analysis (US-02 & US-06)
  static const String enterpriseFinancialCorrelation = '/enterprise/financial/correlation';
  static const String enterpriseCarbonPrices = '/enterprise/financial/carbon-prices';
  static const String enterpriseRefreshCarbonPrices = '/enterprise/financial/carbon-prices/refresh';
  static const String enterpriseSimulateCost = '/enterprise/financial/simulate-cost';

  // Emission Hotspot Detection (US-03)
  static const String enterpriseHotspotsAnalysis = '/enterprise/hotspots/analysis';
  static const String enterpriseHotspotsUploadCsv = '/enterprise/hotspots/upload-csv';
  static const String enterpriseHotspotsTemplate = '/enterprise/hotspots/template';
  static const String enterpriseHotspotsSeedSample = '/enterprise/hotspots/seed-sample';

  // Personal What-If Scenario Simulation (US-06-P)
  static const String personalScenariosSimulate = '/personal/scenarios/simulate';
  static const String personalScenarios = '/personal/scenarios';
  static String personalScenarioDelete(String id) => '/personal/scenarios/$id';

  // AI-Driven Recommendations (US-07)
  static const String aiRecommendations = '/ai/recommendations';
  static String aiRecommendationApply(String key) => '/ai/recommendations/$key/apply';
  static String aiRecommendationFeedback(String key) => '/ai/recommendations/$key/feedback';
  static const String aiRecommendationsApplied = '/ai/recommendations/applied';

  // Personal Sustainability Scoring (US-09-P)
  static const String personalSustainabilityScore = '/personal/sustainability-score';

  // Personal Reduction Attribution Tracking (US-10-P)
  static const String personalInitiatives = '/personal/initiatives';
  static String personalInitiativeAttribution(String id) => '/personal/initiatives/$id/attribution';
  static String personalInitiativeStatus(String id) => '/personal/initiatives/$id/status';
  static String personalInitiativeDelete(String id) => '/personal/initiatives/$id';

  // Phase 2: Enterprise Activities & Data Ingestion
  static String orgActivities(String orgId) =>
      orgId.trim().isEmpty ? '/organizations/activities' : '/organizations/$orgId/activities';
  static String orgActivityDetail(String orgId, String activityId) =>
      orgId.trim().isEmpty ? '/organizations/activities/$activityId' : '/organizations/$orgId/activities/$activityId';
  static String orgIngestionUpload(String orgId) =>
      orgId.trim().isEmpty ? '/organizations/ingestion/upload' : '/organizations/$orgId/ingestion/upload';
  static String orgIngestionValidate(String orgId, String batchId) =>
      orgId.trim().isEmpty ? '/organizations/ingestion/$batchId/validate' : '/organizations/$orgId/ingestion/$batchId/validate';
  static String orgIngestionCommit(String orgId, String batchId) =>
      orgId.trim().isEmpty ? '/organizations/ingestion/$batchId/commit' : '/organizations/$orgId/ingestion/$batchId/commit';
  static String orgIngestionCancel(String orgId, String batchId) =>
      orgId.trim().isEmpty ? '/organizations/ingestion/$batchId/cancel' : '/organizations/$orgId/ingestion/$batchId/cancel';
  static String orgIngestionBatches(String orgId) =>
      orgId.trim().isEmpty ? '/organizations/ingestion/batches' : '/organizations/$orgId/ingestion/batches';
  static String orgIngestionBatchDetail(String orgId, String batchId) =>
      orgId.trim().isEmpty ? '/organizations/ingestion/batches/$batchId' : '/organizations/$orgId/ingestion/batches/$batchId';

  // Phase 2: Authoritative Emission Factor Registry
  static const String emissionFactors = '/emission-factors';
  static String emissionFactorDetail(String factorId) => '/emission-factors/$factorId';
  static String emissionFactorVersion(String factorId) => '/emission-factors/$factorId/version';

  // Phase 3: Core GHG Protocol Carbon Accounting Engine & Ledger
  static String orgAccountingCalculate(String orgId) => '/organizations/$orgId/accounting/calculate';
  static String orgAccountingRecalculate(String orgId) => '/organizations/$orgId/accounting/recalculate';
  static String orgAccountingLedger(String orgId) => '/organizations/$orgId/accounting/ledger';
  static String orgAccountingLedgerDetail(String orgId, String entryId) => '/organizations/$orgId/accounting/ledger/$entryId';
  static String orgAccountingSummary(String orgId) => '/organizations/$orgId/accounting/summary';
  static String orgAccountingScope2Comparison(String orgId) => '/organizations/$orgId/accounting/scope2-comparison';
  static String orgAccountingRuns(String orgId) => '/organizations/$orgId/accounting/runs';

  // Phase 4: Carbon Intelligence & Predictive Analytics
  static String orgIntelligenceHotspots(String orgId) => '/organizations/$orgId/intelligence/hotspots';
  static String orgIntelligenceTrends(String orgId) => '/organizations/$orgId/intelligence/trends';
  static String orgIntelligenceForecasts(String orgId) => '/organizations/$orgId/intelligence/forecasts';
  static String orgIntelligenceForecastsRefresh(String orgId) => '/organizations/$orgId/intelligence/forecasts/refresh';
  static String orgIntelligenceAnomalies(String orgId) => '/organizations/$orgId/intelligence/anomalies';
  static String orgIntelligenceRecommendations(String orgId) => '/organizations/$orgId/intelligence/recommendations';
  static String orgIntelligenceSummary(String orgId) => '/organizations/$orgId/intelligence/summary';

  // Phase 5: Decarbonization Strategy & What-If Simulation
  static String orgStrategyTargets(String orgId) => '/organizations/$orgId/strategy/targets';
  static String orgStrategyTargetDetail(String orgId, String targetId) => '/organizations/$orgId/strategy/targets/$targetId';
  static String orgStrategyTargetProgress(String orgId, String targetId) => '/organizations/$orgId/strategy/targets/$targetId/progress';
  static String orgStrategyScenarios(String orgId) => '/organizations/$orgId/strategy/scenarios';
  static String orgStrategyScenarioDetail(String orgId, String scenarioId) => '/organizations/$orgId/strategy/scenarios/$scenarioId';
  static String orgStrategyInterventions(String orgId, String scenarioId) => '/organizations/$orgId/strategy/scenarios/$scenarioId/interventions';
  static String orgStrategyInterventionDetail(String orgId, String scenarioId, String interventionId) => '/organizations/$orgId/strategy/scenarios/$scenarioId/interventions/$interventionId';
  static String orgStrategyScenarioVersions(String orgId, String scenarioId) => '/organizations/$orgId/strategy/scenarios/$scenarioId/versions';
  static String orgStrategyScenariosCompare(String orgId) => '/organizations/$orgId/strategy/scenarios/compare';
  static String orgStrategyInterventionLibrary(String orgId) => '/organizations/$orgId/strategy/interventions/library';

  // Software Footprint Measurement (US-04)
  static String orgSoftwareFootprintSummary(String orgId) => '/organizations/$orgId/software-footprint/summary';
  static String orgSoftwareFootprintResources(String orgId) => '/organizations/$orgId/software-footprint/resources';
  static String orgSoftwareFootprintResourceDetail(String orgId, String resourceId) => '/organizations/$orgId/software-footprint/resources/$resourceId';
  static String orgSoftwareFootprintHistory(String orgId) => '/organizations/$orgId/software-footprint/history';
  static String orgSoftwareFootprintRecalculateAll(String orgId) => '/organizations/$orgId/software-footprint/recalculate-all';
}

