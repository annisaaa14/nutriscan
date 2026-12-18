import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/image_preprocessor.dart';
import '../../data/services/scan_pipeline.dart';

final imagePreprocessorProvider = Provider<ImagePreprocessor>((ref) {
  return ImagePreprocessor();
});

final scanPipelineProvider = Provider<ScanPipeline>((ref) {
  return ScanPipeline(
    imagePreprocessor: ref.watch(imagePreprocessorProvider),
  );
});
