import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/ci_auth_layout.dart';
import '../../../../shared/widgets/ci_button.dart';
import '../../../../shared/widgets/ci_text_field.dart';
import '../../../../shared/widgets/ci_toggle.dart';
import '../../models/user_model.dart';
import '../controllers/auth_controller.dart';

class EnterpriseSignupPage extends ConsumerStatefulWidget {
  const EnterpriseSignupPage({super.key});

  @override
  ConsumerState<EnterpriseSignupPage> createState() => _EnterpriseSignupPageState();
}

class _EnterpriseSignupPageState extends ConsumerState<EnterpriseSignupPage> {
  int _currentStep = 1;

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();
  final _formKey3 = GlobalKey<FormState>();
  final _formKey4 = GlobalKey<FormState>();

  // Step 1: Admin Credentials
  final _fullNameController = TextEditingController();
  final _workEmailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Step 2: Organization Profile
  final _orgNameController = TextEditingController();
  final _websiteController = TextEditingController();
  final _industryController = TextEditingController();
  final _countryController = TextEditingController();
  String _orgSize = '51-250';

  // Step 3: Carbon & ESG Goals
  final _objectivesController = TextEditingController();
  final _accountingNeedsController = TextEditingController();
  final _reportingFrameworksController = TextEditingController();

  // Step 4: Workspace & Invites
  final _workspaceNameController = TextEditingController(text: 'Primary Headquarters');
  final _inviteEmailsController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _workEmailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _orgNameController.dispose();
    _websiteController.dispose();
    _industryController.dispose();
    _countryController.dispose();
    _objectivesController.dispose();
    _accountingNeedsController.dispose();
    _reportingFrameworksController.dispose();
    _workspaceNameController.dispose();
    _inviteEmailsController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 1 && _formKey1.currentState!.validate()) {
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2 && _formKey2.currentState!.validate()) {
      setState(() => _currentStep = 3);
    } else if (_currentStep == 3 && _formKey3.currentState!.validate()) {
      setState(() => _currentStep = 4);
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _submit() async {
    if (!_formKey4.currentState!.validate()) return;

    List<String>? invites;
    if (_inviteEmailsController.text.trim().isNotEmpty) {
      invites = _inviteEmailsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final success = await ref.read(authControllerProvider.notifier).registerEnterprise(
          fullName: _fullNameController.text,
          workEmail: _workEmailController.text,
          phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text,
          password: _passwordController.text,
          confirmPassword: _confirmPasswordController.text,
          organizationName: _orgNameController.text,
          website: _websiteController.text.trim().isEmpty ? null : _websiteController.text,
          industry: _industryController.text.trim().isEmpty ? null : _industryController.text,
          country: _countryController.text.trim().isEmpty ? null : _countryController.text,
          organizationSize: _orgSize,
          sustainabilityObjectives:
              _objectivesController.text.trim().isEmpty ? null : _objectivesController.text,
          carbonAccountingNeeds: _accountingNeedsController.text.trim().isEmpty
              ? null
              : _accountingNeedsController.text,
          reportingFrameworks: _reportingFrameworksController.text.trim().isEmpty
              ? null
              : _reportingFrameworksController.text,
          workspaceName: _workspaceNameController.text.trim().isEmpty
              ? 'Primary Headquarters'
              : _workspaceNameController.text,
          inviteEmails: invites,
        );

    if (success && mounted) {
      context.go('/enterprise/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return CIAuthLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Account Type Selector: Personal vs Enterprise
          CIToggle<AccountType>(
            options: const [
              CIToggleOption(
                value: AccountType.enterprise,
                label: 'Enterprise Account',
                icon: Icons.business_outlined,
              ),
              CIToggleOption(
                value: AccountType.personal,
                label: 'Personal Account',
                icon: Icons.person_outline,
              ),
            ],
            selectedValue: AccountType.enterprise,
            onChanged: (val) {
              if (val == AccountType.personal) {
                context.go('/register/personal');
              }
            },
          ),

          const SizedBox(height: CISpacing.lg),

          // Step Counter / Breadcrumb
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: CIColors.forestBadgeBg,
                  borderRadius: BorderRadius.circular(CISpacing.radiusXs),
                ),
                child: Text(
                  'STEP $_currentStep OF 4',
                  style: CITypography.badge.copyWith(
                    color: CIColors.forest800,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => context.go('/login'),
                child: const Text(
                  'Back to Sign In',
                  style: TextStyle(
                    fontSize: 13,
                    color: CIColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: CISpacing.sm),

          Text(
            _getStepTitle(),
            style: CITypography.h1,
          ),
          const SizedBox(height: 4),
          Text(
            _getStepSubtitle(),
            style: CITypography.subtitle,
          ),

          const SizedBox(height: CISpacing.lg),

          // Error banner
          if (authState.errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                border: Border.all(color: const Color(0xFFFCA5A5), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, size: 16, color: CIColors.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      authState.errorMessage!,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 14, color: CIColors.textSecondary),
                    onPressed: () {
                      ref.read(authControllerProvider.notifier).clearError();
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CISpacing.md),
          ],

          // Step forms
          if (_currentStep == 1) _buildStep1(),
          if (_currentStep == 2) _buildStep2(),
          if (_currentStep == 3) _buildStep3(),
          if (_currentStep == 4) _buildStep4(authState.isLoading),
        ],
      ),
    );
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 1:
        return 'Administrator Account';
      case 2:
        return 'Organization Profile';
      case 3:
        return 'Carbon Accounting Scope';
      case 4:
        return 'Workspace & Team';
      default:
        return 'Enterprise Registration';
    }
  }

  String _getStepSubtitle() {
    switch (_currentStep) {
      case 1:
        return 'Your primary enterprise administrator credentials.';
      case 2:
        return 'Corporate entity details for emissions boundary allocation.';
      case 3:
        return 'Specify targets, disclosure frameworks and scope priorities.';
      case 4:
        return 'Configure your initial operational site and invite collaborators.';
      default:
        return '';
    }
  }

  Widget _buildStep1() {
    return Form(
      key: _formKey1,
      child: Column(
        children: [
          CITextField(
            label: 'Full name',
            hintText: 'Jane Smith',
            controller: _fullNameController,
            validator: (v) => CIValidators.required(v, 'Full name is required'),
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Work email address',
            hintText: 'jane@enterprise.com',
            controller: _workEmailController,
            keyboardType: TextInputType.emailAddress,
            validator: CIValidators.email,
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Phone number (optional)',
            hintText: '+1 (555) 000-0000',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Password',
            hintText: 'At least 8 characters',
            controller: _passwordController,
            isPassword: true,
            validator: CIValidators.password,
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Confirm password',
            hintText: 'Re-enter your password',
            controller: _confirmPasswordController,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: (v) => CIValidators.confirmPassword(v, _passwordController.text),
            onFieldSubmitted: (_) => _nextStep(),
          ),
          const SizedBox(height: CISpacing.xl),
          CIButton(
            label: 'Continue to Step 2',
            onPressed: _nextStep,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _formKey2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CITextField(
            label: 'Organization / Company name',
            hintText: 'e.g. Acme Corporation',
            controller: _orgNameController,
            validator: (v) => CIValidators.required(v, 'Company name is required'),
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Corporate website',
            hintText: 'https://acme.corp',
            controller: _websiteController,
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: CISpacing.md),
          Row(
            children: [
              Expanded(
                child: CITextField(
                  label: 'Industry',
                  hintText: 'e.g. Manufacturing',
                  controller: _industryController,
                ),
              ),
              const SizedBox(width: CISpacing.sm),
              Expanded(
                child: CITextField(
                  label: 'Headquarters country',
                  hintText: 'e.g. Germany',
                  controller: _countryController,
                ),
              ),
            ],
          ),
          const SizedBox(height: CISpacing.md),
          Text(
            'Company size',
            style: CITypography.label,
          ),
          const SizedBox(height: CISpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: _orgSize,
            decoration: const InputDecoration(),
            items: const [
              DropdownMenuItem(value: '1-50', child: Text('1 - 50 employees')),
              DropdownMenuItem(value: '51-250', child: Text('51 - 250 employees')),
              DropdownMenuItem(value: '251-1000', child: Text('251 - 1,000 employees')),
              DropdownMenuItem(value: '1000+', child: Text('1,000+ enterprise employees')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _orgSize = val);
            },
          ),
          const SizedBox(height: CISpacing.xl),
          Row(
            children: [
              Expanded(
                child: CIButton(
                  label: 'Back',
                  variant: CIButtonVariant.outline,
                  onPressed: _prevStep,
                ),
              ),
              const SizedBox(width: CISpacing.sm),
              Expanded(
                flex: 2,
                child: CIButton(
                  label: 'Continue to Step 3',
                  onPressed: _nextStep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep3() {
    return Form(
      key: _formKey3,
      child: Column(
        children: [
          CITextField(
            label: 'Sustainability & Net-Zero objectives',
            hintText: 'e.g. Net zero Scope 1 & 2 by 2030, 40% Scope 3 reduction by 2035',
            controller: _objectivesController,
            maxLines: 2,
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Key carbon accounting needs',
            hintText: 'e.g. Facility electricity telemetry, fleet fuel combustion, supplier data',
            controller: _accountingNeedsController,
            maxLines: 2,
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Applicable reporting frameworks (optional)',
            hintText: 'e.g. GHG Protocol Corporate Standard, CSRD / ESRS, SEC ESG, CDP',
            controller: _reportingFrameworksController,
          ),
          const SizedBox(height: CISpacing.xl),
          Row(
            children: [
              Expanded(
                child: CIButton(
                  label: 'Back',
                  variant: CIButtonVariant.outline,
                  onPressed: _prevStep,
                ),
              ),
              const SizedBox(width: CISpacing.sm),
              Expanded(
                flex: 2,
                child: CIButton(
                  label: 'Continue to Step 4',
                  onPressed: _nextStep,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep4(bool isLoading) {
    return Form(
      key: _formKey4,
      child: Column(
        children: [
          CITextField(
            label: 'Default operational workspace name',
            hintText: 'Primary Headquarters',
            controller: _workspaceNameController,
            validator: (v) => CIValidators.required(v, 'Workspace name is required'),
          ),
          const SizedBox(height: CISpacing.md),
          CITextField(
            label: 'Invite team members (comma-separated, optional)',
            hintText: 'analyst@enterprise.com, manager@enterprise.com',
            controller: _inviteEmailsController,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: CISpacing.xl),
          Row(
            children: [
              Expanded(
                child: CIButton(
                  label: 'Back',
                  variant: CIButtonVariant.outline,
                  onPressed: _prevStep,
                ),
              ),
              const SizedBox(width: CISpacing.sm),
              Expanded(
                flex: 2,
                child: CIButton(
                  label: 'Launch Enterprise Suite',
                  isLoading: isLoading,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
