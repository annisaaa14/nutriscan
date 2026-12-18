import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/features/scan/presentation/widgets/detection_image_view.dart';

const double _buttonHeight = 52;

class ScanPreviewScreen extends ConsumerWidget {
  const ScanPreviewScreen({super.key});

  /// "Ambil Ulang": back to the live camera.
  void _retake(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.scan);
    }
  }

  /// "Mulai Analisis": opens the automatic processing screen
  /// (detection, OCR, parsing and analysis). There is no manual form here.
  void _start(BuildContext context) {
    context.push(AppRoutes.scanProcessing);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref.watch(scanSessionProvider).imagePath;
    final textTheme = Theme.of(context).textTheme;

    if (path == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pratinjau Foto')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Belum ada foto yang dipilih.'),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.scan),
                  child: const Text('Buka Kamera'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Periksa Foto Anda')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            children: [
              // Photo: shown whole (no cropping) inside a rounded frame.
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.lightGray,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: DetectionImageView(imagePath: path),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Pastikan tabel informasi nilai gizi terlihat jelas dan utuh.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final retake = _ActionButton(
                    label: 'Ambil Ulang',
                    icon: Icons.refresh_rounded,
                    onPressed: () => _retake(context),
                  );
                  final start = _ActionButton(
                    label: 'Mulai Analisis',
                    icon: Icons.auto_awesome_rounded,
                    onPressed: () => _start(context),
                    isPrimary: true,
                  );

                  // Very narrow screens: stack, primary action first.
                  if (constraints.maxWidth < 340) {
                    return Column(
                      children: [
                        SizedBox(width: double.infinity, child: start),
                        const SizedBox(height: AppSpacing.sm + 4),
                        SizedBox(width: double.infinity, child: retake),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: retake),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(child: start),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One action button with a fixed height, centered icon + single-line label.
/// Same size and radius for primary and secondary so they line up.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final content = FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label, maxLines: 1, softWrap: false),
        ],
      ),
    );

    const padding = EdgeInsets.symmetric(horizontal: 12);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );

    return SizedBox(
      height: _buttonHeight,
      child: isPrimary
          ? FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, _buttonHeight),
                padding: padding,
                shape: shape,
              ),
              child: content,
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, _buttonHeight),
                padding: padding,
                shape: shape,
              ),
              child: content,
            ),
    );
  }
}