import 'package:flutter/material.dart';

import 'package:nutriscan/core/constants/app_constants.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/core/theme/app_shadows.dart';

/// NutriScan logo built only from Flutter widgets (works offline):
/// a rounded green tile with a scanner icon and a small leaf badge.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(size * 0.3),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.30),
                    blurRadius: size * 0.25,
                    offset: Offset(0, size * 0.1),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.document_scanner_rounded,
                  color: Colors.white,
                  size: size * 0.5,
                ),
              ),
            ),
          ),
          Positioned(
            right: -size * 0.06,
            top: -size * 0.06,
            child: Container(
              width: size * 0.34,
              height: size * 0.34,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: AppShadows.subtle,
              ),
              child: Icon(
                Icons.eco_rounded,
                color: AppColors.primary,
                size: size * 0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "NutriScan" written in two tones.
class AppWordmark extends StatelessWidget {
  const AppWordmark({super.key, this.fontSize = 32});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      const TextSpan(
        children: [
          TextSpan(
            text: 'Nutri',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          TextSpan(
            text: 'Scan',
            style: TextStyle(color: AppColors.primary),
          ),
        ],
      ),
      semanticsLabel: AppConstants.appName,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
    );
  }
}