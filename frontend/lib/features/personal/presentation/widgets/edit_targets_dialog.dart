import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_button.dart';
import '../../../../shared/widgets/ci_text_field.dart';
import '../../providers/targets_controller.dart';

class EditTargetsDialog extends ConsumerStatefulWidget {
  const EditTargetsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) => const EditTargetsDialog(),
    );
  }

  @override
  ConsumerState<EditTargetsDialog> createState() => _EditTargetsDialogState();
}

class _EditTargetsDialogState extends ConsumerState<EditTargetsDialog> {
  final _formKey = GlobalKey<FormState>();

  late int _baselineYear;
  late TextEditingController _baselineEmissionsController;
  late int _targetYear;
  late double _overallReductionPct;
  late double _scope1TargetPct;
  late double _scope2TargetPct;
  late double _scope3TargetPct;
  late String _framework;

  @override
  void initState() {
    super.initState();
    final targets = ref.read(targetsProvider);
    _baselineYear = targets.baselineYear;
    _baselineEmissionsController = TextEditingController(
      text: targets.baselineEmissions > 0 ? targets.baselineEmissions.toStringAsFixed(0) : '13980',
    );
    _targetYear = targets.targetYear;
    _overallReductionPct = targets.overallReductionPct.abs();
    _scope1TargetPct = targets.scope1TargetPct.abs();
    _scope2TargetPct = targets.scope2TargetPct.abs();
    _scope3TargetPct = targets.scope3TargetPct.abs();
    _framework = targets.framework;
  }

  @override
  void dispose() {
    _baselineEmissionsController.dispose();
    super.dispose();
  }

  double get _currentBaselineEmissions {
    return double.tryParse(_baselineEmissionsController.text.replaceAll(',', '').trim()) ?? 13980.0;
  }

  double get _projectedTargetEmissions {
    final base = _currentBaselineEmissions;
    return (base * (1.0 - (_overallReductionPct / 100.0))).clamp(0.0, base);
  }

  void _saveTargets() {
    if (!_formKey.currentState!.validate()) return;

    final baselineEmissions = _currentBaselineEmissions;

    ref.read(targetsProvider.notifier).updateTargets(
      baselineYear: _baselineYear,
      baselineEmissions: baselineEmissions,
      targetYear: _targetYear,
      overallReductionPct: -_overallReductionPct,
      scope1TargetPct: -_scope1TargetPct,
      scope2TargetPct: -_scope2TargetPct,
      scope3TargetPct: -_scope3TargetPct,
      framework: _framework,
    );

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Decarbonisation targets updated! Target Year: $_targetYear, Reduction: -${_overallReductionPct.toStringAsFixed(1)}% (${_projectedTargetEmissions.toStringAsFixed(0)} tCO₂e)',
        ),
        backgroundColor: const Color(0xFF0F291E),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectedTarget = _projectedTargetEmissions;
    final totalReduction = _currentBaselineEmissions - projectedTarget;
    final years = (_targetYear - 2026).clamp(1, 30);
    final annualRate = _overallReductionPct / years;

    final isSmall = MediaQuery.sizeOf(context).width < 500;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(CISpacing.radiusLg)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 820),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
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
                            child: const Icon(Icons.track_changes_rounded, size: 20, color: Color(0xFF15803D)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Configure Decarbonisation Targets',
                                  style: CITypography.h3.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
                                ),
                                const Text(
                                  'Establish baseline emissions and science-based milestones',
                                  style: TextStyle(fontSize: 12, color: CIColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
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

                // ── 1. Baseline Configuration ────────────────────────────────
                const Text(
                  '1. Baseline Configuration',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 12),
                if (isSmall) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Baseline Year', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _baselineYear,
                            isExpanded: true,
                            items: [2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025].map((y) {
                              return DropdownMenuItem(value: y, child: Text('$y'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _baselineYear = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Baseline Emissions (tCO₂e)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      CITextField(
                        controller: _baselineEmissionsController,
                        hintText: 'e.g. 13980',
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Required';
                          final numVal = double.tryParse(val.replaceAll(',', '').trim());
                          if (numVal == null || numVal <= 0) return 'Must be > 0';
                          return null;
                        },
                      ),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Baseline Year', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFD1D5DB)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _baselineYear,
                                  isExpanded: true,
                                  items: [2018, 2019, 2020, 2021, 2022, 2023, 2024, 2025].map((y) {
                                    return DropdownMenuItem(value: y, child: Text('$y'));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _baselineYear = val);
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
                            const Text('Baseline Emissions (tCO₂e)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            CITextField(
                              controller: _baselineEmissionsController,
                              hintText: 'e.g. 13980',
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return 'Required';
                                final numVal = double.tryParse(val.replaceAll(',', '').trim());
                                if (numVal == null || numVal <= 0) return 'Must be > 0';
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 20),

                // ── 2. Target Year & Framework ──────────────────────────────
                const Text(
                  '2. Target Horizon & Climate Framework',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 12),
                if (isSmall) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Target Milestone Year', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _targetYear,
                            isExpanded: true,
                            items: [2028, 2030, 2035, 2040, 2045, 2050].map((y) {
                              return DropdownMenuItem(value: y, child: Text('$y'));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) setState(() => _targetYear = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Framework Standard', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _framework,
                            isExpanded: true,
                            items: const [
                              DropdownMenuItem(value: 'SBTi 1.5°C Aligned', child: Text('SBTi 1.5°C Aligned')),
                              DropdownMenuItem(value: 'SBTi Well-Below 2°C', child: Text('SBTi Well-Below 2°C')),
                              DropdownMenuItem(value: 'Net-Zero 2040 Charter', child: Text('Net-Zero 2040 Charter')),
                              DropdownMenuItem(value: 'Paris Agreement (2 t/cap)', child: Text('Paris Agreement (2 t/cap)')),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _framework = val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Target Milestone Year', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFD1D5DB)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _targetYear,
                                  isExpanded: true,
                                  items: [2028, 2030, 2035, 2040, 2045, 2050].map((y) {
                                    return DropdownMenuItem(value: y, child: Text('$y'));
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) setState(() => _targetYear = val);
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
                            const Text('Framework Standard', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                border: Border.all(color: const Color(0xFFD1D5DB)),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _framework,
                                  isExpanded: true,
                                  items: const [
                                    DropdownMenuItem(value: 'SBTi 1.5°C Aligned', child: Text('SBTi 1.5°C Aligned')),
                                    DropdownMenuItem(value: 'SBTi Well-Below 2°C', child: Text('SBTi Well-Below 2°C')),
                                    DropdownMenuItem(value: 'Net-Zero 2040 Charter', child: Text('Net-Zero 2040 Charter')),
                                    DropdownMenuItem(value: 'Paris Agreement (2 t/cap)', child: Text('Paris Agreement (2 t/cap)')),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) setState(() => _framework = val);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 20),

                // ── 3. Overall Target Slider ────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Overall Reduction Target',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Text(
                        '-${_overallReductionPct.toStringAsFixed(1)}%',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF047857)),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _overallReductionPct,
                  min: 10.0,
                  max: 95.0,
                  divisions: 85,
                  activeColor: const Color(0xFF10B981),
                  inactiveColor: const Color(0xFFE5E7EB),
                  onChanged: (val) => setState(() => _overallReductionPct = val),
                ),

                const SizedBox(height: 12),

                // ── 4. Scope Breakdown Targets ──────────────────────────────
                const Text(
                  'Scope Specific Reduction Targets',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                ),
                const SizedBox(height: 10),

                // Scope 1
                _buildScopeSliderRow(
                  label: 'Scope 1 (Direct Operations & Fleet)',
                  value: _scope1TargetPct,
                  onChanged: (val) => setState(() => _scope1TargetPct = val),
                ),
                // Scope 2
                _buildScopeSliderRow(
                  label: 'Scope 2 (Purchased Electricity & Steam)',
                  value: _scope2TargetPct,
                  onChanged: (val) => setState(() => _scope2TargetPct = val),
                ),
                // Scope 3
                _buildScopeSliderRow(
                  label: 'Scope 3 (Value Chain & Upstream/Downstream)',
                  value: _scope3TargetPct,
                  onChanged: (val) => setState(() => _scope3TargetPct = val),
                ),

                const SizedBox(height: 16),

                // ── Dynamic Live Impact Preview Card ────────────────────────
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.insights_rounded, size: 16, color: Color(0xFF047857)),
                          SizedBox(width: 6),
                          Text(
                            'TARGET TRAJECTORY PREVIEW',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF047857), letterSpacing: 0.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildPreviewMiniStat('TARGET EMISSIONS', '${projectedTarget.toStringAsFixed(0)} tCO₂e'),
                          ),
                          Expanded(
                            child: _buildPreviewMiniStat('NET REDUCTION', '${totalReduction.toStringAsFixed(0)} tCO₂e'),
                          ),
                          Expanded(
                            child: _buildPreviewMiniStat('PACE REQUIRED', '${annualRate.toStringAsFixed(1)}% / yr'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Actions Row ──────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _baselineYear = 2019;
                          _baselineEmissionsController.text = '13980';
                          _targetYear = 2030;
                          _overallReductionPct = 42.0;
                          _scope1TargetPct = 50.0;
                          _scope2TargetPct = 45.0;
                          _scope3TargetPct = 30.0;
                          _framework = 'SBTi 1.5°C Aligned';
                        });
                      },
                      child: const Text('Reset to Defaults', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                    ),
                    Row(
                      children: [
                        CIButton(
                          label: 'Cancel',
                          variant: CIButtonVariant.outline,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(width: 10),
                        CIButton(
                          label: 'Save Targets',
                          onPressed: _saveTargets,
                        ),
                      ],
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

  Widget _buildScopeSliderRow({
    required String label,
    required double value,
    required ValueChanged<double> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF4B5563))),
              Text(
                '-${value.toStringAsFixed(0)}%',
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            ),
            child: Slider(
              value: value,
              min: 5.0,
              max: 90.0,
              divisions: 17,
              activeColor: const Color(0xFF132A1C),
              inactiveColor: const Color(0xFFE5E7EB),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewMiniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFF6B7280))),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
        ),
      ],
    );
  }
}
