import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/core/utils/validators.dart';
import 'package:nutriscan/features/auth/presentation/providers/auth_providers.dart';
import 'package:nutriscan/features/profile/domain/entities/health_profile.dart';
import 'package:nutriscan/features/profile/presentation/providers/health_profile_providers.dart';
import 'package:nutriscan/shared/widgets/app_buttons.dart';
import 'package:nutriscan/shared/widgets/app_text_field.dart';

/// Used both for first-time setup (isSetup = true) and for editing.
class HealthProfileFormScreen extends ConsumerStatefulWidget {
  const HealthProfileFormScreen({super.key, required this.isSetup});

  final bool isSetup;

  @override
  ConsumerState<HealthProfileFormScreen> createState() =>
      _HealthProfileFormScreenState();
}

class _HealthProfileFormScreenState
    extends ConsumerState<HealthProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _otherController;
  late final TextEditingController _historyController;

  Gender? _gender;
  late Set<HealthCondition> _conditions;
  bool _showConditionError = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(healthProfileControllerProvider);
    _nameController = TextEditingController(text: existing?.fullName ?? '');
    _ageController =
        TextEditingController(text: existing == null ? '' : '${existing.age}');
    _otherController =
        TextEditingController(text: existing?.otherConditionNote ?? '');
    _historyController =
        TextEditingController(text: existing?.medicalHistory ?? '');
    _gender = existing?.gender;
    _conditions = {...?existing?.conditions};
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _otherController.dispose();
    _historyController.dispose();
    super.dispose();
  }

  void _toggleCondition(HealthCondition condition) {
    setState(() {
      _showConditionError = false;
      if (condition == HealthCondition.none) {
        _conditions = {HealthCondition.none};
        return;
      }
      final next = {..._conditions}..remove(HealthCondition.none);
      if (!next.add(condition)) next.remove(condition);
      _conditions = next;
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final formValid = _formKey.currentState!.validate();
    if (_conditions.isEmpty) {
      setState(() => _showConditionError = true);
    }
    if (!formValid || _conditions.isEmpty) return;

    setState(() => _saving = true);

    final profile = HealthProfile(
      fullName: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      gender: _gender,
      conditions: _conditions,
      otherConditionNote: _conditions.contains(HealthCondition.other)
          ? _otherController.text.trim()
          : '',
      medicalHistory: _historyController.text.trim(),
      updatedAt: DateTime.now(),
    );

    await ref.read(healthProfileControllerProvider.notifier).save(profile);
    if (!mounted) return;

    if (widget.isSetup) {
      context.go(AppRoutes.home);
    } else {
      final messenger = ScaffoldMessenger.of(context);
      context.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: widget.isSetup ? null : AppBar(title: const Text('Edit Profil')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              if (widget.isSetup) ...[
                const SizedBox(height: AppSpacing.sm),
                Text('Ceritakan tentang Anda',
                    style: textTheme.headlineLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Profil kesehatan Anda membantu NutriScan menjelaskan '
                  'label gizi sesuai kebutuhan Anda. Anda dapat mengubahnya '
                  'nanti.',
                  style: textTheme.bodyLarge
                      ?.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppTextField(
                controller: _nameController,
                label: 'Nama Lengkap',
                hint: 'Nama lengkap Anda',
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                maxLength: 60,
                validator: (v) =>
                    Validators.requiredField(v, label: 'Nama lengkap'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _ageController,
                label: 'Usia',
                hint: 'mis. 34',
                prefixIcon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 3,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: Validators.age,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Jenis Kelamin (opsional)', style: textTheme.labelLarge),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<Gender>(
                  emptySelectionAllowed: true,
                  showSelectedIcon: false,
                  segments: [
                    for (final g in Gender.values)
                      ButtonSegment<Gender>(value: g, label: Text(g.label)),
                  ],
                  selected: _gender == null ? <Gender>{} : {_gender!},
                  onSelectionChanged: (selection) => setState(
                    () => _gender = selection.isEmpty ? null : selection.first,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Kondisi Kesehatan', style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Pilih semua yang sesuai.',
                style: textTheme.bodyMedium
                    ?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final condition in HealthCondition.values) ...[
                _ConditionTile(
                  condition: condition,
                  selected: _conditions.contains(condition),
                  onTap: () => _toggleCondition(condition),
                ),
                const SizedBox(height: 10),
              ],
              if (_showConditionError)
                const Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Pilih setidaknya satu opsi.',
                    style: TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
              if (_conditions.contains(HealthCondition.other)) ...[
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _otherController,
                  label: 'Kondisi Lain (opsional)',
                  hint: 'Jelaskan kondisi Anda',
                  maxLength: 80,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _historyController,
                label: 'Riwayat Penyakit (opsional)',
                hint: 'Hal yang relevan, seperti alergi atau diagnosis '
                    'sebelumnya',
                maxLines: 4,
                maxLength: 500,
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded,
                        size: 20, color: AppColors.primaryDark),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Expanded(
                      child: Text(
                        'Analisis khusus kondisi saat ini mencakup diabetes, '
                        'hipertensi, dan kolesterol tinggi. Pilihan lainnya '
                        'tetap disimpan di profil Anda, tetapi NutriScan '
                        'belum menyediakan analisis khusus untuk kondisi '
                        'tersebut. Informasi Anda hanya disimpan di '
                        'perangkat ini.',
                        style: textTheme.bodyMedium
                            ?.copyWith(color: AppColors.primaryDark),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: _saving ? 'Menyimpan...' : 'Simpan Profil',
                onPressed: _saving ? null : _save,
              ),
              if (widget.isSetup) ...[
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: () =>
                        ref.read(authControllerProvider.notifier).logout(),
                    child: const Text('Gunakan akun lain'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

IconData _iconFor(HealthCondition condition) {
  return switch (condition) {
    HealthCondition.none => Icons.favorite_border_rounded,
    HealthCondition.diabetes => Icons.bloodtype_rounded,
    HealthCondition.hypertension => Icons.monitor_heart_rounded,
    HealthCondition.highCholesterol => Icons.water_drop_rounded,
    HealthCondition.other => Icons.more_horiz_rounded,
  };
}

class _ConditionTile extends StatelessWidget {
  const _ConditionTile({
    required this.condition,
    required this.selected,
    required this.onTap,
  });

  final HealthCondition condition;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: condition.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: selected ? AppColors.primarySoft : AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                _iconFor(condition),
                size: 22,
                color:
                    selected ? AppColors.primaryDark : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  condition.label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: selected
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}