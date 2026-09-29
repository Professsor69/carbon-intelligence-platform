import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_button.dart';
import '../../../../shared/widgets/ci_card.dart';
import 'package:carbon_intelligence/features/personal/models/activity_model.dart';
import 'add_activity_dialog.dart';

class ActivityHistoryCard extends StatelessWidget {
  final List<PersonalActivityModel> activities;
  final bool isLoading;
  final Function(String id) onDelete;
  final VoidCallback onAddActivity;

  const ActivityHistoryCard({
    super.key,
    required this.activities,
    required this.onDelete,
    required this.onAddActivity,
    this.isLoading = false,
  });

  void _confirmDelete(BuildContext context, PersonalActivityModel activity) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CIColors.surfaceWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        ),
        title: const Text(
          'Delete Activity Entry',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Are you sure you want to delete this ${activity.displayTitle} entry (${activity.displayAmountWithUnit} on ${DateFormat.yMMMd().format(activity.activityDate)})? This will recalculate your carbon ledger.',
          style: const TextStyle(fontSize: 14, color: CIColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: CIColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: CIColors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              onDelete(activity.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CICard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Activity Ledger',
                      style: CITypography.h3.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${activities.length} total entries recorded',
                      style: CITypography.subtitle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              CIButton(
                label: 'Add Activity',
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                width: 160,
                height: 38,
                onPressed: onAddActivity,
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(CIColors.forest800),
                ),
              ),
            )
          else if (activities.isEmpty)
            _buildEmptyState()
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activities.length,
              separatorBuilder: (context, index) => const Divider(
                color: CIColors.borderLight,
                height: 1,
              ),
              itemBuilder: (context, index) {
                final item = activities[index];
                return LayoutBuilder(
                  builder: (context, itemConstraints) {
                    final isNarrow = itemConstraints.maxWidth < 460;

                    if (isNarrow) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: item.category == 'electricity'
                                        ? const Color(0xFFFFFBEB)
                                        : const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                                  ),
                                  child: Icon(
                                    item.iconData,
                                    size: 16,
                                    color: item.category == 'electricity'
                                        ? const Color(0xFFD97706)
                                        : const Color(0xFF2563EB),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.displayTitle,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: CIColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${DateFormat.yMMMd().format(item.activityDate)} • ${item.displayAmountWithUnit}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: CIColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  item.formattedEmissions,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: CIColors.forest800,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  icon: const Icon(Icons.edit_outlined, size: 14, color: CIColors.textSecondary),
                                  label: const Text('Edit', style: TextStyle(fontSize: 11, color: CIColors.textSecondary)),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => AddActivityDialog.show(context, initialActivity: item),
                                ),
                                const SizedBox(width: 8),
                                TextButton.icon(
                                  icon: const Icon(Icons.delete_outline, size: 14, color: Color(0xFFEF4444)),
                                  label: const Text('Delete', style: TextStyle(fontSize: 11, color: Color(0xFFEF4444))),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () => _confirmDelete(context, item),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: item.category == 'electricity'
                                  ? const Color(0xFFFFFBEB)
                                  : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                            ),
                            child: Icon(
                              item.iconData,
                              size: 18,
                              color: item.category == 'electricity'
                                  ? const Color(0xFFD97706)
                                  : const Color(0xFF2563EB),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.displayTitle,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: CIColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${DateFormat.yMMMd().format(item.activityDate)} • ${item.displayAmountWithUnit}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: CIColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                item.formattedEmissions,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: CIColors.forest800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'authoritative calc',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: CIColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 10),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 17, color: CIColors.textSecondary),
                            tooltip: 'Edit Activity',
                            onPressed: () => AddActivityDialog.show(context, initialActivity: item),
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 17, color: Color(0xFFEF4444)),
                            tooltip: 'Delete Activity',
                            onPressed: () => _confirmDelete(context, item),
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      width: double.infinity,
      decoration: BoxDecoration(
        color: CIColors.surfaceOffWhite,
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
        border: Border.all(color: CIColors.borderLight, width: 1),
      ),
      child: Center(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco_outlined, size: 28, color: CIColors.forest800),
            ),
            const SizedBox(height: 12),
            const Text(
              'No activities recorded yet',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: CIColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: const Text(
                'Log your daily transport (car, bus, train) or household electricity consumption to start monitoring your emissions.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: CIColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            CIButton(
              label: 'Add Your First Activity',
              width: 200,
              height: 40,
              onPressed: onAddActivity,
            ),
          ],
        ),
      ),
    );
  }
}
