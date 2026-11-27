import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutriscan/core/storage/preferences_service.dart';
import 'package:nutriscan/features/auth/presentation/providers/auth_providers.dart';
import 'package:nutriscan/features/scan/data/repositories/local_scan_history_repository.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/domain/repositories/scan_history_repository.dart';

final scanHistoryRepositoryProvider = Provider<ScanHistoryRepository>((ref) {
  return LocalScanHistoryRepository(ref.watch(sharedPreferencesProvider));
});

/// State = the logged-in user's saved scans, newest first.
class ScanHistoryController extends Notifier<List<ScanRecord>> {
  @override
  List<ScanRecord> build() {
    final user = ref.watch(authControllerProvider);
    if (user == null) return const [];
    return ref.watch(scanHistoryRepositoryProvider).loadAll(user.id);
  }

  Future<void> add(ScanRecord record) async {
    final user = ref.read(authControllerProvider);
    if (user == null) return;
    await ref.read(scanHistoryRepositoryProvider).add(user.id, record);
    state = [record, ...state];
  }

  Future<void> remove(String recordId) async {
    final user = ref.read(authControllerProvider);
    if (user == null) return;
    await ref.read(scanHistoryRepositoryProvider).delete(user.id, recordId);
    state = state.where((r) => r.id != recordId).toList();
  }

  Future<void> clear() async {
    final user = ref.read(authControllerProvider);
    if (user == null) return;
    await ref.read(scanHistoryRepositoryProvider).clear(user.id);
    state = const [];
  }
}

final scanHistoryControllerProvider =
    NotifierProvider<ScanHistoryController, List<ScanRecord>>(
  ScanHistoryController.new,
);