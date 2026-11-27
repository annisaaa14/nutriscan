import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';

class AnalysisOutcome {
  const AnalysisOutcome({
    required this.status,
    required this.findings,
    required this.conclusion,
    required this.conditionUsed,
    required this.usesRuleBasedDiabetes,
  });

  final AnalysisStatus status;
  final List<AnalysisFinding> findings;
  final String conclusion;
  final String conditionUsed;

  /// True when a diabetes assessment was made with the rule-based criteria.
  final bool usesRuleBasedDiabetes;
}