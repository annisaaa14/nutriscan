import 'package:flutter/material.dart';

import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';

Color statusColor(AnalysisStatus status) {
  return switch (status) {
    AnalysisStatus.suitable => AppColors.primary,
    AnalysisStatus.needsAttention => AppColors.warning,
    AnalysisStatus.limit => AppColors.error,
    AnalysisStatus.notAnalyzed => AppColors.textSecondary,
  };
}

IconData statusIcon(AnalysisStatus status) {
  return switch (status) {
    AnalysisStatus.suitable => Icons.check_circle_rounded,
    AnalysisStatus.needsAttention => Icons.error_outline_rounded,
    AnalysisStatus.limit => Icons.warning_amber_rounded,
    AnalysisStatus.notAnalyzed => Icons.help_outline_rounded,
  };
}

Color findingColor(FindingLevel level) {
  return switch (level) {
    FindingLevel.ok => AppColors.primary,
    FindingLevel.attention => AppColors.warning,
    FindingLevel.limit => AppColors.error,
    FindingLevel.info => AppColors.textSecondary,
  };
}

IconData findingIcon(FindingLevel level) {
  return switch (level) {
    FindingLevel.ok => Icons.check_circle_outline_rounded,
    FindingLevel.attention => Icons.error_outline_rounded,
    FindingLevel.limit => Icons.warning_amber_rounded,
    FindingLevel.info => Icons.info_outline_rounded,
  };
}