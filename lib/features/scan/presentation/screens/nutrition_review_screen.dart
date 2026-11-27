import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/localization/app_strings.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/core/utils/number_formatter.dart';
import 'package:nutriscan/features/profile/presentation/providers/health_profile_providers.dart';
import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/shared/widgets/app_buttons.dart';
import 'package:nutriscan/shared/widgets/app_text_field.dart';
import 'package:nutriscan/shared/widgets/notice_banner.dart';

/// Editable review of the values read from the label. Nothing is analyzed
/// until the user confirms. Values OCR could not read are left empty.
class NutritionReviewScreen extends ConsumerStatefulWidget {
  const NutritionReviewScreen({super.key});

  @override
  ConsumerState<NutritionReviewScreen> createState() =>
      _NutritionReviewScreenState();
}

class _NutritionReviewScreenState extends ConsumerState<NutritionReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _serving;
  late final TextEditingController _energy;
  late final TextEditingController _fat;
  late final TextEditingController _satFat;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _sugar;
  late final TextEditingController _sodium;
  late final NutritionFacts _initialFacts;
  late final int _ocrRowCount;

  @override
  void initState() {
    super.initState();
    final session = ref.read(scanSessionProvider);
    _initialFacts = session.nutrition ?? const NutritionFacts();
    _ocrRowCount = session.ocrRowCount;

    _name = TextEditingController();
    _serving = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.servingSizeG));
    _energy = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.energyKcal));
    _fat = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.totalFatG));
    _satFat = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.saturatedFatG));
    _protein = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.proteinG));
    _carbs = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.carbohydratesG));
    _sugar = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.sugarG));
    _sodium = TextEditingController(
        text: NumberFormatter.forInput(_initialFacts.sodiumMg));
  }

  @override
  void dispose() {
    for (final c in [
      _name, _serving, _energy, _fat, _satFat, _protein, _carbs, _sugar, _sodium,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _read(TextEditingController c) => NumberFormatter.parseInput(c.text);

  String? _optionalNumber(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final number = NumberFormatter.parseInput(text);
    if (number == null) return 'Masukkan angka, misalnya 12,5';
    if (number < 0) return 'Nilai tidak boleh negatif.';
    if (number > 100000) return 'Nilai ini terlalu besar.';
    return null;
  }

  String? _servingValidator(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Ukuran sajian wajib diisi untuk analisis.';
    final number = NumberFormatter.parseInput(text);
    if (number == null) return 'Masukkan angka, misalnya 30';
    if (number <= 0) return 'Ukuran sajian harus lebih besar dari 0.';
    return null;
  }

  void _analyze() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final profile = ref.read(healthProfileControllerProvider);
    if (profile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan lengkapi profil kesehatan Anda.'),
        ),
      );
      return;
    }

    final facts = NutritionFacts(
      servingSizeG: _read(_serving),
      energyKcal: _read(_energy),
      totalFatG: _read(_fat),
      saturatedFatG: _read(_satFat),
      proteinG: _read(_protein),
      carbohydratesG: _read(_carbs),
      sugarG: _read(_sugar),
      sodiumMg: _read(_sodium),
    );

    final outcome = ref
        .read(nutritionAnalyzerProvider)
        .analyze(nutrition: facts, profile: profile);

    final session = ref.read(scanSessionProvider);
    final name = _name.text.trim();
    final now = DateTime.now();

    final record = ScanRecord(
      id: now.microsecondsSinceEpoch.toString(),
      scannedAt: now,
      productName: name.isEmpty ? null : name,
      imagePath: session.imagePath,
      nutrition: facts,
      status: outcome.status,
      conditionUsed: outcome.conditionUsed,
      findings: outcome.findings,
      conclusion: outcome.conclusion,
      usesRuleBasedDiabetes: outcome.usesRuleBasedDiabetes,
    );

    ref.read(scanSessionProvider.notifier).setRecord(facts, record);
    context.push(AppRoutes.scanResult);
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String unit,
    required bool wasDetected,
    String? Function(String?)? validator,
    TextInputAction action = TextInputAction.next,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            textInputAction: action,
            validator: validator ?? _optionalNumber,
            decoration: InputDecoration(
              suffixText: unit,
              hintText: AppStrings.notAvailable,
              helperText: wasDetected
                  ? 'Terbaca dari label. Mohon periksa kembali.'
                  : 'Tidak terdeteksi. Isi dari label, atau kosongkan.',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final f = _initialFacts;
    final nothingRead = f.servingSizeG == null &&
        f.energyKcal == null &&
        f.totalFatG == null &&
        f.saturatedFatG == null &&
        f.proteinG == null &&
        f.carbohydratesG == null &&
        f.sugarG == null &&
        f.sodiumMg == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Tinjau Nilai Gizi')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              if (_ocrRowCount == 0)
                const NoticeBanner(
                  isWarning: true,
                  title: 'Teks tidak ditemukan',
                  message: 'Tidak ada teks yang dapat dibaca dari foto. '
                      'Masukkan nilai dari label secara manual, atau kembali '
                      'dan ambil ulang foto.',
                )
              else if (nothingRead)
                const NoticeBanner(
                  isWarning: true,
                  title: 'Nilai gizi tidak dikenali',
                  message: 'Teks berhasil dibaca, tetapi tidak ada nilai '
                      'gizi yang dikenali. Masukkan nilai dari label, atau '
                      'ambil ulang foto.',
                )
              else
                Text(
                  'Pembacaan teks otomatis dapat keliru. Bandingkan setiap '
                  'nilai dengan label produk dan perbaiki jika perlu. Nilai '
                  'pada label umumnya dinyatakan per sajian.',
                  style: textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary),
                ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                controller: _name,
                label: 'Nama Produk (opsional)',
                hint: 'mis. Biskuit cokelat oat',
                prefixIcon: Icons.fastfood_outlined,
                textInputAction: TextInputAction.next,
                maxLength: 80,
              ),
              const SizedBox(height: AppSpacing.md),
              _field(
                label: '${AppStrings.servingSize} (wajib)',
                controller: _serving,
                unit: AppStrings.unitG,
                wasDetected: f.servingSizeG != null,
                validator: _servingValidator,
              ),
              _field(
                label: AppStrings.energy,
                controller: _energy,
                unit: AppStrings.unitKcal,
                wasDetected: f.energyKcal != null,
              ),
              _field(
                label: AppStrings.totalFat,
                controller: _fat,
                unit: AppStrings.unitG,
                wasDetected: f.totalFatG != null,
              ),
              _field(
                label: AppStrings.saturatedFat,
                controller: _satFat,
                unit: AppStrings.unitG,
                wasDetected: f.saturatedFatG != null,
              ),
              _field(
                label: AppStrings.protein,
                controller: _protein,
                unit: AppStrings.unitG,
                wasDetected: f.proteinG != null,
              ),
              _field(
                label: AppStrings.carbohydrates,
                controller: _carbs,
                unit: AppStrings.unitG,
                wasDetected: f.carbohydratesG != null,
              ),
              _field(
                label: AppStrings.sugar,
                controller: _sugar,
                unit: AppStrings.unitG,
                wasDetected: f.sugarG != null,
              ),
              _field(
                label: AppStrings.sodium,
                controller: _sodium,
                unit: AppStrings.unitMg,
                wasDetected: f.sodiumMg != null,
                action: TextInputAction.done,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppPrimaryButton(
                label: 'Analisis Gizi',
                icon: Icons.arrow_forward_rounded,
                onPressed: _analyze,
              ),
            ],
          ),
        ),
      ),
    );
  }
}