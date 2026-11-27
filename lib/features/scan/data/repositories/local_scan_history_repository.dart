import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/domain/repositories/scan_history_repository.dart';

class LocalScanHistoryRepository implements ScanHistoryRepository {
  LocalScanHistoryRepository(this._prefs);

  final SharedPreferences _prefs;

  String _key(String userId) => 'scan_history_$userId';

  @override
  List<ScanRecord> loadAll(String userId) {
    final raw = _prefs.getString(_key(userId));
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => ScanRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(String userId, List<ScanRecord> records) {
    return _prefs.setString(
      _key(userId),
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  @override
  Future<void> add(String userId, ScanRecord record) {
    return _write(userId, [record, ...loadAll(userId)]);
  }

  @override
  Future<void> delete(String userId, String recordId) {
    final remaining =
        loadAll(userId).where((r) => r.id != recordId).toList();
    return _write(userId, remaining);
  }

  @override
  Future<void> clear(String userId) => _prefs.remove(_key(userId));
}