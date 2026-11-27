import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_history_providers.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/features/scan/presentation/widgets/scan_result_view.dart';
import 'package:nutriscan/shared/widgets/app_buttons.dart';

class ScanResultScreen extends ConsumerStatefulWidget {
  const ScanResultScreen({super.key});

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  bool _saving = false;

  Future<void> _save(ScanRecord record) async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      String? storedPath = record.imagePath;
      if (storedPath != null) {
        storedPath = await ref
            .read(scanImageStorageProvider)
            .persist(storedPath, record.id);
      }
      await ref
          .read(scanHistoryControllerProvider.notifier)
          .add(record.copyWith(imagePath: storedPath));

      if (!mounted) return;
      ref.read(scanSessionProvider.notifier).reset();
      messenger.showSnackBar(
        const SnackBar(content: Text('Scan saved to history.')),
      );
      context.go(AppRoutes.history);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not save the scan. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = ref.watch(scanSessionProvider).record;

    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('There is no result to show.'),
                const SizedBox(height: AppSpacing.md),
                FilledButton(
                  onPressed: () => context.go(AppRoutes.scan),
                  child: const Text('Start a new scan'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Scan result')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                children: [ScanResultView(record: record)],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: AppPrimaryButton(
                label: _saving ? 'Saving...' : 'Save to History',
                icon: Icons.bookmark_add_outlined,
                onPressed: _saving ? null : () => _save(record),
              ),
            ),
          ],
        ),
      ),
    );
  }
}