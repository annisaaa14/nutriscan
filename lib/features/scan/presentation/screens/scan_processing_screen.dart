import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/localization/app_strings.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/scan/domain/entities/label_detection_result.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/features/scan/presentation/widgets/detection_image_view.dart';
import 'package:nutriscan/shared/widgets/app_card.dart';

/// Runs label detection, OCR and parsing, then opens the review screen.
class ScanProcessingScreen extends ConsumerStatefulWidget {
  const ScanProcessingScreen({super.key});

  @override
  ConsumerState<ScanProcessingScreen> createState() =>
      _ScanProcessingScreenState();
}

class _ScanProcessingScreenState extends ConsumerState<ScanProcessingScreen> {
  int _step = 0; // 0 detect, 1 OCR, 2 parse
  LabelDetectionResult? _detection;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final path = ref.read(scanSessionProvider).imagePath;
    if (path == null) {
      setState(() => _error = 'Belum ada foto yang dipilih.');
      return;
    }

    setState(() {
      _error = null;
      _step = 0;
    });

    try {
      final detection = await ref.read(labelDetectorProvider).detect(path);
      if (!mounted) return;
      setState(() {
        _detection = detection;
        _step = 1;
      });

      final ocr =
          await ref.read(textRecognitionServiceProvider).recognize(path);
      if (!mounted) return;
      setState(() => _step = 2);

      final facts = ref.read(nutritionParserProvider).parse(ocr.rows);
      ref.read(scanSessionProvider.notifier).setExtraction(
            detection: detection,
            nutrition: facts,
            ocrRowCount: ocr.rows.length,
          );

      if (!mounted) return;
      context.pushReplacement(AppRoutes.scanReview);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Foto tidak dapat diproses. Silakan kembali dan coba lagi, '
            'atau gunakan foto lain.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = ref.watch(scanSessionProvider).imagePath;
    final textTheme = Theme.of(context).textTheme;
    final detection = _detection;

    return Scaffold(
      appBar: AppBar(title: const Text('Sedang Memproses')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          children: [
            if (path != null)
              SizedBox(
                height: 260,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  child: Container(
                    color: AppColors.lightGray,
                    child: DetectionImageView(
                      imagePath: path,
                      box: detection?.normalizedBox,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            AppCard(
              child: Column(
                children: [
                  _StepRow(
                    title: 'Mendeteksi area tabel gizi',
                    state: _stateFor(0),
                    note: detection?.message,
                    noteIsWarning: detection?.status ==
                        LabelDetectionStatus.notConnected,
                  ),
                  const Divider(height: 24),
                  _StepRow(
                    title: 'Membaca teks pada label',
                    state: _stateFor(1),
                  ),
                  const Divider(height: 24),
                  _StepRow(
                    title: 'Mencari nilai gizi',
                    state: _stateFor(2),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                _error!,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.error),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      child: const Text('Kembali'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _run,
                      child: const Text(AppStrings.tryAgain),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  _StepState _stateFor(int index) {
    if (_error != null && index == _step) return _StepState.failed;
    if (index < _step) return _StepState.done;
    if (index == _step) return _StepState.running;
    return _StepState.waiting;
  }
}

enum _StepState { waiting, running, done, failed }

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.title,
    required this.state,
    this.note,
    this.noteIsWarning = false,
  });

  final String title;
  final _StepState state;
  final String? note;
  final bool noteIsWarning;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final Widget leading = switch (state) {
      _StepState.running => const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      _StepState.done => noteIsWarning
          ? const Icon(Icons.info_outline_rounded,
              color: AppColors.warning, size: 22)
          : const Icon(Icons.check_circle_rounded,
              color: AppColors.primary, size: 22),
      _StepState.failed =>
        const Icon(Icons.error_rounded, color: AppColors.error, size: 22),
      _StepState.waiting => const Icon(Icons.circle_outlined,
          color: AppColors.border, size: 22),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        leading,
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.titleMedium?.copyWith(
                  color: state == _StepState.waiting
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: 4),
                Text(
                  note!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: noteIsWarning
                        ? AppColors.warning
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}