import 'package:nutriscan/features/scan/domain/entities/label_detection_result.dart';
import 'package:nutriscan/features/scan/domain/services/label_detector.dart';

/// Honest placeholder: YOLOv11 is NOT integrated yet, so no detection is
/// performed and no bounding box is produced.
class NotConnectedLabelDetector implements LabelDetector {
  const NotConnectedLabelDetector();

  @override
  Future<LabelDetectionResult> detect(String imagePath) async {
    return const LabelDetectionResult(
      status: LabelDetectionStatus.notConnected,
      message: 'YOLOv11 is not connected yet. The whole photo is used for '
          'text recognition (development workflow).',
    );
  }
}