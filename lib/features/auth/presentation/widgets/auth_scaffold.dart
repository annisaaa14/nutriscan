import 'package:flutter/material.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/shared/widgets/app_logo.dart';

/// Shared layout for the Login and Register screens:
/// logo, title, subtitle, form, footer.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    required this.footer,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppLogo(size: 64),
                  const SizedBox(height: AppSpacing.xl),
                  Text(title, style: textTheme.headlineLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subtitle,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  child,
                  const SizedBox(height: AppSpacing.lg),
                  Center(child: footer),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}