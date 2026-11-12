import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../shared/widgets/ci_button.dart';
import '../../../../shared/widgets/ci_text_field.dart';
import '../../../../shared/widgets/ci_toggle.dart';
import 'package:carbon_intelligence/features/personal/models/activity_model.dart';
import 'package:carbon_intelligence/features/personal/providers/personal_dashboard_controller.dart';
import 'package:carbon_intelligence/features/personal/providers/sustainability_score_controller.dart';

class AddActivityDialog extends ConsumerStatefulWidget {
  final PersonalActivityModel?
  initialActivity; // Null for Add, non-null for Edit
  final String? initialCategory;

  const AddActivityDialog({
    super.key,
    this.initialActivity,
    this.initialCategory,
  });

  static Future<bool?> show(
    BuildContext context, {
    PersonalActivityModel? initialActivity,
    String? initialCategory,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AddActivityDialog(
        initialActivity: initialActivity,
        initialCategory: initialCategory,
      ),
    );
  }

  @override
  ConsumerState<AddActivityDialog> createState() => _AddActivityDialogState();
}

class _AddActivityDialogState extends ConsumerState<AddActivityDialog> {
  final _formKey = GlobalKey<FormState>();

  late String _category; // 'transportation' or 'electricity'
  late String
  _activityType; // 'car', 'motorcycle', 'bus', 'train', 'metro', 'bicycle', 'walking', 'grid_electricity'
  late DateTime _selectedDate;
  String _selectedRegion = 'GLOBAL';
  final _amountController = TextEditingController();

  final List<Map<String, dynamic>> _transportModes = [
    {
      'id': 'car',
      'label': 'Car (Gasoline / Diesel)',
      'icon': Icons.directions_car_outlined,
    },
    {
      'id': 'motorcycle',
      'label': 'Motorcycle',
      'icon': Icons.two_wheeler_outlined,
    },
    {'id': 'bus', 'label': 'Public Bus', 'icon': Icons.directions_bus_outlined},
    {
      'id': 'train',
      'label': 'Rail / Train',
      'icon': Icons.directions_train_outlined,
    },
    {'id': 'metro', 'label': 'Subway / Metro', 'icon': Icons.subway_outlined},
    {
      'id': 'bicycle',
      'label': 'Bicycle (Zero Emission)',
      'icon': Icons.pedal_bike_outlined,
    },
    {
      'id': 'walking',
      'label': 'Walking (Zero Emission)',
      'icon': Icons.directions_walk_outlined,
    },
  ];

  final List<Map<String, String>> _regions = [
    {'id': 'GLOBAL', 'label': 'Global Standard (GHG Protocol)'},
    {'id': 'US', 'label': 'United States (EPA eGRID)'},
    {'id': 'UK', 'label': 'United Kingdom (DEFRA)'},
    {'id': 'EU', 'label': 'European Union (EEA)'},
    {'id': 'IN', 'label': 'India (CEA / ARAI)'},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialActivity != null) {
      final act = widget.initialActivity!;
      _category = act.category;
      _activityType = act.activityType;
      _selectedDate = act.activityDate;
      _amountController.text = act.amount.toString();
      if (act.activityMetadata != null &&
          act.activityMetadata!['region'] != null) {
        _selectedRegion = act.activityMetadata!['region'] as String;
      }
    } else {
      _category = widget.initialCategory ?? 'transportation';
      _activityType = _category == 'electricity' ? 'grid_electricity' : 'car';
      _selectedDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String get _currentScope {
    if (_category == 'electricity') return 'Scope 2';
    if (['bus', 'train', 'metro'].contains(_activityType)) return 'Scope 3';
    return 'Scope 1';
  }

  double get _currentEstimatedEmissions {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    return ref
        .read(personalDashboardProvider.notifier)
        .calculateLocalEstimate(
          _category,
          _activityType,
          amount,
          region: _selectedRegion,
        );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: CIColors.forest800,
              onPrimary: Colors.white,
              onSurface: CIColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid positive number for amount.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
      return;
    }

    final unit = _category == 'electricity' ? 'kWh' : 'km';
    bool success;

    if (widget.initialActivity != null) {
      success = await ref
          .read(personalDashboardProvider.notifier)
          .editActivity(
            id: widget.initialActivity!.id,
            activityDate: _selectedDate,
            activityType: _activityType,
            amount: amount,
            unit: unit,
            region: _selectedRegion,
          );
    } else {
      success = await ref
          .read(personalDashboardProvider.notifier)
          .addActivity(
            activityDate: _selectedDate,
            category: _category,
            activityType: _activityType,
            amount: amount,
            unit: unit,
            region: _selectedRegion,
          );
    }

    if (mounted) {
      if (success) {
        // Trigger immediate dynamic score recalculation
        final updatedActivities = ref
            .read(personalDashboardProvider)
            .activities;
        ref
            .read(sustainabilityScoreControllerProvider.notifier)
            .recalculateFromData(activities: updatedActivities);

        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.initialActivity != null
                  ? 'Activity updated successfully!'
                  : 'Activity recorded! Calculated: ${_currentEstimatedEmissions.toStringAsFixed(2)} kg CO₂e ($_currentScope) • Sustainability Score updated',
            ),
            backgroundColor: const Color(0xFF0F291E),
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ref.read(personalDashboardProvider).errorMessage ??
                  'Could not record activity.',
            ),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialActivity != null;
    final dashboardState = ref.watch(personalDashboardProvider);

    return Dialog(
      backgroundColor: CIColors.surfaceWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(CISpacing.radiusMd),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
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
                    Text(
                      isEditing ? 'Edit Activity' : 'Log Carbon Activity',
                      style: CITypography.h2.copyWith(fontSize: 20),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 20,
                        color: CIColors.textSecondary,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isEditing
                      ? 'Update the recorded quantity or date to recalculate emissions.'
                      : 'Choose an emission activity to calculate your carbon impact.',
                  style: CITypography.subtitle.copyWith(fontSize: 13),
                ),

                const SizedBox(height: 20),

                // Category selector: Transportation vs Household Electricity
                if (!isEditing) ...[
                  CIToggle<String>(
                    options: const [
                      CIToggleOption(
                        value: 'transportation',
                        label: 'Transportation',
                        icon: Icons.directions_car_outlined,
                      ),
                      CIToggleOption(
                        value: 'electricity',
                        label: 'Electricity',
                        icon: Icons.bolt_outlined,
                      ),
                    ],
                    selectedValue: _category,
                    onChanged: (cat) {
                      setState(() {
                        _category = cat;
                        if (cat == 'electricity') {
                          _activityType = 'grid_electricity';
                        } else {
                          _activityType = 'car';
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 20),
                ],

                // Date Picker row
                Text('Activity Date', style: CITypography.label),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(CISpacing.radiusMd),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: CIColors.borderLight),
                      borderRadius: BorderRadius.circular(CISpacing.radiusMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat(
                            'EEEE, MMMM d, yyyy',
                          ).format(_selectedDate),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: CIColors.textPrimary,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: CIColors.forest800,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Transport Mode Dropdown (only for transportation)
                if (_category == 'transportation') ...[
                  Text('Transport Mode', style: CITypography.label),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _activityType,
                    decoration: const InputDecoration(),
                    items: _transportModes.map((mode) {
                      return DropdownMenuItem<String>(
                        value: mode['id'] as String,
                        child: Row(
                          children: [
                            Icon(
                              mode['icon'] as IconData,
                              size: 16,
                              color: CIColors.forest800,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              mode['label'] as String,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _activityType = val);
                    },
                  ),
                  const SizedBox(height: 16),
                ],

                // Region Dropdown (Regional emission factors)
                Text('Region / Standards Factor', style: CITypography.label),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _selectedRegion,
                  decoration: const InputDecoration(),
                  items: _regions.map((reg) {
                    return DropdownMenuItem<String>(
                      value: reg['id']!,
                      child: Text(
                        reg['label']!,
                        style: const TextStyle(fontSize: 13.5),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRegion = val);
                  },
                ),
                const SizedBox(height: 16),

                // Amount input (Distance in km or Electricity in kWh)
                CITextField(
                  label: _category == 'transportation'
                      ? 'Distance (Kilometers)'
                      : 'Electricity Consumption (kWh)',
                  hintText: _category == 'transportation'
                      ? 'e.g. 15.5'
                      : 'e.g. 120.0',
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return 'Amount is required';
                    final parsed = double.tryParse(v.trim());
                    if (parsed == null || parsed <= 0)
                      return 'Please enter a valid positive number';
                    return null;
                  },
                  onChanged: (_) => setState(() {}),
                ),

                const SizedBox(height: 20),

                // Estimated Carbon Calculation Preview Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(CISpacing.radiusMd),
                    border: Border.all(color: const Color(0xFFBBF7D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.eco_outlined,
                        color: CIColors.forest800,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                const Text(
                                  'Authoritative Calculation Preview',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF166534),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: const Color(0xFF86EFAC),
                                    ),
                                  ),
                                  child: Text(
                                    _currentScope,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF166534),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_currentEstimatedEmissions.toStringAsFixed(2)} kg CO₂e',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: CIColors.forest800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: CIButton(
                        label: 'Cancel',
                        variant: CIButtonVariant.outline,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: CIButton(
                        label: isEditing ? 'Save Changes' : 'Record Activity',
                        isLoading: dashboardState.isSubmitting,
                        onPressed: _submit,
                      ),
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
