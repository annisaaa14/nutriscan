import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/features/scan/presentation/widgets/detection_image_view.dart';

class ScanPreviewScreen extends ConsumerWidget {
  const ScanPreviewScreen({super.key});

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
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Container(
                    color: AppColors.lightGray,
                    child: DetectionImageView(imagePath: path),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Pastikan tabel informasi nilai gizi terlihat jelas dan '
                'utuh.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Ambil Ulang'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => context.push(AppRoutes.scanProcessing),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Mulai Analisis'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}