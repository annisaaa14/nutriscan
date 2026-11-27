import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/auth/presentation/providers/auth_providers.dart';
import 'package:nutriscan/features/auth/presentation/widgets/logout_dialog.dart';
import 'package:nutriscan/features/profile/presentation/providers/health_profile_providers.dart';
import 'package:nutriscan/shared/widgets/app_action_tile.dart';
import 'package:nutriscan/shared/widgets/app_card.dart';
import 'package:nutriscan/shared/widgets/section_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider);
    final profile = ref.watch(healthProfileControllerProvider);
    final textTheme = Theme.of(context).textTheme;

    final name = profile?.fullName ?? '';
    final initial = name.isEmpty ? '?' : name[0].toUpperCase();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: [
            Text('Profil', style: textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primarySoft,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name.isEmpty ? 'Pengguna NutriScan' : name,
                          style: textTheme.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '',
                          style: textTheme.bodyMedium
                              ?.copyWith(color: AppColors.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Profil Kesehatan'),
            const SizedBox(height: AppSpacing.sm),
            if (profile != null)
              AppCard(
                child: Column(
                  children: [
                    _InfoRow(label: 'Usia', value: '${profile.age} tahun'),
                    _InfoRow(
                      label: 'Jenis Kelamin',
                      value: profile.gender?.label ?? 'Tidak disebutkan',
                    ),
                    _InfoRow(
                      label: 'Kondisi',
                      value: profile.conditionSummary,
                    ),
                    _InfoRow(
                      label: 'Riwayat Penyakit',
                      value: profile.medicalHistory.isEmpty
                          ? 'Belum ditambahkan'
                          : profile.medicalHistory,
                      isLast: true,
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            AppActionTile(
              icon: Icons.edit_outlined,
              title: 'Edit Profil & Informasi Kesehatan',
              subtitle: 'Nama, usia, kondisi, riwayat penyakit',
              onTap: () => context.push(AppRoutes.editProfile),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            AppActionTile(
              icon: Icons.settings_outlined,
              title: 'Pengaturan',
              subtitle: 'Tentang aplikasi, data, dan akun',
              onTap: () => context.push(AppRoutes.settings),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            AppActionTile(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              isDestructive: true,
              onTap: () => confirmLogout(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}