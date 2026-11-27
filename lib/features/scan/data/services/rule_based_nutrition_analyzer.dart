import 'package:nutriscan/core/utils/number_formatter.dart';
import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';
import 'package:nutriscan/features/scan/domain/entities/analysis_outcome.dart';
import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/domain/services/nutrition_analyzer.dart';

/// Rule-based analysis, written in Indonesian.
///
/// - Diabetes: hand-written rules shaped like a decision tree. They stand in
///   for the future trained Decision Tree model, and their thresholds are NOT
///   clinically validated. Results flag [AnalysisOutcome.usesRuleBasedDiabetes].
/// - Hypertension (sodium) and high cholesterol (saturated fat): UK Food
///   Standards Agency per-100 g "low/high" label thresholds, plus the WHO
///   guidance of under 2,000 mg sodium per day for adults.
/// - No condition: the same label thresholds as a general check.
/// - "Other": no analysis; the result says so.
class RuleBasedNutritionAnalyzer implements NutritionAnalyzer {
  const RuleBasedNutritionAnalyzer();

  // Per 100 g (UK FSA front-of-pack criteria).
  static const double _sodiumLowMg = 120;
  static const double _sodiumHighMg = 600;
  static const double _satFatLowG = 1.5;
  static const double _satFatHighG = 5;
  static const double _sugarLowG = 5;
  static const double _sugarHighG = 22.5;

  // WHO adult guidance.
  static const double _dailySodiumMg = 2000;

  // Diabetes rules (not clinically validated).
  static const double _carbHigh100G = 50;
  static const double _carbServingG = 45;
  static const double _energyServingKcal = 400;

  String _n(double v) => NumberFormatter.decimal(v);

  @override
  AnalysisOutcome analyze({
    required NutritionFacts nutrition,
    required HealthProfile profile,
  }) {
    final isGeneral = profile.conditions.isEmpty ||
        profile.conditions.contains(HealthCondition.none);
    final conditionUsed = isGeneral
        ? 'Tidak ada kondisi khusus (kriteria umum label gizi)'
        : profile.conditionSummary;

    final serving = nutrition.servingSizeG;
    if (serving == null || serving <= 0) {
      return AnalysisOutcome(
        status: AnalysisStatus.notAnalyzed,
        findings: const [
          AnalysisFinding(
            title: 'Ukuran sajian belum diisi',
            detail: 'Ukuran sajian diperlukan untuk membandingkan nilai gizi '
                'dengan kriteria per 100 g, sehingga analisis belum dapat '
                'dilakukan.',
            level: FindingLevel.info,
          ),
        ],
        conclusion: 'Analisis belum dilakukan karena ukuran sajian belum '
            'diisi.',
        conditionUsed: conditionUsed,
        usesRuleBasedDiabetes: false,
      );
    }

    final factor = 100 / serving;
    final findings = <AnalysisFinding>[];
    final statuses = <AnalysisStatus>[];
    var usesRuleBasedDiabetes = false;

    if (isGeneral) {
      statuses.addAll(_general(nutrition, serving, factor, findings));
    } else {
      final c = profile.conditions;
      if (c.contains(HealthCondition.diabetes)) {
        final s = _diabetes(nutrition, serving, factor, findings);
        if (s != null) {
          statuses.add(s);
          usesRuleBasedDiabetes = true;
        }
      }
      if (c.contains(HealthCondition.hypertension)) {
        final s = _hypertension(nutrition, serving, factor, findings);
        if (s != null) statuses.add(s);
      }
      if (c.contains(HealthCondition.highCholesterol)) {
        final s = _cholesterol(nutrition, serving, factor, findings);
        if (s != null) statuses.add(s);
      }
      if (c.contains(HealthCondition.other)) {
        final note = profile.otherConditionNote.trim();
        findings.add(AnalysisFinding(
          title: 'Kondisi lainnya',
          detail: 'NutriScan belum memiliki analisis khusus untuk '
              '${note.isEmpty ? 'kondisi lainnya' : 'kondisi "$note"'}, '
              'sehingga tidak ditampilkan. Ikuti saran tenaga kesehatan '
              'Anda.',
          level: FindingLevel.info,
        ));
      }
    }

    final status = _worst(statuses);
    return AnalysisOutcome(
      status: status,
      findings: findings,
      conclusion: _conclusion(status, findings),
      conditionUsed: conditionUsed,
      usesRuleBasedDiabetes: usesRuleBasedDiabetes,
    );
  }

  // ---- Diabetes ----------------------------------------------------------

  AnalysisStatus? _diabetes(
    NutritionFacts n,
    double serving,
    double factor,
    List<AnalysisFinding> out,
  ) {
    final sugar = n.sugarG;
    final carbs = n.carbohydratesG;
    final energy = n.energyKcal;

    if (sugar == null && carbs == null) {
      out.add(const AnalysisFinding(
        title: 'Analisis diabetes tidak tersedia',
        detail: 'Nilai gula dan karbohidrat tidak tersedia sehingga analisis '
            'untuk diabetes belum dapat dilakukan.',
        level: FindingLevel.info,
      ));
      return null;
    }

    final sugar100 = sugar == null ? null : sugar * factor;
    final carbs100 = carbs == null ? null : carbs * factor;

    AnalysisStatus status;
    if (sugar100 != null && sugar100 > _sugarHighG) {
      status = AnalysisStatus.limit;
    } else if (sugar100 != null && sugar100 > _sugarLowG) {
      status = (carbs100 != null && carbs100 > _carbHigh100G)
          ? AnalysisStatus.limit
          : AnalysisStatus.needsAttention;
    } else if ((carbs100 != null && carbs100 > _carbHigh100G) ||
        (carbs != null && carbs > _carbServingG)) {
      status = AnalysisStatus.needsAttention;
    } else {
      status = AnalysisStatus.suitable;
    }
    if (status == AnalysisStatus.suitable &&
        energy != null &&
        energy > _energyServingKcal) {
      status = AnalysisStatus.needsAttention;
    }

    if (sugar != null && sugar100 != null) {
      final level = _level(sugar100, _sugarLowG, _sugarHighG);
      out.add(AnalysisFinding(
        title: 'Gula (Diabetes)',
        level: level,
        detail: level == FindingLevel.ok
            ? 'Kandungan gula tergolong rendah: ${_n(sugar)} g per sajian '
                '${_n(serving)} g (${_n(sugar100)} g per 100 g).'
            : 'Produk ini perlu diperhatikan karena kandungan gulanya dapat '
                'memengaruhi kadar glukosa darah. Kandungan gula '
                '${_n(sugar)} g per sajian ${_n(serving)} g '
                '(${_n(sugar100)} g per 100 g). Perhatikan ukuran sajian '
                'dan jumlah konsumsi.',
      ));
    } else {
      out.add(const AnalysisFinding(
        title: 'Gula (Diabetes)',
        detail: 'Nilai gula tidak tersedia sehingga penilaian hanya bersifat '
            'sebagian.',
        level: FindingLevel.info,
      ));
    }

    if (carbs != null && carbs100 != null) {
      final high = carbs100 > _carbHigh100G || carbs > _carbServingG;
      out.add(AnalysisFinding(
        title: 'Karbohidrat (Diabetes)',
        level: high ? FindingLevel.attention : FindingLevel.ok,
        detail: high
            ? 'Karbohidrat diubah menjadi glukosa dalam tubuh sehingga '
                'jumlahnya berpengaruh pada pengelolaan kadar gula darah. '
                'Produk ini mengandung ${_n(carbs)} g karbohidrat per '
                'sajian ${_n(serving)} g.'
            : 'Kandungan karbohidrat tidak tergolong tinggi: ${_n(carbs)} g '
                'per sajian ${_n(serving)} g.',
      ));
    } else {
      out.add(const AnalysisFinding(
        title: 'Karbohidrat (Diabetes)',
        detail: 'Nilai karbohidrat tidak tersedia sehingga penilaian hanya '
            'bersifat sebagian.',
        level: FindingLevel.info,
      ));
    }

    if (energy != null) {
      final high = energy > _energyServingKcal;
      out.add(AnalysisFinding(
        title: 'Energi (Diabetes)',
        level: high ? FindingLevel.attention : FindingLevel.ok,
        detail: high
            ? 'Satu sajian menyediakan ${_n(energy)} kkal, yang merupakan '
                'porsi cukup besar dari kebutuhan energi harian.'
            : 'Satu sajian menyediakan ${_n(energy)} kkal.',
      ));
    }

    return status;
  }

  // ---- Hypertension ------------------------------------------------------

  AnalysisStatus? _hypertension(
    NutritionFacts n,
    double serving,
    double factor,
    List<AnalysisFinding> out,
  ) {
    final sodium = n.sodiumMg;
    if (sodium == null) {
      out.add(const AnalysisFinding(
        title: 'Analisis hipertensi tidak tersedia',
        detail: 'Nilai natrium tidak tersedia sehingga analisis terkait '
            'hipertensi belum dapat dilakukan.',
        level: FindingLevel.info,
      ));
      return null;
    }
    final per100 = sodium * factor;
    final level = _level(per100, _sodiumLowMg, _sodiumHighMg);
    final pct = (sodium / _dailySodiumMg * 100).round();

    out.add(AnalysisFinding(
      title: 'Natrium (Hipertensi)',
      level: level,
      detail: level == FindingLevel.ok
          ? 'Kandungan natrium tergolong rendah: ${_n(sodium)} mg per sajian '
              '${_n(serving)} g (${_n(per100)} mg per 100 g).'
          : 'Kandungan natrium pada produk ini perlu diperhatikan karena '
              'asupan natrium yang berlebihan dapat memengaruhi tekanan '
              'darah. Satu sajian mengandung ${_n(sodium)} mg natrium '
              '(${_n(per100)} mg per 100 g), sekitar $pct% dari batas '
              '2.000 mg natrium per hari untuk orang dewasa menurut WHO.',
    ));
    return _statusOf(level);
  }

  // ---- High cholesterol --------------------------------------------------

  AnalysisStatus? _cholesterol(
    NutritionFacts n,
    double serving,
    double factor,
    List<AnalysisFinding> out,
  ) {
    final sat = n.saturatedFatG;
    out.add(const AnalysisFinding(
      title: 'Lemak Trans (Kolesterol tinggi)',
      detail: 'NutriScan belum membaca kandungan lemak trans sehingga tidak '
          'termasuk dalam analisis ini.',
      level: FindingLevel.info,
    ));
    if (sat == null) {
      out.add(const AnalysisFinding(
        title: 'Analisis kolesterol tinggi tidak tersedia',
        detail: 'Nilai lemak jenuh tidak tersedia sehingga analisis terkait '
            'kolesterol belum dapat dilakukan.',
        level: FindingLevel.info,
      ));
      return null;
    }
    final per100 = sat * factor;
    final level = _level(per100, _satFatLowG, _satFatHighG);

    out.add(AnalysisFinding(
      title: 'Lemak Jenuh (Kolesterol tinggi)',
      level: level,
      detail: level == FindingLevel.ok
          ? 'Kandungan lemak jenuh tergolong rendah: ${_n(sat)} g per sajian '
              '${_n(serving)} g (${_n(per100)} g per 100 g).'
          : 'Kandungan lemak jenuh pada produk ini perlu diperhatikan karena '
              'asupan lemak jenuh yang berlebihan dapat meningkatkan kadar '
              'kolesterol LDL. Satu sajian mengandung ${_n(sat)} g lemak '
              'jenuh (${_n(per100)} g per 100 g).',
    ));
    return _statusOf(level);
  }

  // ---- No specific condition --------------------------------------------

  List<AnalysisStatus> _general(
    NutritionFacts n,
    double serving,
    double factor,
    List<AnalysisFinding> out,
  ) {
    final statuses = <AnalysisStatus>[];

    void check(
      String title,
      double? value,
      String unit,
      double low,
      double high,
    ) {
      if (value == null) return;
      final per100 = value * factor;
      final level = _level(per100, low, high);
      final word = switch (level) {
        FindingLevel.ok => 'rendah',
        FindingLevel.attention => 'sedang',
        _ => 'tinggi',
      };
      out.add(AnalysisFinding(
        title: title,
        level: level,
        detail: '${_n(per100)} $unit per 100 g tergolong $word menurut '
            'kriteria umum pembacaan label (${_n(value)} $unit per sajian '
            '${_n(serving)} g).',
      ));
      statuses.add(_statusOf(level));
    }

    check('Gula', n.sugarG, 'g', _sugarLowG, _sugarHighG);
    check('Lemak Jenuh', n.saturatedFatG, 'g', _satFatLowG, _satFatHighG);
    check('Natrium', n.sodiumMg, 'mg', _sodiumLowMg, _sodiumHighMg);

    if (statuses.isEmpty) {
      out.add(const AnalysisFinding(
        title: 'Pemeriksaan umum tidak tersedia',
        detail: 'Nilai gula, lemak jenuh, dan natrium tidak tersedia '
            'sehingga pemeriksaan umum belum dapat dilakukan.',
        level: FindingLevel.info,
      ));
    }
    return statuses;
  }

  // ---- Helpers -----------------------------------------------------------

  FindingLevel _level(double value, double low, double high) {
    if (value <= low) return FindingLevel.ok;
    if (value <= high) return FindingLevel.attention;
    return FindingLevel.limit;
  }

  AnalysisStatus _statusOf(FindingLevel level) {
    return switch (level) {
      FindingLevel.limit => AnalysisStatus.limit,
      FindingLevel.attention => AnalysisStatus.needsAttention,
      _ => AnalysisStatus.suitable,
    };
  }

  AnalysisStatus _worst(List<AnalysisStatus> statuses) {
    if (statuses.isEmpty) return AnalysisStatus.notAnalyzed;
    int rank(AnalysisStatus s) => switch (s) {
          AnalysisStatus.suitable => 0,
          AnalysisStatus.needsAttention => 1,
          AnalysisStatus.limit => 2,
          AnalysisStatus.notAnalyzed => -1,
        };
    return statuses.reduce((a, b) => rank(b) > rank(a) ? b : a);
  }

  String _conclusion(AnalysisStatus status, List<AnalysisFinding> findings) {
    final concerns = findings
        .where((f) =>
            f.level == FindingLevel.attention || f.level == FindingLevel.limit)
        .map((f) => f.title.toLowerCase())
        .toList();
    final list = concerns.join(', ');

    switch (status) {
      case AnalysisStatus.suitable:
        return 'Berdasarkan kriteria nutrisi yang digunakan, produk ini '
            'tergolong lebih sesuai untuk profil kesehatan Anda. Informasi '
            'ini bersifat umum dan bukan nasihat medis.';
      case AnalysisStatus.needsAttention:
        return 'Produk ini perlu diperhatikan untuk profil kesehatan Anda, '
            'terutama pada: $list. Ukuran sajian dan pola makan Anda secara '
            'keseluruhan juga berperan; satu produk saja tidak menentukan '
            'sehat atau tidaknya pola makan.';
      case AnalysisStatus.limit:
        return 'Berdasarkan kriteria yang digunakan, produk ini perlu '
            'dibatasi, terutama pada: $list. Ini tidak berarti produk '
            'dilarang; porsi yang lebih kecil atau konsumsi yang lebih '
            'jarang dapat membantu. Konsultasikan dengan dokter atau ahli '
            'gizi untuk saran yang sesuai dengan kondisi Anda.';
      case AnalysisStatus.notAnalyzed:
        return 'Analisis belum dapat dilakukan untuk profil ini dengan nilai '
            'yang tersedia.';
    }
  }
}