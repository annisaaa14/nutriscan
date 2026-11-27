import 'package:flutter/material.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/theme/app_colors.dart';

/// Informational note. Neutral green by default; amber when [isWarning].
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.isWarning = false,
  });

  final String? title;
  final String message;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final accent = isWarning ? AppColors.warning : AppColors.primaryDark;
    final background = isWarning
        ? AppColors.warning.withValues(alpha: 0.12)
        : AppColors.primarySoft;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: isWarning
            ? Border.all(color: AppColors.warning.withValues(alpha: 0.4))
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: accent),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}