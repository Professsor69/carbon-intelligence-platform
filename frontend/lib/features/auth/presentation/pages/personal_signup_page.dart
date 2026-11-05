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

class PersonalSignupPage extends ConsumerStatefulWidget {
  const PersonalSignupPage({super.key});

  @override
  ConsumerState<PersonalSignupPage> createState() => _PersonalSignupPageState();
}

class _PersonalSignupPageState extends ConsumerState<PersonalSignupPage> {
  int _currentStep = 1;

  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  // Step 1 Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Step 2 Controllers
  final _countryController = TextEditingController();
  final _cityController = TextEditingController();
  final _occupationController = TextEditingController();
  final _goalsController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _countryController.dispose();
    _cityController.dispose();
    _occupationController.dispose();
    _goalsController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_formKey1.currentState!.validate()) {
      setState(() {
        _currentStep = 2;
      });
    }
  }

  void _prevStep() {
    setState(() {
      _currentStep = 1;
    });
  }

  Future<void> _submit() async {
    if (!_formKey2.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).registerPersonal(
          firstName: _firstNameController.text,
          lastName: _lastNameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          confirmPassword: _confirmPasswordController.text,
          country: _countryController.text.trim().isEmpty ? null : _countryController.text,
          city: _cityController.text.trim().isEmpty ? null : _cityController.text,
          occupation: _occupationController.text.trim().isEmpty ? null : _occupationController.text,
          sustainabilityGoals: _goalsController.text.trim().isEmpty ? null : _goalsController.text,
        );

    if (success && mounted) {
      context.go('/personal/dashboard');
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
                value: AccountType.personal,
                label: 'Personal Account',
                icon: Icons.person_outline,
              ),
              CIToggleOption(
                value: AccountType.enterprise,
                label: 'Enterprise Account',
                icon: Icons.business_outlined,
              ),
            ],
            selectedValue: AccountType.personal,
            onChanged: (val) {
              if (val == AccountType.enterprise) {
                context.go('/register/enterprise');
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
                  'STEP $_currentStep OF 2',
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
            _currentStep == 1 ? 'Create Personal Account' : 'Sustainability Profile',
            style: CITypography.h1,
          ),
          const SizedBox(height: 4),
          Text(
            _currentStep == 1
                ? 'Begin tracking your individual carbon footprint and reduction goals.'
                : 'Help us calibrate your baseline and localized emission calculations.',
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

          if (_currentStep == 1) ...[
            Form(
              key: _formKey1,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CITextField(
                          label: 'First name',
                          hintText: 'Jane',
                          controller: _firstNameController,
                          validator: (v) => CIValidators.required(v, 'Required'),
                        ),
                      ),
                      const SizedBox(width: CISpacing.sm),
                      Expanded(
                        child: CITextField(
                          label: 'Last name',
                          hintText: 'Doe',
                          controller: _lastNameController,
                          validator: (v) => CIValidators.required(v, 'Required'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CISpacing.md),
                  CITextField(
                    label: 'Email address',
                    hintText: 'jane@example.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: CIValidators.email,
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
            ),
          ] else ...[
            Form(
              key: _formKey2,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CITextField(
                          label: 'Country',
                          hintText: 'e.g. United Kingdom',
                          controller: _countryController,
                        ),
                      ),
                      const SizedBox(width: CISpacing.sm),
                      Expanded(
                        child: CITextField(
                          label: 'City',
                          hintText: 'e.g. London',
                          controller: _cityController,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CISpacing.md),
                  CITextField(
                    label: 'Occupation',
                    hintText: 'e.g. Sustainability Researcher',
                    controller: _occupationController,
                  ),
                  const SizedBox(height: CISpacing.md),
                  CITextField(
                    label: 'Primary sustainability goal',
                    hintText: 'e.g. Halve household emissions, transition to EV',
                    controller: _goalsController,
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
                          label: 'Complete Registration',
                          isLoading: authState.isLoading,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
