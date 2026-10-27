class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  // Auth endpoints
  static const String login = '/auth/login';
  static const String registerPersonal = '/auth/register/personal';
  static const String registerEnterprise = '/auth/register/enterprise';
  static const String refresh = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';
  static const String authMe = '/auth/me';

  // User endpoints
  static const String userMe = '/users/me';

  // Organization endpoints
  static String organization(String id) => '/organizations/$id';
  static String orgMembers(String id) => '/organizations/$id/members';
  static String orgInvite(String id) => '/organizations/$id/invite';
  static String orgWorkspaces(String id) => '/organizations/$id/workspaces';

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
}

