import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/localization/app_strings.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_history_providers.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/features/scan/presentation/widgets/scan_result_view.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.recordId});

  final String recordId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ScanRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pemindaian ini?'),
        content: const Text(
          'Pemindaian akan dihapus dari riwayat di perangkat ini. Tindakan '
          'ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await ref.read(scanImageStorageProvider).delete(record.imagePath);
    await ref.read(scanHistoryControllerProvider.notifier).remove(record.id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(scanHistoryControllerProvider);
    final matches = records.where((r) => r.id == recordId);
    final record = matches.isEmpty ? null : matches.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          if (record != null)
            IconButton(
              tooltip: 'Hapus pemindaian',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _delete(context, ref, record),
            ),
        ],
      ),
      body: SafeArea(
        child: record == null
            ? const Center(child: Text('Pemindaian ini tidak ditemukan.'))
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                children: [ScanResultView(record: record)],
              ),
      ),
    );
  }
}