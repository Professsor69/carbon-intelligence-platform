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
import '../controllers/auth_controller.dart';
import '../../models/user_model.dart';
import '../widgets/social_auth_button.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  AccountType _accountType = AccountType.enterprise;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
          accountType: _accountType,
          rememberMe: _rememberMe,
        );

    if (success && mounted) {
      if (_accountType == AccountType.enterprise) {
        context.go('/enterprise/dashboard');
      } else {
        context.go('/personal/dashboard');
      }
    }
  }

  void _handleGoogleSignIn() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Redirecting to Google Enterprise Identity Provider...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return CIAuthLayout(
      child: Form(
        key: _formKey,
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
              selectedValue: _accountType,
              onChanged: (val) {
                setState(() {
                  _accountType = val;
                });
              },
            ),

            const SizedBox(height: CISpacing.xl),

            // Header matching reference image: "Welcome back"
            Text(
              'Welcome back',
              style: CITypography.h1,
            ),
            const SizedBox(height: 6),
            Text(
              _accountType == AccountType.enterprise
                  ? 'Sign in to your enterprise account'
                  : 'Sign in to your personal carbon account',
              style: CITypography.subtitle,
            ),

            const SizedBox(height: CISpacing.lg),

            // Error display if any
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
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF991B1B),
                        ),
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

            // Email Address Input
            CITextField(
              label: 'Email address',
              hintText: _accountType == AccountType.enterprise
                  ? 'you@company.com'
                  : 'you@example.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              validator: CIValidators.email,
            ),

            const SizedBox(height: CISpacing.md),

            // Password Input with show/hide
            CITextField(
              label: 'Password',
              hintText: '••••••••',
              controller: _passwordController,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (v) => CIValidators.required(v, 'Password is required'),
              onFieldSubmitted: (_) => _submit(),
            ),

            const SizedBox(height: CISpacing.sm),

            // Remember me + Forgot password row (full-width spaced)
            SizedBox(
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Flexible(
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            _rememberMe = !_rememberMe;
                          });
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: Checkbox(
                                value: _rememberMe,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                onChanged: (val) {
                                  setState(() {
                                    _rememberMe = val ?? false;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Remember me',
                                style: CITypography.bodyMuted.copyWith(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.push('/forgot-password'),
                      child: Text(
                        'Forgot password?',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: CIColors.forest800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: CISpacing.lg),

            // Sign In Button
            CIButton(
              label: 'Sign In',
              isLoading: authState.isLoading,
              onPressed: _submit,
            ),

            const SizedBox(height: CISpacing.lg),

            // Divider: --- or ---
            Row(
              children: [
                const Expanded(
                  child: Divider(color: CIColors.borderLight, height: 1),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'or',
                    style: TextStyle(
                      fontSize: 12,
                      color: CIColors.textMuted,
                    ),
                  ),
                ),
                const Expanded(
                  child: Divider(color: CIColors.borderLight, height: 1),
                ),
              ],
            ),

            const SizedBox(height: CISpacing.lg),

            // Google OAuth Button
            SocialAuthButton(
              onPressed: _handleGoogleSignIn,
            ),

            const SizedBox(height: CISpacing.md),

            // Demo Platform Access Button (One-click entry to selected platform mode)
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                onPressed: () {
                  if (_accountType == AccountType.enterprise) {
                    context.go('/enterprise/dashboard');
                  } else {
                    context.go('/personal/dashboard');
                  }
                },
                icon: const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF0F291E)),
                label: Text(
                  _accountType == AccountType.enterprise
                      ? 'Explore Enterprise Demo (Acme Corp)'
                      : 'Explore Personal Demo Platform',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F291E),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF86EFAC), width: 1.5),
                  backgroundColor: const Color(0xFFF0FDF4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ),

            const SizedBox(height: CISpacing.xl),

            // Bottom message:
            // "Don't have an account? Contact your administrator" or Sign up
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: CITypography.bodyMuted.copyWith(fontSize: 13),
                  ),
                  if (_accountType == AccountType.enterprise) ...[
                    GestureDetector(
                      onTap: () => context.push('/register/enterprise'),
                      child: Text(
                        'Register your organization',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: CIColors.forest800,
                        ),
                      ),
                    ),
                  ] else ...[
                    GestureDetector(
                      onTap: () => context.push('/register/personal'),
                      child: Text(
                        'Create personal account',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: CIColors.forest800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
