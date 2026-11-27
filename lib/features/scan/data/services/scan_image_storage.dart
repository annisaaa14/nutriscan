import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Copies a captured photo into the app's permanent documents folder so it
/// survives after the temporary camera file is cleaned up.
class ScanImageStorage {
  Future<String> persist(String sourcePath, String id) async {
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/scan_images');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final target = '${folder.path}/$id.jpg';
    await File(sourcePath).copy(target);
    return target;
  }

  Future<void> delete(String? path) async {
    if (path == null) return;
    try {
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Ignore: a missing image must never block deleting a record.
    }
  }
}