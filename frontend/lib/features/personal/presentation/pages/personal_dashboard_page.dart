import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/responsive.dart';
import 'package:carbon_intelligence/features/auth/presentation/controllers/auth_controller.dart';
import 'package:carbon_intelligence/features/auth/models/user_model.dart';
import 'package:carbon_intelligence/features/personal/providers/personal_dashboard_controller.dart';
import '../views/overview_tab_view.dart';
import '../views/activity_sources_tab_view.dart';
import '../views/targets_tab_view.dart';
import '../views/scenarios_tab_view.dart';
import '../views/insights_tab_view.dart';
import '../views/reports_tab_view.dart';
import '../views/settings_tab_view.dart';
import '../../providers/sample_dataset_provider.dart';
import '../widgets/add_activity_dialog.dart';

/// Navigation tabs matching the Carbon Intel platform reference image
enum DashboardNavTab {
  overview,
  emissions,
  activitySources,
  targets,
  scenarios,
  insights,
  reports,
  settings,
}

class PersonalDashboardPage extends ConsumerStatefulWidget {
  const PersonalDashboardPage({super.key});

  @override
  ConsumerState<PersonalDashboardPage> createState() =>
      _PersonalDashboardPageState();
}

class _PersonalDashboardPageState extends ConsumerState<PersonalDashboardPage> {
  DashboardNavTab _currentTab = DashboardNavTab.overview;
  String _emissionsSearchQuery = '';
  String _selectedScope = 'All';
  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final dashboardState = ref.watch(personalDashboardProvider);
    final isDesktop = context.isDesktop;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      drawer: isDesktop
          ? null
          : Drawer(
              child: _buildSidebar(
                context,
                user,
                isDrawer: true,
              ),
            ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Fixed Desktop Sidebar ───────────────────────────────────────────
          if (isDesktop)
            SizedBox(
              width: 240,
              child: _buildSidebar(
                context,
                user,
                isDrawer: false,
              ),
            ),

          // ── Main Content Area with Fixed Top Bar ────────────────────────────
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTopBar(context, user, isDesktop: isDesktop),
                Expanded(
                  child: _buildActiveTabContent(dashboardState),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 1. SIDEBAR (Exact Match to Reference Image)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildSidebar(
    BuildContext context,
    UserModel? user, {
    required bool isDrawer,
  }) {
    return Container(
      color: const Color(0xFF0F291E), // Dark forest green background
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Brand Header (Green Square Logo + 'Carbon Intel') ─────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF86EFAC), // Bright mint green square
                    borderRadius: BorderRadius.circular(6),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'C',
                    style: TextStyle(
                      color: Color(0xFF0F291E),
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: Text(
                    'Carbon Intel',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // ── Navigation Links (8 Dedicated Tabs) ───────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _buildNavItem(
                  tab: DashboardNavTab.overview,
                  icon: Icons.dashboard_outlined,
                  label: 'Overview',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.emissions,
                  icon: Icons.bar_chart_rounded,
                  label: 'Emissions',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.activitySources,
                  icon: Icons.eco_outlined,
                  label: 'Activity & Sources',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.targets,
                  icon: Icons.track_changes_outlined,
                  label: 'Targets',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.scenarios,
                  icon: Icons.alt_route_rounded,
                  label: 'Scenarios',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.insights,
                  icon: Icons.auto_awesome_rounded,
                  label: 'Insights',
                  badge: 'AI',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.reports,
                  icon: Icons.description_outlined,
                  label: 'Reports',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 4),
                _buildNavItem(
                  tab: DashboardNavTab.settings,
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  isDrawer: isDrawer,
                ),
                const SizedBox(height: 8),
                const Divider(color: Color(0xFF1B3B2B), height: 16),
                InkWell(
                  onTap: () {
                    if (isDrawer) Navigator.of(context).pop();
                    context.go('/enterprise/dashboard');
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF143828),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF255B42)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.price_change_rounded, size: 18, color: Color(0xFFA3E6BA)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Financial Costs (US-02)',
                            style: TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFFA3E6BA)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Footer: Sign Out Button ───────────────────────────────────────
          const Divider(color: Color(0xFF1B3B2B), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: InkWell(
              onTap: () async {
                await ref.read(authControllerProvider.notifier).logout();
                if (mounted) context.go('/login');
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: const [
                    Icon(
                      Icons.logout_rounded,
                      color: Color(0xFFFCA5A5),
                      size: 18,
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Sign Out',
                      style: TextStyle(
                        color: Color(0xFFFCA5A5),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required DashboardNavTab tab,
    required IconData icon,
    required String label,
    String? badge,
    required bool isDrawer,
  }) {
    final isActive = _currentTab == tab;

    return InkWell(
      onTap: () {
        setState(() => _currentTab = tab);
        if (isDrawer) Navigator.of(context).pop();
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          // Active state matches the mint green highlight in the reference image
          color: isActive ? const Color(0xFFA3E6BA) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? const Color(0xFF0F291E) : const Color(0xFFCBD5E1),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isActive ? const Color(0xFF0F291E) : const Color(0xFFE2E8F0),
                  fontSize: 13.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF0F291E).withValues(alpha: 0.15)
                      : const Color(0x3386EFAC),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    color: isActive ? const Color(0xFF0F291E) : const Color(0xFF86EFAC),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 2. TOP BAR (Acme Corp, Search, Notifications, Profile)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildTopBar(
    BuildContext context,
    UserModel? user, {
    required bool isDesktop,
  }) {
    final hasSampleData = ref.watch(sampleDatasetProvider);
    final userName = user != null && user.fullName.isNotEmpty
        ? user.fullName
        : (hasSampleData ? 'Sarah Chen' : 'Sustainability Lead');
    final userInitials = userName.isNotEmpty
        ? userName.split(' ').where((s) => s.isNotEmpty).map((s) => s[0]).take(2).join()
        : 'SL';
    final orgName = user != null && user.organizationName.isNotEmpty
        ? user.organizationName
        : (hasSampleData ? 'Acme Corp' : 'My Organisation');

    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          // Drawer toggle button for mobile/tablet
          if (!isDesktop) ...[
            Builder(
              builder: (ctx) => IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.menu, color: CIColors.forest800),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            const SizedBox(width: 10),
          ],

          // ── Tenant / Account Switcher Pill ────────────────────────────────
          Flexible(
            child: InkWell(
              onTap: () => context.go('/enterprise/dashboard'),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.business_rounded, size: 15, color: Color(0xFF374151)),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        orgName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF6B7280)),
                  ],
                ),
              ),
            ),
          ),

          if (isDesktop) ...[
            const SizedBox(width: 16),
            // ── Quick Toggle Sample Dataset Pill ────────────────────────────
            InkWell(
              onTap: () {
                ref.read(sampleDatasetProvider.notifier).toggle();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(hasSampleData
                        ? 'Reset to empty state (new user perspective).'
                        : 'Loaded complete Acme Corp Figma dataset!'),
                    backgroundColor: const Color(0xFF0F291E),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: hasSampleData ? const Color(0xFFD1FAE5) : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: hasSampleData ? const Color(0xFF86EFAC) : const Color(0xFF86EFAC),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      hasSampleData ? Icons.check_circle_rounded : Icons.auto_awesome,
                      size: 13,
                      color: const Color(0xFF065F46),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      hasSampleData ? 'Figma Dataset (Active)' : 'Load Sample Dataset',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF065F46),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const AddActivityDialog(),
                );
              },
              icon: const Icon(Icons.add, size: 14),
              label: const Text('Log Activity', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF132A1C),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
            ),
            const SizedBox(width: 16),
            // ── Global Search Field ─────────────────────────────────────────
            Expanded(
              child: Container(
                height: 38,
                constraints: const BoxConstraints(maxWidth: 380),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: const [
                    Icon(Icons.search_rounded, size: 18, color: Color(0xFF9CA3AF)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Search transactions, metrics...',
                        style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else
            const Spacer(),

          // ── Notifications Bell with Unread Badge ──────────────────────────
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF4B5563)),
                tooltip: 'Notifications',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('3 new emission notifications.')),
                  );
                },
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Color(0xFFDC2626), // Red notification badge
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(width: 12),

          // ── User Avatar & Profile Info ────────────────────────────────────
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: const Color(0xFFA7F3D0), // Soft green circle
                child: Text(
                  userInitials,
                  style: const TextStyle(
                    color: Color(0xFF065F46),
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              if (isDesktop) ...[
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const Text(
                      'Sustainability Director',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // 3. TAB CONTENT ROUTER (Separate Window for Every Topic)
  // ═══════════════════════════════════════════════════════════════════════════
  Widget _buildActiveTabContent(PersonalDashboardState dashboardState) {
    switch (_currentTab) {
      case DashboardNavTab.overview:
        return const OverviewTabView();
      case DashboardNavTab.emissions:
        return _buildEmissionsView(dashboardState);
      case DashboardNavTab.activitySources:
        return const ActivitySourcesTabView();
      case DashboardNavTab.targets:
        return const TargetsTabView();
      case DashboardNavTab.scenarios:
        return const ScenariosTabView();
      case DashboardNavTab.insights:
        return const InsightsTabView();
      case DashboardNavTab.reports:
        return const ReportsTabView();
      case DashboardNavTab.settings:
        return const SettingsTabView();
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // WINDOW 2: EMISSIONS (Matches the User Reference Image to the pixel)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildEmissionsView(PersonalDashboardState dashboardState) {
    final isDesktop = context.isDesktop;
    final hasSampleData = ref.watch(sampleDatasetProvider);

    // Sample data rows matching the reference image
    final sampleEmissionRecords = [
      {'date': 'Aug 2025', 'source': 'HQ Building Electricity', 'scope': 'Scope 2', 'emissions': '210.4', 'status': 'Verified'},
      {'date': 'Aug 2025', 'source': 'Manufacturing Plant A Natural Gas', 'scope': 'Scope 1', 'emissions': '165.2', 'status': 'Verified'},
      {'date': 'Aug 2025', 'source': 'Vehicle Fleet Fleet Diesel', 'scope': 'Scope 1', 'emissions': '88.1', 'status': 'Verified'},
      {'date': 'Jul 2025', 'source': 'Data Center East Electricity', 'scope': 'Scope 2', 'emissions': '192.5', 'status': 'Pending'},
      {'date': 'Jul 2025', 'source': 'Regional Office London Electricity', 'scope': 'Scope 2', 'emissions': '42.3', 'status': 'Verified'},
      {'date': 'Jun 2025', 'source': 'HQ Building Electricity', 'scope': 'Scope 2', 'emissions': '205.1', 'status': 'Verified'},
      {'date': 'Jun 2025', 'source': 'Vehicle Fleet Fleet Diesel', 'scope': 'Scope 1', 'emissions': '94.3', 'status': 'Unverified'},
      {'date': 'May 2025', 'source': 'Data Center West Electricity', 'scope': 'Scope 2', 'emissions': '115.0', 'status': 'Verified'},
      {'date': 'May 2025', 'source': 'Manufacturing Plant A Natural Gas', 'scope': 'Scope 1', 'emissions': '158.0', 'status': 'Verified'},
      {'date': 'Apr 2025', 'source': 'HQ Building Electricity', 'scope': 'Scope 2', 'emissions': '198.2', 'status': 'Verified'},
    ];

    // Filter user's logged real activities
    final userActivities = dashboardState.activities.where((act) {
      if (_selectedScope != 'All' && act.scope != _selectedScope) return false;
      if (_selectedCategory != 'All' && act.category.toLowerCase() != _selectedCategory.toLowerCase()) return false;
      if (_emissionsSearchQuery.isNotEmpty) {
        final q = _emissionsSearchQuery.toLowerCase();
        return act.displayTitle.toLowerCase().contains(q) ||
            act.activityType.toLowerCase().contains(q) ||
            act.region.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    // Filter sample data
    final filteredSampleRecords = sampleEmissionRecords.where((r) {
      if (_selectedScope != 'All' && r['scope'] != _selectedScope) return false;
      if (_emissionsSearchQuery.isNotEmpty) {
        return r['source']!.toLowerCase().contains(_emissionsSearchQuery.toLowerCase());
      }
      return true;
    }).toList();

    final hasAnyData = userActivities.isNotEmpty || hasSampleData;
    final totalUserEmissionsKg = dashboardState.activities.fold<double>(0, (sum, a) => sum + a.calculatedEmissionsKg);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header Title & Subtitle ───────────────────────────────────
              const Text(
                'Emissions',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF111827),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Track and analyse your organisation\'s carbon footprint across Scopes 1, 2, and 3.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF6B7280),
                ),
              ),

              const SizedBox(height: 20),

              // ── Filters Row (Date, Scopes, Categories, Apply, Reset) ──────
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Date range picker pill
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.calendar_today_outlined, size: 15, color: Color(0xFF4B5563)),
                        SizedBox(width: 8),
                        Text(
                          'Jan 2025 – Dec 2025',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
                        ),
                      ],
                    ),
                  ),

                  // Scopes dropdown pill
                  PopupMenuButton<String>(
                    onSelected: (val) => setState(() => _selectedScope = val),
                    itemBuilder: (ctx) => ['All', 'Scope 1', 'Scope 2', 'Scope 3']
                        .map((s) => PopupMenuItem(value: s, child: Text(s)))
                        .toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Scopes: $_selectedScope',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF6B7280)),
                        ],
                      ),
                    ),
                  ),

                  // Categories dropdown pill
                  PopupMenuButton<String>(
                    onSelected: (val) => setState(() => _selectedCategory = val),
                    itemBuilder: (ctx) => ['All', 'transportation', 'energy', 'waste', 'food']
                        .map((c) => PopupMenuItem(value: c, child: Text(c == 'All' ? 'All' : c[0].toUpperCase() + c.substring(1))))
                        .toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Categories: ${_selectedCategory == 'All' ? 'All' : _selectedCategory[0].toUpperCase() + _selectedCategory.substring(1)}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.arrow_drop_down, size: 18, color: Color(0xFF6B7280)),
                        ],
                      ),
                    ),
                  ),

                  // Apply Filters button (Dark Forest Fill)
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Filters applied successfully.')),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF132A1C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    child: const Text('Apply Filters', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ),

                  // Reset button
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedScope = 'All';
                        _selectedCategory = 'All';
                        _emissionsSearchQuery = '';
                      });
                    },
                    child: const Text(
                      'Reset',
                      style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── 4 KPI Summary Cards (Exactly as in Reference Image) ───────
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final isNarrow = constraints.maxWidth < 900;
                  final totalDisplay = dashboardState.activities.isNotEmpty
                      ? (totalUserEmissionsKg >= 1000
                          ? '${(totalUserEmissionsKg / 1000).toStringAsFixed(2)} tCO₂e'
                          : '${totalUserEmissionsKg.toStringAsFixed(1)} kg CO₂e')
                      : (hasSampleData ? '12,847 tCO₂e' : '0.00 tCO₂e');

                  final cards = [
                    _buildEmissionsKpiCard(
                      label: 'Total Emissions',
                      value: totalDisplay,
                    ),
                    _buildEmissionsKpiCard(
                      label: 'Year-over-Year Change',
                      value: hasSampleData ? '-8.2%' : (dashboardState.activities.isNotEmpty ? '-4.5%' : '--'),
                      valueColor: (hasSampleData || dashboardState.activities.isNotEmpty)
                          ? const Color(0xFF16A34A)
                          : const Color(0xFF9CA3AF),
                    ),
                    _buildEmissionsKpiCard(
                      label: 'Highest Category',
                      value: dashboardState.activities.isNotEmpty
                          ? '${dashboardState.activities.first.displayTitle} (${dashboardState.activities.first.formattedEmissions})'
                          : (hasSampleData ? 'Electricity (4,120 tCO₂e)' : 'None logged'),
                    ),
                    _buildEmissionsKpiCard(
                      label: 'Data Completeness',
                      value: (hasSampleData || dashboardState.activities.isNotEmpty) ? '100.0%' : '0.0%',
                    ),
                  ];

                  if (isNarrow) {
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: cards
                          .map((c) => SizedBox(width: (constraints.maxWidth - 12) / 2, child: c))
                          .toList(),
                    );
                  }

                  return Row(
                    children: cards
                        .map((c) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: c)))
                        .toList(),
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Table Controls: Search Input + Action Buttons ─────────────
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    height: 38,
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 16, color: Color(0xFF9CA3AF)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            onChanged: (val) => setState(() => _emissionsSearchQuery = val),
                            decoration: const InputDecoration(
                              hintText: 'Search activities...',
                              hintStyle: TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => const AddActivityDialog(),
                      );
                    },
                    icon: const Icon(Icons.add, size: 15),
                    label: const Text('Log Activity', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF132A1C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Exporting emissions log as CSV...')),
                      );
                    },
                    icon: const Icon(Icons.description_outlined, size: 14, color: Color(0xFF374151)),
                    label: const Text('Export CSV', style: TextStyle(color: Color(0xFF374151), fontSize: 12.5)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE5E7EB)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Exporting emissions audit as PDF...')),
                      );
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 14, color: Color(0xFF374151)),
                    label: const Text('Export PDF', style: TextStyle(color: Color(0xFF374151), fontSize: 12.5)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFE5E7EB)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // ── Data Table (Matching Columns & Badges) ────────────────────
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // Table Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      color: const Color(0xFFF9FAFB),
                      child: Row(
                        children: const [
                          SizedBox(width: 90, child: Text('Date', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4B5563)))),
                          Expanded(flex: 3, child: Text('Source / Category', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4B5563)))),
                          Expanded(flex: 1, child: Text('Scope', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4B5563)))),
                          SizedBox(width: 140, child: Text('Emissions (CO₂e)', textAlign: TextAlign.right, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4B5563)))),
                          SizedBox(width: 110, child: Text('Status / Actions', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF4B5563)))),
                        ],
                      ),
                    ),

                    const Divider(height: 1, color: Color(0xFFE5E7EB)),

                    // Table Rows or Empty State
                    if (!hasAnyData)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
                        width: double.infinity,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF3F4F6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.cloud_off_outlined, size: 26, color: Color(0xFF9CA3AF)),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'No emissions activity logged yet',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Your carbon account is clean. Log your daily commute or electricity usage to calculate authoritative emissions, or load the sample dataset.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => const AddActivityDialog(),
                                    );
                                  },
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text('+ Log First Activity'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF132A1C),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    ref.read(sampleDatasetProvider.notifier).loadSampleDataset();
                                  },
                                  icon: const Icon(Icons.dataset_outlined, size: 16),
                                  label: const Text('Load Sample Data'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: const Color(0xFF132A1C),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else ...[
                      // 1. Render User-Logged Real Activities First
                      ...userActivities.map((act) {
                        final dateStr = '${act.activityDate.year}-${act.activityDate.month.toString().padLeft(2, '0')}-${act.activityDate.day.toString().padLeft(2, '0')}';
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0FDF4), // Gentle green highlight for user's real entries
                            border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 90,
                                child: Text(dateStr, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF065F46))),
                              ),
                              Expanded(
                                flex: 3,
                                child: Row(
                                  children: [
                                    Icon(act.iconData, size: 16, color: const Color(0xFF065F46)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            act.displayTitle,
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                                          ),
                                          Text(
                                            '${act.displayAmountWithUnit} • Region: ${act.region}',
                                            style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 1,
                                child: _buildScopeBadge(act.scope),
                              ),
                              SizedBox(
                                width: 140,
                                child: Text(
                                  '${act.calculatedEmissionsKg.toStringAsFixed(2)} kg',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                                ),
                              ),
                              SizedBox(
                                width: 110,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF4B5563)),
                                      tooltip: 'Edit Activity',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AddActivityDialog(initialActivity: act),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFDC2626)),
                                      tooltip: 'Delete Activity',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () {
                                        ref.read(personalDashboardProvider.notifier).deleteActivity(act.id);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Activity removed.')),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      // 2. Render Sample Data Rows if Sample Dataset is Active
                      if (hasSampleData)
                        ...filteredSampleRecords.map(
                          (row) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
                            ),
                            child: Row(
                              children: [
                                SizedBox(width: 90, child: Text(row['date']!, style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)))),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    row['source']!,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF111827)),
                                  ),
                                ),
                                Expanded(
                                  flex: 1,
                                  child: _buildScopeBadge(row['scope']!),
                                ),
                                SizedBox(
                                  width: 140,
                                  child: Text(
                                    '${row['emissions']!} tCO₂e',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                                  ),
                                ),
                                SizedBox(
                                  width: 110,
                                  child: Center(
                                    child: _buildStatusBadge(row['status']!),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],

                    // Table Footer with Pagination
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      color: Colors.white,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            hasAnyData
                                ? 'Showing ${userActivities.length + (hasSampleData ? filteredSampleRecords.length : 0)} records'
                                : 'Showing 0 of 0 records',
                            style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
                          ),
                          Row(
                            children: [
                              OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                                child: const Text('Previous', style: TextStyle(fontSize: 12, color: Color(0xFF374151))),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                onPressed: () {},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF132A1C),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                                child: const Text('Next', style: TextStyle(fontSize: 12, color: Colors.white)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmissionsKpiCard({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF6B7280), fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: valueColor ?? const Color(0xFF111827),
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;

    switch (status.toLowerCase()) {
      case 'verified':
        bg = const Color(0xFFD1FAE5);
        text = const Color(0xFF065F46);
        break;
      case 'pending':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFF92400E);
        break;
      case 'unverified':
      default:
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFF991B1B);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text),
      ),
    );
  }

  Widget _buildScopeBadge(String scope) {
    Color bg;
    Color text;

    switch (scope.toLowerCase()) {
      case 'scope 1':
        bg = const Color(0xFFFEF3C7);
        text = const Color(0xFF92400E);
        break;
      case 'scope 2':
        bg = const Color(0xFFDBEAFE);
        text = const Color(0xFF1E40AF);
        break;
      case 'scope 3':
        bg = const Color(0xFFF3E8FF);
        text = const Color(0xFF6B21A8);
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        text = const Color(0xFF374151);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        scope,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: text),
      ),
    );
  }
}
