import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_constants.dart';
import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/localization/app_strings.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/auth/presentation/providers/auth_providers.dart';
import 'package:nutriscan/features/auth/presentation/widgets/logout_dialog.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_history_providers.dart';
import 'package:nutriscan/shared/widgets/app_action_tile.dart';
import 'package:nutriscan/shared/widgets/app_logo.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _clearHistory(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus riwayat pemindaian?'),
        content: const Text(
          'Semua hasil pemindaian yang tersimpan di perangkat ini akan '
          'dihapus. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(scanHistoryControllerProvider.notifier).clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Riwayat pemindaian telah dihapus.')),
        );
      }
    }
  }

  void _showDisclaimer(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Penafian Medis'),
        content: const Text(AppConstants.medicalDisclaimer),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(AppStrings.close),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConstants.appName,
      applicationVersion: AppConstants.appVersion,
      applicationIcon: const AppLogo(size: 48),
      children: const [
        SizedBox(height: 12),
        Text(
          'NutriScan membantu Anda membaca label gizi pada makanan kemasan '
          'dan memahaminya sesuai profil kesehatan Anda.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider);
    final scanCount = ref.watch(scanHistoryControllerProvider).length;
    final textTheme = Theme.of(context).textTheme;

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.lg,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            text.toUpperCase(),
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.textSecondary,
              letterSpacing: 1,
              fontSize: 12,
            ),
          ),
        );

    const gap = SizedBox(height: AppSpacing.sm + 4);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            heading('Akun'),
            AppActionTile(
              icon: Icons.mail_outline_rounded,
              title: user?.email ?? 'Belum masuk',
              subtitle: 'Akun tersimpan di perangkat ini',
            ),
            gap,
            AppActionTile(
              icon: Icons.edit_outlined,
              title: 'Edit Profil Kesehatan',
              onTap: () => context.push(AppRoutes.editProfile),
            ),
            gap,
            AppActionTile(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              isDestructive: true,
              onTap: () => confirmLogout(context, ref),
            ),
            heading('Data'),
            AppActionTile(
              icon: Icons.delete_outline_rounded,
              title: 'Hapus Riwayat Pemindaian',
              subtitle: '$scanCount pemindaian tersimpan di perangkat ini',
              onTap: scanCount == 0 ? null : () => _clearHistory(context, ref),
            ),
            gap,
            const AppActionTile(
              icon: Icons.storage_outlined,
              title: 'Penyimpanan Data',
              subtitle: 'Data Anda disimpan di perangkat ini.',
            ),
            heading('Tentang'),
            AppActionTile(
              icon: Icons.info_outline_rounded,
              title: 'Tentang NutriScan',
              subtitle: 'Versi ${AppConstants.appVersion}',
              onTap: () => _showAbout(context),
            ),
            gap,
            AppActionTile(
              icon: Icons.health_and_safety_outlined,
              title: 'Penafian Medis',
              onTap: () => _showDisclaimer(context),
            ),
          ],
        ),
      ),
    );
  }
}