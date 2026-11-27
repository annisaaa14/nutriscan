/// Nutrition values read from a label. Every value is nullable because OCR
/// may not find all of them. Units: grams (g), kilocalories (kcal), mg.
class NutritionFacts {
  const NutritionFacts({
    this.servingSizeG,
    this.energyKcal,
    this.totalFatG,
    this.saturatedFatG,
    this.proteinG,
    this.carbohydratesG,
    this.sugarG,
    this.sodiumMg,
  });

  final double? servingSizeG;
  final double? energyKcal;
  final double? totalFatG;
  final double? saturatedFatG;
  final double? proteinG;
  final double? carbohydratesG;
  final double? sugarG;
  final double? sodiumMg;

  Map<String, dynamic> toJson() => {
        'servingSizeG': servingSizeG,
        'energyKcal': energyKcal,
        'totalFatG': totalFatG,
        'saturatedFatG': saturatedFatG,
        'proteinG': proteinG,
        'carbohydratesG': carbohydratesG,
        'sugarG': sugarG,
        'sodiumMg': sodiumMg,
      };

  factory NutritionFacts.fromJson(Map<String, dynamic> json) {
    double? read(String key) => (json[key] as num?)?.toDouble();
    return NutritionFacts(
      servingSizeG: read('servingSizeG'),
      energyKcal: read('energyKcal'),
      totalFatG: read('totalFatG'),
      saturatedFatG: read('saturatedFatG'),
      proteinG: read('proteinG'),
      carbohydratesG: read('carbohydratesG'),
      sugarG: read('sugarG'),
      sodiumMg: read('sodiumMg'),
    );
  }
}