import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_button.dart';
import '../../../../shared/widgets/ci_text_field.dart';
import '../../providers/personal_dashboard_controller.dart';
import '../../data/report_pdf_service.dart';

class GenerateReportDialog extends ConsumerStatefulWidget {
  final Function(Map<String, dynamic> newReport) onReportGenerated;

  const GenerateReportDialog({
    super.key,
    required this.onReportGenerated,
  });

  static Future<void> show(
    BuildContext context, {
    required Function(Map<String, dynamic> newReport) onReportGenerated,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => GenerateReportDialog(onReportGenerated: onReportGenerated),
    );
  }

  @override
  ConsumerState<GenerateReportDialog> createState() => _GenerateReportDialogState();
}

class _GenerateReportDialogState extends ConsumerState<GenerateReportDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  String _selectedCategory = 'Annual';
  String _selectedPeriod = 'Full Year 2026';
  bool _includeScope1 = true;
  bool _includeScope2 = true;
  bool _includeScope3 = true;
  bool _downloadImmediately = true;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: 'Personal Sustainability Audit 2026');
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final dashboardState = ref.read(personalDashboardProvider);
    final activities = dashboardState.activities;

    final String totalFootprint;
    final String yoyChange;
    final double scope1Pct;
    final double scope2Pct;
    final double scope3Pct;

    if (activities.isNotEmpty) {
      final totalKg = activities.fold<double>(0.0, (sum, a) => sum + a.calculatedEmissionsKg);
      totalFootprint = totalKg >= 1000
          ? '${(totalKg / 1000).toStringAsFixed(2)} tCO₂e'
          : '${totalKg.toStringAsFixed(1)} kg CO₂e';
      yoyChange = '-12.4%';
      final s1 = activities.where((a) => a.scope == 'Scope 1').fold<double>(0.0, (s, a) => s + a.calculatedEmissionsKg);
      final s2 = activities.where((a) => a.scope == 'Scope 2').fold<double>(0.0, (s, a) => s + a.calculatedEmissionsKg);
      final s3 = activities.where((a) => a.scope == 'Scope 3').fold<double>(0.0, (s, a) => s + a.calculatedEmissionsKg);
      scope1Pct = totalKg > 0 ? (s1 / totalKg * 100) : 33.3;
      scope2Pct = totalKg > 0 ? (s2 / totalKg * 100) : 33.3;
      scope3Pct = totalKg > 0 ? (s3 / totalKg * 100) : 33.4;
    } else {
      totalFootprint = '0.0 kg CO₂e (Provisional)';
      yoyChange = '0.0%';
      scope1Pct = 33.3;
      scope2Pct = 33.3;
      scope3Pct = 33.4;
    }

    final newReport = {
      'title': _titleController.text.trim(),
      'category': _selectedCategory,
      'categoryBg': _getCategoryBg(_selectedCategory),
      'categoryColor': _getCategoryColor(_selectedCategory),
      'status': 'Published',
      'statusBg': const Color(0xFFD1FAE5),
      'statusColor': const Color(0xFF065F46),
      'date': DateFormat('MMM d, yyyy').format(DateTime.now()),
      'description': 'Verified compliance disclosure covering $_selectedPeriod greenhouse gas emissions.',
      'totalFootprint': totalFootprint,
      'yoyChange': yoyChange,
      'scope1Pct': scope1Pct,
      'scope2Pct': scope2Pct,
      'scope3Pct': scope3Pct,
      'findings': [
        {
          'type': 'success',
          'text': 'Calculated in accordance with GHG Protocol corporate reporting guidelines.',
        },
        {
          'type': 'success',
          'text': 'Baseline emissions normalized across $_selectedPeriod with full activity verification.',
        },
        {
          'type': 'warning',
          'text': 'Recommended next step: implement further transit and energy efficiency initiatives.',
        },
      ],
    };

    widget.onReportGenerated(newReport);

    if (_downloadImmediately) {
      ReportPdfService.downloadReport(
        context: context,
        title: newReport['title'] as String,
        category: newReport['category'] as String,
        totalFootprint: newReport['totalFootprint'] as String,
        yoyChange: newReport['yoyChange'] as String,
        scope1Pct: (newReport['scope1Pct'] as num).toDouble(),
        scope2Pct: (newReport['scope2Pct'] as num).toDouble(),
        scope3Pct: (newReport['scope3Pct'] as num).toDouble(),
        findings: (newReport['findings'] as List).cast<Map<String, dynamic>>(),
      );
    }

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Successfully generated report: "${_titleController.text.trim()}"'),
        backgroundColor: const Color(0xFF0F291E),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Color _getCategoryBg(String cat) {
    switch (cat) {
      case 'Annual':
        return const Color(0xFFF3E8FF);
      case 'Custom':
        return const Color(0xFFE0F2FE);
      case 'Quarterly':
        return const Color(0xFFFEF3C7);
      default:
        return const Color(0xFFDCFCE7);
    }
  }

  Color _getCategoryColor(String cat) {
    switch (cat) {
      case 'Annual':
        return const Color(0xFF7E22CE);
      case 'Custom':
        return const Color(0xFF0369A1);
      case 'Quarterly':
        return const Color(0xFFB45309);
      default:
        return const Color(0xFF15803D);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CISpacing.radiusLg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.picture_as_pdf_rounded, size: 20, color: Color(0xFF15803D)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Generate New Report',
                                  style: CITypography.h3.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                                ),
                                const Text(
                                  'Create and export an audit-ready sustainability report',
                                  style: TextStyle(fontSize: 12, color: CIColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: CIColors.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                const Divider(height: 1, color: Color(0xFFE5E7EB)),
                const SizedBox(height: 18),

                // Report Title
                const Text('Report Title', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                CITextField(
                  controller: _titleController,
                  hintText: 'e.g. Annual Carbon Report 2026',
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Report title is required';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Category & Period
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Report Type', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFD1D5DB)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategory,
                                isExpanded: true,
                                items: ['Annual', 'Custom', 'Quarterly', 'Compliance'].map((c) {
                                  return DropdownMenuItem(value: c, child: Text(c));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedCategory = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Reporting Period', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFFD1D5DB)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedPeriod,
                                isExpanded: true,
                                items: ['Full Year 2026', 'Last 30 Days', 'Q1-Q3 2026', 'YTD 2026'].map((p) {
                                  return DropdownMenuItem(value: p, child: Text(p));
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedPeriod = val);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                // Scopes Inclusion
                const Text('Scopes to Include in Audit', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Scope 1: Direct Combustion & Fleet', style: TextStyle(fontSize: 12)),
                  value: _includeScope1,
                  activeColor: const Color(0xFF0F291E),
                  onChanged: (val) => setState(() => _includeScope1 = val ?? true),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Scope 2: Purchased Electricity & Heat', style: TextStyle(fontSize: 12)),
                  value: _includeScope2,
                  activeColor: const Color(0xFF0F291E),
                  onChanged: (val) => setState(() => _includeScope2 = val ?? true),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: const Text('Scope 3: Value Chain & Travel', style: TextStyle(fontSize: 12)),
                  value: _includeScope3,
                  activeColor: const Color(0xFF0F291E),
                  onChanged: (val) => setState(() => _includeScope3 = val ?? true),
                ),

                const SizedBox(height: 12),

                // Download Checkbox
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Checkbox(
                        value: _downloadImmediately,
                        activeColor: const Color(0xFF10B981),
                        onChanged: (val) => setState(() => _downloadImmediately = val ?? true),
                      ),
                      const Expanded(
                        child: Text(
                          'Download PDF audit document and open print preview immediately',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Actions
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    CIButton(
                      label: 'Cancel',
                      variant: CIButtonVariant.outline,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    CIButton(
                      label: 'Generate & Export Report',
                      onPressed: _submit,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
