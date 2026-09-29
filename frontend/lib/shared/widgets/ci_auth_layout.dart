import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/utils/responsive.dart';
import '../../features/auth/presentation/widgets/auth_branding_panel.dart';

class CIAuthLayout extends StatelessWidget {
  final Widget child;
  final double formMaxWidth;

  const CIAuthLayout({
    super.key,
    required this.child,
    this.formMaxWidth = 420.0,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CIColors.surfaceWhite,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= CIResponsive.tabletBreakpoint;
          final isTablet = constraints.maxWidth >= CIResponsive.mobileBreakpoint && !isDesktop;

          if (isDesktop) {
            return Row(
              children: [
                // Left 55% Deep Green Branding Panel
                const Expanded(
                  flex: 55,
                  child: AuthBrandingPanel(),
                ),

                // Right 45% Auth Form Canvas
                Expanded(
                  flex: 45,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: formMaxWidth),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          if (isTablet) {
            return Row(
              children: [
                // Left 40% Tablet Branding
                const Expanded(
                  flex: 40,
                  child: AuthBrandingPanel(),
                ),

                // Right 60% Form Canvas
                Expanded(
                  flex: 60,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: formMaxWidth),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          // Mobile: Vertical Stack
          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const AuthBrandingPanel(isCompact: true),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: formMaxWidth),
                      child: child,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
