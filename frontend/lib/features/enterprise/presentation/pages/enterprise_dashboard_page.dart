import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_card.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';

class EnterpriseDashboardPage extends ConsumerWidget {
  const EnterpriseDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.user;
    final primaryMembership = user?.memberships.isNotEmpty ?? false ? user!.memberships.first : null;

    return Scaffold(
      backgroundColor: CIColors.surfaceOffWhite,
      appBar: AppBar(
        backgroundColor: CIColors.forest800,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EDE6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(
                Icons.energy_savings_leaf_rounded,
                size: 18,
                color: CIColors.forest800,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Carbon Intelligence',
              style: CITypography.h3.copyWith(color: Colors.white),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: CIColors.forestBadgeBg,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'ENTERPRISE SUITE',
                style: CITypography.badge.copyWith(fontSize: 10),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    user?.fullName ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (primaryMembership != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        primaryMembership.role,
                        style: const TextStyle(
                          color: CIColors.forestBadge,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white, size: 20),
            tooltip: 'Sign Out',
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1080),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Org Header Card
                CICard(
                  backgroundColor: CIColors.surfaceWhite,
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: CIColors.forestBadgeBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.apartment_rounded,
                          color: CIColors.forest800,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              primaryMembership?.organizationName ?? 'Enterprise Tenant',
                              style: CITypography.h2,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Authenticated as ${user?.email} • Role: ${primaryMembership?.role ?? "ADMIN"}',
                              style: CITypography.bodyMuted,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: CISpacing.lg),

                // Status & Modules Grid
                Row(
                  children: [
                    Expanded(
                      child: CICard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Scope 1 & 2 Accounting', style: CITypography.label),
                                const Icon(Icons.bolt_outlined, size: 16, color: CIColors.textSecondary),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Direct Combustion & Purchased Grid Power',
                              style: TextStyle(fontSize: 13, color: CIColors.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: CIColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Scheduled Phase 3',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: CIColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: CISpacing.md),
                    Expanded(
                      child: CICard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Scope 3 Value Chain', style: CITypography.label),
                                const Icon(Icons.hub_outlined, size: 16, color: CIColors.textSecondary),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '15 GHG Protocol Supply Chain Categories',
                              style: TextStyle(fontSize: 13, color: CIColors.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: CIColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Scheduled Phase 3',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: CIColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: CISpacing.md),
                    Expanded(
                      child: CICard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Compliance & SBTi', style: CITypography.label),
                                const Icon(Icons.verified_outlined, size: 16, color: CIColors.textSecondary),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'CSRD, SEC ESG, GHG Protocol Audit Exports',
                              style: TextStyle(fontSize: 13, color: CIColors.textSecondary),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: CIColors.surfaceSubtle,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'Scheduled Phase 6',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: CIColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: CISpacing.lg),

                // Notice Banner
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(CISpacing.radiusMd),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, color: CIColors.forest800, size: 24),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Enterprise Foundation & RBAC Successfully Established',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: CIColors.forest800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Multi-tenant database records, admin security boundaries, JWT authorization and organization workspaces are linked to your account.',
                              style: CITypography.subtitle.copyWith(color: const Color(0xFF166534)),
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
      ),
    );
  }
}
