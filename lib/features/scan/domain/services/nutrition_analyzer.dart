import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';
import 'package:nutriscan/features/scan/domain/entities/analysis_outcome.dart';
import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';

/// Analyzes nutrition values for a health profile.
/// A trained Decision Tree (for example behind the Laravel API) can replace
/// the current rule-based implementation without changing any screen.
abstract class NutritionAnalyzer {
  AnalysisOutcome analyze({
    required NutritionFacts nutrition,
    required HealthProfile profile,
  });
}