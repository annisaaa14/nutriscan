import 'package:flutter/material.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/onboarding/domain/entities/onboarding_page_entity.dart';
import 'package:nutriscan/features/onboarding/presentation/widgets/onboarding_illustration.dart';

class OnboardingPageView extends StatelessWidget {
  const OnboardingPageView({super.key, required this.page});

  final OnboardingPageEntity page;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: Center(
              child: OnboardingIllustration(type: page.illustration),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, AppSpacing.md, 28, AppSpacing.sm),
            child: Column(
              children: [
                Text(
                  page.title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}