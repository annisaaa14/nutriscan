import 'dart:io';

import 'package:flutter/material.dart';

import 'package:nutriscan/core/constants/app_constants.dart';
import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/localization/app_strings.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/core/utils/date_formatter.dart';
import 'package:nutriscan/core/utils/number_formatter.dart';
import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/presentation/widgets/analysis_status_style.dart';
import 'package:nutriscan/shared/widgets/app_card.dart';
import 'package:nutriscan/shared/widgets/notice_banner.dart';

/// Full read-only presentation of a scan. Used by the Result screen (before
/// saving) and the Product Details screen (after saving).
/// Returns a Column, so place it inside a ListView or scroll view.
class ScanResultView extends StatelessWidget {
  const ScanResultView({super.key, required this.record});

  final ScanRecord record;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = statusColor(record.status);
    final title = record.status == AnalysisStatus.suitable
        ? 'Relatif Sesuai berdasarkan kriteria nutrisi'
        : record.status.label;
    final path = record.imagePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (path != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: SizedBox(
              height: 200,
              width: double.infinity,
              child: Image.file(
                File(path),
                fit: BoxFit.cover,
                cacheWidth: 1000,
                errorBuilder: (context, error, stack) => Container(
                  color: AppColors.lightGray,
                  alignment: Alignment.center,
                  child: const Icon(Icons.broken_image_outlined,
                      size: 40, color: AppColors.textSecondary),
                ),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(
          record.productName ?? AppStrings.unnamedProduct,
          style: textTheme.headlineMedium,
        ),
        const SizedBox(height: 2),
        Text(
          'Dipindai pada ${DateFormatter.fullDate(record.scannedAt)}',
          style:
              textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),

        // Status
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: color.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(statusIcon(record.status), color: color),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(record.conclusion, style: textTheme.bodyMedium),
            ],
          ),
        ),

        // Shown only when a diabetes assessment actually used the
        // rule-based criteria instead of a trained model.
        if (record.usesRuleBasedDiabetes) ...[
          const SizedBox(height: AppSpacing.md),
          const NoticeBanner(
            message: 'Analisis diabetes sementara menggunakan kriteria '
                'nutrisi berbasis aturan. Model Decision Tree belum '
                'terintegrasi.',
          ),
        ],
        const SizedBox(height: AppSpacing.lg),

        // Profile and serving size
        AppCard(
          child: Column(
            children: [
              _InfoLine(
                icon: Icons.health_and_safety_outlined,
                label: 'Analisis Berdasarkan',
                value: record.conditionUsed,
              ),
              const SizedBox(height: AppSpacing.sm + 4),
              _InfoLine(
                icon: Icons.restaurant_outlined,
                label: 'Ukuran Sajian yang Digunakan',
                value: NumberFormatter.withUnit(
                  record.nutrition.servingSizeG,
                  AppStrings.unitG,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Concerns
        Text('Hal yang Perlu Diperhatikan', style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        if (record.findings.isEmpty)
          Text(
            'Tidak ada temuan.',
            style: textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          )
        else
          for (final f in record.findings) ...[
            _FindingTile(finding: f),
            const SizedBox(height: AppSpacing.sm + 4),
          ],
        const SizedBox(height: AppSpacing.sm),

        // Nutrition facts
        Text('Informasi Nilai Gizi', style: textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        _NutritionTable(facts: record.nutrition),
        const SizedBox(height: AppSpacing.lg),

        Text(
          AppConstants.medicalDisclaimer,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm + 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              Text(value, style: textTheme.titleMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _FindingTile extends StatelessWidget {
  const _FindingTile({required this.finding});

  final AnalysisFinding finding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = findingColor(finding.level);

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: AppRadius.md,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(findingIcon(finding.level), size: 22, color: color),
          const SizedBox(width: AppSpacing.sm + 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(finding.title, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(finding.detail, style: textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NutritionTable extends StatelessWidget {
  const _NutritionTable({required this.facts});

  final NutritionFacts facts;

  @override
  Widget build(BuildContext context) {
    final rows = <(String, double?, String)>[
      (AppStrings.servingSize, facts.servingSizeG, AppStrings.unitG),
      (AppStrings.energy, facts.energyKcal, AppStrings.unitKcal),
      (AppStrings.totalFat, facts.totalFatG, AppStrings.unitG),
      (AppStrings.saturatedFat, facts.saturatedFatG, AppStrings.unitG),
      (AppStrings.protein, facts.proteinG, AppStrings.unitG),
      (AppStrings.carbohydrates, facts.carbohydratesG, AppStrings.unitG),
      (AppStrings.sugar, facts.sugarG, AppStrings.unitG),
      (AppStrings.sodium, facts.sodiumMg, AppStrings.unitMg),
    ];
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(color: AppColors.border),
                      ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(rows[i].$1, style: textTheme.bodyMedium),
                  Text(
                    NumberFormatter.withUnit(rows[i].$2, rows[i].$3),
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: rows[i].$2 == null
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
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
