import 'package:flutter/material.dart';
import 'package:carbon_intelligence/features/auth/models/user_model.dart';
import '../../../../core/utils/responsive.dart';

/// Settings Tab View exactly matching Screenshot 3:
/// - Left Navigation Menu (Organisation, Users & Roles, Carbon Config, Emission Factors, Integrations, Notifications, Security)
/// - Top Row: Organisation Details form card + Reporting Boundaries radio selector card
/// - Middle Row: Users & Roles card with "Invite User" action button and 5 user rows with role and status pills
/// - Bottom Row: Integrations (Xero Accounting), Notifications (Email Alerts, Weekly Summaries toggles), Security (2FA toggle)
class SettingsTabView extends StatefulWidget {
  final UserModel? user;

  const SettingsTabView({super.key, this.user});

  @override
  State<SettingsTabView> createState() => _SettingsTabViewState();
}

class _SettingsTabViewState extends State<SettingsTabView> {
  String _selectedSection = 'Organisation';
  String _reportingBoundary = 'Operational Control';

  // Org form controllers
  final _orgNameController = TextEditingController(text: 'Acme Corporation');
  final _industryController = TextEditingController(text: 'Manufacturing');
  final _reportingYearController = TextEditingController(text: 'Calendar Year');
  final _currencyController = TextEditingController(text: 'GBP');
  final _countryController = TextEditingController(text: 'United Kingdom');

  // Notification & Security toggles
  bool _emailAlerts = true;
  bool _weeklySummaries = true;
  bool _twoFactorAuth = true;

  @override
  void dispose() {
    _orgNameController.dispose();
    _industryController.dispose();
    _reportingYearController.dispose();
    _currencyController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: 24,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header Row ─────────────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111827),
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Configure your organisation and platform preferences',
                    style: TextStyle(fontSize: 13.5, color: Color(0xFF6B7280)),
                  ),
                ],
              ),

              if (widget.user != null) ...[
                const SizedBox(height: 16),
                _buildProfileCard(widget.user!),
              ],

              const SizedBox(height: 24),

              // ── Main Layout: Left Nav Pills + Right Content Area ───────
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Nav Menu
                    SizedBox(width: 170, child: _buildLeftNavMenu()),
                    const SizedBox(width: 24),
                    // Right Main Content Grid
                    Expanded(
                      child: _buildMainSettingsContent(context, isDesktop),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _buildLeftNavMenuHorizontal(),
                    ),
                    const SizedBox(height: 20),
                    _buildMainSettingsContent(context, isDesktop),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(UserModel user) {
    final name = user.fullName.trim().isEmpty ? 'Account owner' : user.fullName;
    final role = user.memberships.isNotEmpty
        ? user.memberships.first.role
        : user.accountType.name.toUpperCase();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFD1FAE5),
            foregroundColor: const Color(0xFF065F46),
            child: Text(
              name
                  .split(' ')
                  .where((part) => part.isNotEmpty)
                  .map((part) => part[0])
                  .take(2)
                  .join(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  softWrap: true,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                if (user.email.isNotEmpty)
                  Text(
                    user.email,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(
                      role,
                      softWrap: true,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF065F46),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // LEFT NAVIGATION MENU PILLS
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildLeftNavMenu() {
    final items = [
      'Organisation',
      'Users & Roles',
      'Carbon Config',
      'Emission Factors',
      'Integrations',
      'Notifications',
      'Security',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items.map((item) {
        final isSelected = _selectedSection == item;
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: InkWell(
            onTap: () => setState(() => _selectedSection = item),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFE5E7EB)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                item,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF111827)
                      : const Color(0xFF4B5563),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLeftNavMenuHorizontal() {
    final items = [
      'Organisation',
      'Users & Roles',
      'Carbon Config',
      'Emission Factors',
      'Integrations',
      'Notifications',
      'Security',
    ];

    return Row(
      children: items.map((item) {
        final isSelected = _selectedSection == item;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InkWell(
            onTap: () => setState(() => _selectedSection = item),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE5E7EB) : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Text(
                item,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF111827)
                      : const Color(0xFF4B5563),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // MAIN SETTINGS CONTENT (Top Org Row, Users & Roles Table, Bottom Cards)
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildMainSettingsContent(BuildContext context, bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Top Row: Organisation Details & Reporting Boundaries ─────────────
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: _buildOrgDetailsCard()),
              const SizedBox(width: 20),
              Expanded(flex: 4, child: _buildReportingBoundariesCard()),
            ],
          )
        else
          Column(
            children: [
              _buildOrgDetailsCard(),
              const SizedBox(height: 20),
              _buildReportingBoundariesCard(),
            ],
          ),

        const SizedBox(height: 20),

        // ── Middle Row: Users & Roles Card ───────────────────────────────────
        _buildUsersRolesCard(context),

        const SizedBox(height: 20),

        // ── Bottom Row: Integrations, Notifications, Security ────────────────
        if (isDesktop)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildIntegrationsCard()),
              const SizedBox(width: 16),
              Expanded(child: _buildNotificationsCard()),
              const SizedBox(width: 16),
              Expanded(child: _buildSecurityCard()),
            ],
          )
        else
          Column(
            children: [
              _buildIntegrationsCard(),
              const SizedBox(height: 16),
              _buildNotificationsCard(),
              const SizedBox(height: 16),
              _buildSecurityCard(),
            ],
          ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 1. ORGANISATION DETAILS CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildOrgDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Organisation Details',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),

          // Row 1: Org Name & Industry
          Builder(
            builder: (ctx) {
              final isSmall = MediaQuery.sizeOf(ctx).width < 500;
              final f1 = _buildFormField(
                'Organisation Name',
                _orgNameController,
              );
              final f2 = _buildFormField('Industry', _industryController);
              if (isSmall) {
                return Column(children: [f1, const SizedBox(height: 14), f2]);
              }
              return Row(
                children: [
                  Expanded(child: f1),
                  const SizedBox(width: 12),
                  Expanded(child: f2),
                ],
              );
            },
          ),
          const SizedBox(height: 14),

          // Row 2: Reporting Year & Base Currency
          Builder(
            builder: (ctx) {
              final isSmall = MediaQuery.sizeOf(ctx).width < 500;
              final f1 = _buildFormField(
                'Reporting Year',
                _reportingYearController,
              );
              final f2 = _buildFormField('Base Currency', _currencyController);
              if (isSmall) {
                return Column(children: [f1, const SizedBox(height: 14), f2]);
              }
              return Row(
                children: [
                  Expanded(child: f1),
                  const SizedBox(width: 12),
                  Expanded(child: f2),
                ],
              );
            },
          ),
          const SizedBox(height: 14),

          // Row 3: Country
          _buildFormField('Country', _countryController),

          const SizedBox(height: 20),

          // Save Changes Button
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Organisation preferences updated.'),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF132A1C), // Deep forest green
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Text(
              'Save Changes',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4B5563),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 38,
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 13, color: Color(0xFF111827)),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 0,
              ),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Color(0xFF132A1C)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 2. REPORTING BOUNDARIES CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildReportingBoundariesCard() {
    final options = [
      'Operational Control',
      'Financial Control',
      'Equity Share',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reporting Boundaries',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 16),
          ...options.map((opt) {
            final isSelected = _reportingBoundary == opt;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () => setState(() => _reportingBoundary = opt),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFF3F4F6)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF132A1C)
                                : const Color(0xFF9CA3AF),
                            width: 1.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: isSelected
                            ? Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF132A1C),
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          opt,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 3. USERS & ROLES CARD
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildUsersRolesCard(BuildContext context) {
    final users = [
      {
        'name': 'Sarah Chen',
        'email': 's.chen@acme.com',
        'role': 'Admin',
        'roleBg': const Color(0xFFD1FAE5),
        'roleColor': const Color(0xFF065F46),
        'lastActive': 'Active now',
        'status': 'Active',
        'statusBg': const Color(0xFFD1FAE5),
        'statusColor': const Color(0xFF065F46),
      },
      {
        'name': 'James Wilson',
        'email': 'j.wilson@acme.com',
        'role': 'Editor',
        'roleBg': const Color(0xFFF3F4F6),
        'roleColor': const Color(0xFF374151),
        'lastActive': '2h ago',
        'status': 'Active',
        'statusBg': const Color(0xFFD1FAE5),
        'statusColor': const Color(0xFF065F46),
      },
      {
        'name': 'Maria Garcia',
        'email': 'm.garcia@acme.com',
        'role': 'Editor',
        'roleBg': const Color(0xFFF3F4F6),
        'roleColor': const Color(0xFF374151),
        'lastActive': '1 day ago',
        'status': 'Active',
        'statusBg': const Color(0xFFD1FAE5),
        'statusColor': const Color(0xFF065F46),
      },
      {
        'name': 'Tom Brown',
        'email': 't.brown@acme.com',
        'role': 'Viewer',
        'roleBg': const Color(0xFFE5E7EB),
        'roleColor': const Color(0xFF1F2937),
        'lastActive': '5 days ago',
        'status': 'Active',
        'statusBg': const Color(0xFFD1FAE5),
        'statusColor': const Color(0xFF065F46),
      },
      {
        'name': 'Lisa Park',
        'email': 'l.park@acme.com',
        'role': 'Viewer',
        'roleBg': const Color(0xFFF3F4F6),
        'roleColor': const Color(0xFF374151),
        'lastActive': '-',
        'status': 'Invited',
        'statusBg': const Color(0xFFDBEAFE),
        'statusColor': const Color(0xFF1D4ED8),
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with "Invite User" Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                const Text(
                  'Users & Roles',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Opening user invitation modal...'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF132A1C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text(
                    'Invite User',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),

          // Table
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 550,
              child: Table(
                columnWidths: const {
                  0: FlexColumnWidth(2.5),
                  1: FlexColumnWidth(3.0),
                  2: FlexColumnWidth(1.6),
                  3: FlexColumnWidth(2.0),
                  4: FlexColumnWidth(1.6),
                },
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Name',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Email',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Role',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Last Active',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        child: Text(
                          'Status',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ],
                  ),
                  ...users.map((u) {
                    return TableRow(
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFF3F4F6)),
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Text(
                            u['name'] as String,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Text(
                            u['email'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: u['roleBg'] as Color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                u['role'] as String,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: u['roleColor'] as Color,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Text(
                            u['lastActive'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: u['statusBg'] as Color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                u['status'] as String,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: u['statusColor'] as Color,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // 4. BOTTOM 3 SUMMARY CARDS: Integrations, Notifications, Security
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildIntegrationsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Integrations',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Xero Accounting',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Connected • Last synced 2h ago',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.check_circle,
                size: 18,
                color: Color(0xFF10B981),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Email Alerts',
                style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
              ),
              Switch(
                value: _emailAlerts,
                activeThumbColor: const Color(0xFF132A1C),
                onChanged: (v) => setState(() => _emailAlerts = v),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Weekly Summaries',
                style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
              ),
              Switch(
                value: _weeklySummaries,
                activeThumbColor: const Color(0xFF132A1C),
                onChanged: (v) => setState(() => _weeklySummaries = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Security',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Two-Factor Auth (2FA)',
                  style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
                ),
              ),
              Switch(
                value: _twoFactorAuth,
                activeThumbColor: const Color(0xFF132A1C),
                onChanged: (v) => setState(() => _twoFactorAuth = v),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Expanded(
                child: Text(
                  'Session Timeout',
                  style: TextStyle(fontSize: 12, color: Color(0xFF374151)),
                ),
              ),
              Text(
                '30 Minutes',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
