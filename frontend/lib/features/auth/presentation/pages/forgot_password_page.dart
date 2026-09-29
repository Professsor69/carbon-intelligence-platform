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
import '../controllers/auth_controller.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).forgotPassword(
          _emailController.text,
        );

    if (success && mounted) {
      setState(() {
        _submitted = true;
      });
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
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, size: 20, color: CIColors.textPrimary),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => context.go('/login'),
              ),
              const SizedBox(width: 8),
              Text(
                'Back to sign in',
                style: CITypography.label.copyWith(color: CIColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: CISpacing.lg),
          Text(
            'Reset Password',
            style: CITypography.h1,
          ),
          const SizedBox(height: 6),
          Text(
            'Enter the verified email address associated with your personal or enterprise account.',
            style: CITypography.subtitle,
          ),
          const SizedBox(height: CISpacing.xl),

          if (_submitted) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(CISpacing.radiusMd),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: CIColors.success, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Instructions Dispatched',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'If an account exists for ${_emailController.text}, we have dispatched instructions with a time-limited secure reset link.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF166534),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CISpacing.xl),
            CIButton(
              label: 'Return to Login',
              variant: CIButtonVariant.outline,
              onPressed: () => context.go('/login'),
            ),
          ] else ...[
            if (authState.errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(CISpacing.radiusSm),
                  border: Border.all(color: const Color(0xFFFCA5A5), width: 1),
                ),
                child: Text(
                  authState.errorMessage!,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF991B1B)),
                ),
              ),
              const SizedBox(height: CISpacing.md),
            ],
            Form(
              key: _formKey,
              child: Column(
                children: [
                  CITextField(
                    label: 'Email address',
                    hintText: 'you@company.com',
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    validator: CIValidators.email,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: CISpacing.xl),
                  CIButton(
                    label: 'Send Reset Link',
                    isLoading: authState.isLoading,
                    onPressed: _submit,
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
