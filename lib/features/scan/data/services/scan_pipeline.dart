import 'dart:io';

import 'image_preprocessor.dart';

class ScanPipeline {
  final ImagePreprocessor imagePreprocessor;

  ScanPipeline({
    required this.imagePreprocessor,
  });

  Future<File> process(File imageFile) async {
    final processedImage =
        await imagePreprocessor.preprocess(imageFile);

    return processedImage;
  }
}
