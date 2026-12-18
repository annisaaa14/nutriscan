import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';

enum AnalysisStatus {
  suitable('Relatif Sesuai'),
  needsAttention('Perlu Diperhatikan'),
  limit('Sebaiknya Dibatasi'),
  notAnalyzed('Belum Dianalisis');

  const AnalysisStatus(this.label);
  final String label;
}

enum FindingLevel { ok, attention, limit, info }

/// One nutrient-level observation with its explanation.
class AnalysisFinding {
  const AnalysisFinding({
    required this.title,
    required this.detail,
    required this.level,
  });

  final String title;
  final String detail;
  final FindingLevel level;

  Map<String, dynamic> toJson() => {
        'title': title,
        'detail': detail,
        'level': level.name,
      };

  factory AnalysisFinding.fromJson(Map<String, dynamic> json) {
    var level = FindingLevel.info;
    for (final l in FindingLevel.values) {
      if (l.name == json['level']) level = l;
    }
    return AnalysisFinding(
      title: json['title'] as String? ?? '',
      detail: json['detail'] as String? ?? '',
      level: level,
    );
  }
}

/// One scan. The JSON shape is intended to match a future `scans` table.
class ScanRecord {
  const ScanRecord({
    required this.id,
    required this.scannedAt,
    required this.nutrition,
    required this.status,
    required this.conditionUsed,
    required this.findings,
    required this.conclusion,
    required this.usesRuleBasedDiabetes,
    this.productName,
    this.imagePath,
  });

  final String id;
  final DateTime scannedAt;
  final String? productName;
  final String? imagePath;
  final NutritionFacts nutrition;
  final AnalysisStatus status;

  /// Health profile (conditions) the analysis was based on.
  final String conditionUsed;
  final List<AnalysisFinding> findings;
  final String conclusion;

  /// True when the diabetes assessment came from the rule-based criteria
  /// rather than a trained Decision Tree model.
  final bool usesRuleBasedDiabetes;

  ScanRecord copyWith({String? imagePath}) {
    return ScanRecord(
      id: id,
      scannedAt: scannedAt,
      productName: productName,
      imagePath: imagePath ?? this.imagePath,
      nutrition: nutrition,
      status: status,
      conditionUsed: conditionUsed,
      findings: findings,
      conclusion: conclusion,
      usesRuleBasedDiabetes: usesRuleBasedDiabetes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'scannedAt': scannedAt.toIso8601String(),
        'productName': productName,
        'imagePath': imagePath,
        'nutrition': nutrition.toJson(),
        'status': status.name,
        'conditionUsed': conditionUsed,
        'findings': findings.map((f) => f.toJson()).toList(),
        'conclusion': conclusion,
        'usesRuleBasedDiabetes': usesRuleBasedDiabetes,
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    var status = AnalysisStatus.notAnalyzed;
    for (final s in AnalysisStatus.values) {
      if (s.name == json['status']) status = s;
    }

    return ScanRecord(
      id: json['id'] as String,
      scannedAt: DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
          DateTime.now(),
      productName: json['productName'] as String?,
      imagePath: json['imagePath'] as String?,
      nutrition: NutritionFacts.fromJson(
        json['nutrition'] as Map<String, dynamic>? ?? const {},
      ),
      status: status,
      conditionUsed: json['conditionUsed'] as String? ?? '',
      findings: (json['findings'] as List<dynamic>? ?? const [])
          .map((e) => AnalysisFinding.fromJson(e as Map<String, dynamic>))
          .toList(),
      conclusion: json['conclusion'] as String? ?? '',
      // 'isDemoAnalysis' is the legacy key from earlier saved scans.
      usesRuleBasedDiabetes: json['usesRuleBasedDiabetes'] as bool? ??
          json['isDemoAnalysis'] as bool? ??
          false,
    );
  }
}
