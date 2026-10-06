import 'package:flutter/material.dart';
import 'personal_dashboard_page.dart';

/// AI Insights Page route wrapper — renders the Personal Suite with AI Insights active
class AiInsightsPage extends StatelessWidget {
  const AiInsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PersonalDashboardPage(
      initialTab: PersonalNavTab.aiInsights,
    );
  }
}
