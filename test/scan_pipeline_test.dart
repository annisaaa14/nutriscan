import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutriscan/features/scan/data/services/image_preprocessor.dart';
import 'package:nutriscan/features/scan/data/services/scan_pipeline.dart';

void main() {
  late Directory tempDirectory;
  late ScanPipeline scanPipeline;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp(
      'nutriscan_test_',
    );

    scanPipeline = ScanPipeline(
      imagePreprocessor: ImagePreprocessor(),
    );
  });

  tearDown(() async {
    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  test('Berhasil memproses file gambar', () async {
    final imageFile = File('${tempDirectory.path}/test_image.jpg');

    await imageFile.writeAsBytes([1, 2, 3, 4, 5]);

    final result = await scanPipeline.process(imageFile);

    expect(result.existsSync(), isTrue);
    expect(result.path, imageFile.path);
  });

  test('Gagal jika file gambar tidak ditemukan', () async {
    final imageFile = File('${tempDirectory.path}/missing.jpg');

    expect(
      () => scanPipeline.process(imageFile),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('Gagal jika file gambar kosong', () async {
    final imageFile = File('${tempDirectory.path}/empty.jpg');

    await imageFile.writeAsBytes([]);

    expect(
      () => scanPipeline.process(imageFile),
      throwsA(isA<FormatException>()),
    );
  });
}
