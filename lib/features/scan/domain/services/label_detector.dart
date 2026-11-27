import 'package:nutriscan/features/scan/domain/entities/label_detection_result.dart';

/// Finds the nutrition facts table in a photo.
/// A real YOLOv11 implementation replaces NotConnectedLabelDetector later.
abstract class LabelDetector {
  Future<LabelDetectionResult> detect(String imagePath);
}