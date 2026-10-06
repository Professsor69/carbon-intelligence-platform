class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );

  // ── Auth ──────────────────────────────────────────────────────────────────
  static const String login              = '/auth/login';
  static const String registerPersonal   = '/auth/register/personal';
  static const String registerEnterprise = '/auth/register/enterprise';
  static const String refresh            = '/auth/refresh';
  static const String forgotPassword     = '/auth/forgot-password';
  static const String authMe             = '/auth/me';

  // ── User ──────────────────────────────────────────────────────────────────
  static const String userMe = '/users/me';

  // ── Personal activities ──────────────────────────────────────────────────
  /// List all activities for the current personal user
  static const String personalActivities       = '/personal/activities';
  /// Log a new activity: POST /personal/activities
  static const String personalActivitiesCreate = '/personal/activities';
  /// Delete a specific activity
  static String personalActivityDelete(String id) => '/personal/activities/$id';
  /// Dashboard summary (KPIs + breakdown + history)
  static const String personalDashboard = '/personal/dashboard';
  /// Historical emissions timeseries
  static const String personalHistory   = '/personal/history';
  /// Carbon category breakdown
  static const String personalBreakdown = '/personal/breakdown';

  // ── AI Recommendations (US-7 / Task-701) ─────────────────────────────────
  /// GET  /ai/recommendations?top_n=5
  static const String aiRecommendations = '/ai/recommendations';
  /// POST /ai/recommendations/{key}/apply
  static String aiRecommendationApply(String key) => '/ai/recommendations/$key/apply';

  // ── Organization ──────────────────────────────────────────────────────────
  static String organization(String id)   => '/organizations/$id';
  static String orgMembers(String id)     => '/organizations/$id/members';
  static String orgInvite(String id)      => '/organizations/$id/invite';
  static String orgWorkspaces(String id)  => '/organizations/$id/workspaces';
}
