import 'package:flutter/material.dart';

import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/core/theme/app_shadows.dart';
import 'package:nutriscan/features/onboarding/domain/entities/onboarding_page_entity.dart';
import 'package:nutriscan/shared/widgets/app_card.dart';
import 'package:nutriscan/shared/widgets/scan_frame_painter.dart';

/// Illustrations composed only from Flutter widgets and icons.
/// Each one is drawn on a fixed 300x300 canvas and scaled to fit the screen.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.type});

  final OnboardingIllustrationType type;

  @override
  Widget build(BuildContext context) {
    final Widget illustration = switch (type) {
      OnboardingIllustrationType.scanLabel => const _ScanLabelIllustration(),
      OnboardingIllustrationType.captureOptions =>
        const _CaptureOptionsIllustration(),
      OnboardingIllustrationType.personalInsights =>
        const _PersonalInsightsIllustration(),
    };

    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(width: 300, height: 300, child: illustration),
    );
  }
}

// ---------------------------------------------------------------------------
// Illustration 1: a nutrition label being scanned
// ---------------------------------------------------------------------------
class _ScanLabelIllustration extends StatelessWidget {
  const _ScanLabelIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Center(child: _BackgroundCircle()),
        Center(
          child: SizedBox(
            width: 168,
            height: 232,
            child: AppCard(
              radius: 18,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Nilai Gizi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 6),
                  Divider(
                    height: 3,
                    thickness: 3,
                    color: AppColors.textPrimary,
                  ),
                  SizedBox(height: 6),
                  _NutrientRow(label: 'Kalori', value: '120 kkal'),
                  _NutrientRow(label: 'Lemak Total', value: '4 g'),
                  _NutrientRow(label: 'Natrium', value: '90 mg'),
                  _NutrientRow(
                    label: 'Gula',
                    value: '14 g',
                    highlight: true,
                  ),
                  _NutrientRow(label: 'Protein', value: '3 g'),
                ],
              ),
            ),
          ),
        ),
        const Center(
          child: CustomPaint(
            size: Size(204, 268),
            painter: ScanFramePainter(color: AppColors.primary),
          ),
        ),
        Positioned(
          left: 46,
          right: 46,
          top: 148,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
        const Positioned(
          left: 6,
          top: 40,
          child: _FloatingBadge(icon: Icons.eco_rounded),
        ),
        const Positioned(
          right: 4,
          top: 92,
          child: _FloatingBadge(icon: Icons.water_drop_rounded),
        ),
        const Positioned(
          left: 14,
          bottom: 34,
          child: _FloatingBadge(icon: Icons.bolt_rounded),
        ),
        const Positioned(
          right: 16,
          bottom: 28,
          child: _FloatingBadge(icon: Icons.favorite_rounded),
        ),
      ],
    );
  }
}

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final color = highlight ? AppColors.primaryDark : AppColors.textPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primarySoft : null,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Illustration 2: camera / gallery capture
// ---------------------------------------------------------------------------
class _CaptureOptionsIllustration extends StatelessWidget {
  const _CaptureOptionsIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Center(child: _BackgroundCircle()),
        Center(
          child: Container(
            width: 150,
            height: 262,
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.textPrimary,
              borderRadius: BorderRadius.circular(30),
              boxShadow: AppShadows.soft,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                color: AppColors.background,
                child: Stack(
                  children: [
                    Positioned(
                      top: 10,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                    const Center(
                      child: SizedBox(
                        width: 90,
                        height: 108,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: ScanFramePainter(
                                  color: AppColors.primary,
                                  cornerLength: 22,
                                  cornerRadius: 10,
                                  strokeWidth: 3.5,
                                ),
                              ),
                            ),
                            Center(
                              child: Icon(
                                Icons.receipt_long_rounded,
                                size: 44,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 46,
                          height: 46,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 3,
                            ),
                          ),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const Positioned(
          left: 0,
          top: 66,
          child: _FloatingChip(
            icon: Icons.photo_camera_rounded,
            label: 'Kamera',
          ),
        ),
        const Positioned(
          right: 0,
          bottom: 66,
          child: _FloatingChip(
            icon: Icons.photo_library_rounded,
            label: 'Galeri',
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Illustration 3: personalized analysis
// ---------------------------------------------------------------------------
class _PersonalInsightsIllustration extends StatelessWidget {
  const _PersonalInsightsIllustration();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Center(child: _BackgroundCircle()),
        Center(
          child: SizedBox(
            width: 226,
            child: AppCard(
              radius: 22,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.health_and_safety_rounded,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Analisis Anda',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _InsightRow(
                    label: 'Gula',
                    status: 'Perlu Diperhatikan',
                    value: 0.82,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 14),
                  const _InsightRow(
                    label: 'Serat',
                    status: 'Baik',
                    value: 0.6,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 14),
                  const _InsightRow(
                    label: 'Natrium',
                    status: 'Sedang',
                    value: 0.45,
                    color: AppColors.mutedGreen,
                  ),
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          right: 8,
          top: 24,
          child: _FloatingBadge(icon: Icons.shield_outlined),
        ),
        const Positioned(
          left: 0,
          bottom: 40,
          child: _FloatingChip(icon: Icons.person_rounded, label: 'Untuk Anda'),
        ),
      ],
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.label,
    required this.status,
    required this.value,
    required this.color,
  });

  final String label;
  final String status;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              status,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.lightGray,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared illustration pieces
// ---------------------------------------------------------------------------
class _BackgroundCircle extends StatelessWidget {
  const _BackgroundCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      height: 270,
      decoration: const BoxDecoration(
        color: AppColors.primarySoft,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        boxShadow: AppShadows.soft,
      ),
      child: Icon(icon, size: 24, color: AppColors.primary),
    );
  }
}

class _FloatingChip extends StatelessWidget {
  const _FloatingChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}