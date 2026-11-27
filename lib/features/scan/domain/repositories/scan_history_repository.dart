import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';

abstract class ScanHistoryRepository {
  /// Newest first.
  List<ScanRecord> loadAll(String userId);

  Future<void> add(String userId, ScanRecord record);

  Future<void> delete(String userId, String recordId);

  Future<void> clear(String userId);
}