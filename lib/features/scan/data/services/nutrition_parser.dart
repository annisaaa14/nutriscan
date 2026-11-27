import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';

/// Turns OCR rows into nutrition values. Understands English and Indonesian
/// label wording. A value that cannot be found stays null (never guessed).
/// Units are normalized: grams for macronutrients, mg for sodium, kcal for
/// energy (kJ is converted).
class NutritionParser {
  const NutritionParser();

  static final RegExp _valuePattern = RegExp(
    r'(\d+(?:[.,]\d+)?)\s*(kcal|kkal|cal|kj|mg|g|gr)\b',
    caseSensitive: false,
  );
  static final RegExp _plainNumber = RegExp(r'(\d+(?:[.,]\d+)?)');
  static final RegExp _startsWithNumber = RegExp(r'^\s*\d');

  /// Used to stop reading a value when the next nutrient name begins.
  static final RegExp _anyNutrient = RegExp(
    r'energy|energi|calories|kalori|fat|lemak|saturated|protein|'
    r'carbohydrate|karbohidrat|carbs?|sugars?|gula|sodium|natrium',
  );

  NutritionFacts parse(List<String> rows) {
    final lines =
        rows.map((r) => r.toLowerCase().replaceAll('\u00A0', ' ')).toList();

    bool isMass(String u) => u == 'g' || u == 'gr' || u == 'mg';

    double? mass(
      RegExp keyword, {
      RegExp? prefixExclude,
      RegExp? suffixExclude,
    }) {
      final r = _search(
        lines,
        keyword,
        acceptUnit: isMass,
        prefixExclude: prefixExclude,
        suffixExclude: suffixExclude,
      );
      if (r == null) return null;
      return r.unit == 'mg' ? r.value / 1000 : r.value;
    }

    final serving = _search(
      lines,
      RegExp(
        r'serving\s*size|ukuran\s*(?:porsi|sajian)|takaran\s*saji|per\s*serving',
      ),
      acceptUnit: (u) => u == 'g' || u == 'gr',
    );

    final sodiumReading = _search(
      lines,
      RegExp(r'sodium|natrium'),
      acceptUnit: (u) => u == 'mg' || u == 'g',
    );
    double? sodiumMg;
    if (sodiumReading != null) {
      sodiumMg = sodiumReading.unit == 'g'
          ? sodiumReading.value * 1000
          : sodiumReading.value;
    }

    return NutritionFacts(
      servingSizeG: serving?.value,
      energyKcal: _energy(lines),
      totalFatG: mass(
        RegExp(r'total\s*fat|lemak\s*total|\bfat\b|\blemak\b'),
        prefixExclude: RegExp(
          r'(?:saturated|unsaturated|trans|poly|mono|sat\.?|calories|from|dari)\s*$',
        ),
        suffixExclude: RegExp(r'^\s*(?:jenuh|trans|tak\s*jenuh)'),
      ),
      saturatedFatG: mass(
        RegExp(r'\bsaturated(?:\s*fat)?|\bsat\.?\s*fat|lemak\s*jenuh'),
      ),
      proteinG: mass(RegExp(r'\bproteins?\b')),
      carbohydratesG: mass(
        RegExp(r'carbohydrates?|karbohidrat|\bcarbs?\b'),
      ),
      sugarG: mass(
        RegExp(r'\bsugars?\b|\bgula\b'),
        prefixExclude: RegExp(r'(?:added|tambahan|no)\s*$'),
        suffixExclude: RegExp(r'^\s*tambahan'),
      ),
      sodiumMg: sodiumMg,
    );
  }

  double? _energy(List<String> lines) {
    final keyword = RegExp(r'energy|energi|calories|kalori');
    final skipFatCalories = RegExp(r'^\s*(?:from|dari)');

    final kcal = _search(
      lines,
      keyword,
      acceptUnit: (u) => u == 'kcal' || u == 'kkal' || u == 'cal',
      suffixExclude: skipFatCalories,
    );
    if (kcal != null) return kcal.value;

    final kj = _search(
      lines,
      keyword,
      acceptUnit: (u) => u == 'kj',
      suffixExclude: skipFatCalories,
    );
    if (kj != null) {
      return double.parse((kj.value / 4.184).toStringAsFixed(1));
    }

    // Some labels print "Calories 250" with no unit.
    final plain = _search(
      lines,
      keyword,
      acceptUnit: (_) => false,
      allowPlainNumber: true,
      suffixExclude: skipFatCalories,
    );
    return plain?.value;
  }

  _Reading? _search(
    List<String> lines,
    RegExp keyword, {
    required bool Function(String unit) acceptUnit,
    RegExp? prefixExclude,
    RegExp? suffixExclude,
    bool allowPlainNumber = false,
  }) {
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      for (final match in keyword.allMatches(line)) {
        final prefix = line.substring(0, match.start);
        var rest = line.substring(match.end);

        if (prefixExclude != null && prefixExclude.hasMatch(prefix)) continue;
        if (suffixExclude != null && suffixExclude.hasMatch(rest)) continue;

        final stop = _anyNutrient.firstMatch(rest);
        if (stop != null) rest = rest.substring(0, stop.start);

        var reading = _readValue(rest, acceptUnit, allowPlainNumber);

        // Label and number sometimes land on two consecutive rows.
        if (reading == null &&
            i + 1 < lines.length &&
            _startsWithNumber.hasMatch(lines[i + 1])) {
          var next = lines[i + 1];
          final stopNext = _anyNutrient.firstMatch(next);
          if (stopNext != null) next = next.substring(0, stopNext.start);
          reading = _readValue(next, acceptUnit, allowPlainNumber);
        }

        if (reading != null) return reading;
      }
    }
    return null;
  }

  _Reading? _readValue(
    String text,
    bool Function(String unit) acceptUnit,
    bool allowPlainNumber,
  ) {
    for (final m in _valuePattern.allMatches(text)) {
      final unit = m.group(2)!.toLowerCase();
      final number = double.tryParse(m.group(1)!.replaceAll(',', '.'));
      if (number != null && acceptUnit(unit)) {
        return _Reading(number, unit);
      }
    }
    if (allowPlainNumber) {
      final p = _plainNumber.firstMatch(text);
      final number = p == null
          ? null
          : double.tryParse(p.group(1)!.replaceAll(',', '.'));
      if (number != null) return _Reading(number, 'kcal');
    }
    return null;
  }
}

class _Reading {
  const _Reading(this.value, this.unit);

  final double value;
  final String unit;
}