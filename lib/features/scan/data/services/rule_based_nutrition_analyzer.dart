import 'package:nutriscan/core/utils/number_formatter.dart';
import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';
import 'package:nutriscan/features/scan/domain/entities/analysis_outcome.dart';
import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/domain/services/nutrition_analyzer.dart';

/// Rule-based analysis, written in Indonesian.
///
/// - Condition-specific criteria are transparent application rules, not an
///   AI prediction or a clinical diagnosis.
/// - Hypertension (sodium) and saturated fat use UK FSA per-100 g thresholds.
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

  // Per-serving sugar criteria used for the obesity profile.
  static const double _sugarAttentionServingG = 5;
  static const double _sugarLimitServingG = 10;

  // Additional carbohydrate and energy guidance (not clinical cutoffs).
  static const double _carbHigh100G = 50;
  static const double _carbServingG = 45;
  static const double _energyServingKcal = 400;
  static const double _fatAttentionServingG = 10;
  static const double _fatLimitServingG = 20;
  static const double _obesityEnergyAttentionKcal = 200;
  static const double _obesityEnergyLimitKcal = 400;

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
        statuses.add(s ?? AnalysisStatus.notAnalyzed);
        if (s != null) {
          usesRuleBasedDiabetes = true;
        }
      }
      if (c.contains(HealthCondition.hypertension)) {
        final s = _hypertension(nutrition, serving, factor, findings);
        statuses.add(s ?? AnalysisStatus.notAnalyzed);
      }
      if (c.contains(HealthCondition.highCholesterol)) {
        final s = _cholesterol(nutrition, serving, factor, findings);
        statuses.add(s ?? AnalysisStatus.notAnalyzed);
      }
      if (c.contains(HealthCondition.obesity)) {
        statuses.addAll(_obesity(nutrition, serving, findings));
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
        statuses.add(AnalysisStatus.notAnalyzed);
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
              '${_n(serving)} g (${_n(per100)} mg per 100 g; kriteria rendah '
              'sampai 120 mg dan tinggi di atas 600 mg per 100 g).'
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
    final statuses = <AnalysisStatus>[];
    final totalFat = n.totalFatG;
    if (totalFat == null) {
      statuses.add(AnalysisStatus.notAnalyzed);
      out.add(const AnalysisFinding(
        title: 'Lemak total (Kolesterol tinggi)',
        detail: 'Nilai lemak total per sajian tidak tersedia.',
        level: FindingLevel.info,
      ));
    } else {
      final level = _servingLevel(totalFat, _fatAttentionServingG,
          _fatLimitServingG);
      statuses.add(_statusOf(level));
      out.add(AnalysisFinding(
        title: 'Lemak total (Kolesterol tinggi)',
        level: level,
        detail: '${_n(totalFat)} g lemak total per sajian (kriteria aplikasi '
            'perhatian 10 g; dibatasi di atas 20 g). '
            '${_advice(level, 'Perhatikan jumlah lemak total dalam satu sajian.')}',
      ));
    }
    if (sat == null) {
      statuses.add(AnalysisStatus.notAnalyzed);
      out.add(const AnalysisFinding(
        title: 'Lemak jenuh (Kolesterol tinggi)',
        detail: 'Nilai lemak jenuh per sajian tidak tersedia.',
        level: FindingLevel.info,
      ));
    } else {
      final per100 = sat * factor;
      final level = _level(per100, _satFatLowG, _satFatHighG);
      statuses.add(_statusOf(level));
      out.add(AnalysisFinding(
        title: 'Lemak jenuh (Kolesterol tinggi)',
        level: level,
        detail: '${_n(sat)} g lemak jenuh per sajian (${_n(per100)} g per '
            '100 g; kriteria rendah sampai 1,5 g dan tinggi di atas 5 g per '
            '100 g). ${_advice(level, 'Batasi porsi bila kandungan lemak jenuh tinggi.')}',
      ));
    }
    out.add(const AnalysisFinding(
      title: 'Kolesterol',
      detail: 'Data kolesterol tidak tersedia pada hasil scan ini sehingga '
          'tidak dapat dinilai.',
      level: FindingLevel.info,
    ));
    statuses.add(AnalysisStatus.notAnalyzed);
    return statuses.isEmpty ? null : _worst(statuses);
  }

  List<AnalysisStatus> _obesity(
    NutritionFacts n,
    double serving,
    List<AnalysisFinding> out,
  ) {
    final statuses = <AnalysisStatus>[];
    void add(String title, double? value, String unit, double attention,
        double limit) {
      if (value == null) {
        statuses.add(AnalysisStatus.notAnalyzed);
        out.add(AnalysisFinding(
          title: '$title (Obesitas)',
          detail: 'Nilai $title per sajian tidak tersedia sehingga belum '
              'dapat dinilai.',
          level: FindingLevel.info,
        ));
        return;
      }
      final level = _servingLevel(value, attention, limit);
      statuses.add(_statusOf(level));
      out.add(AnalysisFinding(
        title: '$title (Obesitas)',
        level: level,
        detail: '${_n(value)} $unit per sajian (${_n(serving)} g; '
            'kriteria aplikasi: di bawah $attention $unit relatif rendah, '
            '$attention sampai $limit $unit perlu diperhatikan, di atas '
            '$limit $unit sebaiknya dibatasi). '
            '${_advice(level, _obesityAdvice(title))}',
      ));
    }

    add('Energi', n.energyKcal, 'kkal', _obesityEnergyAttentionKcal,
        _obesityEnergyLimitKcal);
    add('Gula', n.sugarG, 'g', _sugarAttentionServingG,
        _sugarLimitServingG);
    add('Lemak total', n.totalFatG, 'g', _fatAttentionServingG,
        _fatLimitServingG);
    return statuses;
  }

  FindingLevel _servingLevel(double value, double attention, double limit) {
    if (value < attention) return FindingLevel.ok;
    if (value <= limit) return FindingLevel.attention;
    return FindingLevel.limit;
  }

  String _advice(FindingLevel level, String advice) => switch (level) {
        FindingLevel.ok => 'Jumlahnya relatif rendah menurut kriteria aplikasi.',
        FindingLevel.attention => advice,
        FindingLevel.limit => '$advice Pertimbangkan membatasi porsi atau '
            'memilih alternatif dengan kandungan lebih rendah.',
        FindingLevel.info => 'Periksa informasi pada kemasan.',
      };

  String _obesityAdvice(String nutrient) => switch (nutrient) {
        'Energi' => 'Perhatikan kontribusi energi sajian terhadap kebutuhan harian.',
        'Gula' => 'Perhatikan porsi dan frekuensi konsumsi gula.',
        _ => 'Perhatikan jumlah lemak dalam satu sajian.',
      };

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
    final strongest = statuses.reduce((a, b) => rank(b) > rank(a) ? b : a);
    if (strongest != AnalysisStatus.suitable) return strongest;
    return statuses.contains(AnalysisStatus.notAnalyzed)
        ? AnalysisStatus.notAnalyzed
        : strongest;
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
            'tergolong relatif sesuai untuk profil kesehatan Anda. Informasi '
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
