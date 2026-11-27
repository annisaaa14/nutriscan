import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nutriscan/features/scan/data/services/mlkit_text_recognition_service.dart';
import 'package:nutriscan/features/scan/data/services/not_connected_label_detector.dart';
import 'package:nutriscan/features/scan/data/services/nutrition_parser.dart';
import 'package:nutriscan/features/scan/data/services/rule_based_nutrition_analyzer.dart';
import 'package:nutriscan/features/scan/data/services/scan_image_storage.dart';
import 'package:nutriscan/features/scan/domain/entities/label_detection_result.dart';
import 'package:nutriscan/features/scan/domain/entities/nutrition_facts.dart';
import 'package:nutriscan/features/scan/domain/entities/scan_record.dart';
import 'package:nutriscan/features/scan/domain/services/label_detector.dart';
import 'package:nutriscan/features/scan/domain/services/nutrition_analyzer.dart';
import 'package:nutriscan/features/scan/domain/services/text_recognition_service.dart';

// Swap these implementations later (real YOLOv11, API-backed analyzer)
// without touching any screen.
final labelDetectorProvider =
    Provider<LabelDetector>((ref) => const NotConnectedLabelDetector());

final textRecognitionServiceProvider =
    Provider<TextRecognitionService>((ref) => MlKitTextRecognitionService());

final nutritionParserProvider =
    Provider<NutritionParser>((ref) => const NutritionParser());

final nutritionAnalyzerProvider =
    Provider<NutritionAnalyzer>((ref) => const RuleBasedNutritionAnalyzer());

final scanImageStorageProvider =
    Provider<ScanImageStorage>((ref) => ScanImageStorage());

/// Everything about the scan currently in progress.
class ScanSession {
  const ScanSession({
    this.imagePath,
    this.detection,
    this.nutrition,
    this.ocrRowCount = 0,
    this.record,
  });

  final String? imagePath;
  final LabelDetectionResult? detection;
  final NutritionFacts? nutrition;
  final int ocrRowCount;
  final ScanRecord? record;
}

class ScanSessionController extends Notifier<ScanSession> {
  @override
  ScanSession build() => const ScanSession();

  /// Starts a new scan with a captured or picked photo.
  void startWithImage(String path) => state = ScanSession(imagePath: path);

  void setExtraction({
    required LabelDetectionResult detection,
    required NutritionFacts nutrition,
    required int ocrRowCount,
  }) {
    state = ScanSession(
      imagePath: state.imagePath,
      detection: detection,
      nutrition: nutrition,
      ocrRowCount: ocrRowCount,
    );
  }

  void setRecord(NutritionFacts reviewed, ScanRecord record) {
    state = ScanSession(
      imagePath: state.imagePath,
      detection: state.detection,
      nutrition: reviewed,
      ocrRowCount: state.ocrRowCount,
      record: record,
    );
  }

  void reset() => state = const ScanSession();
}

final scanSessionProvider =
    NotifierProvider<ScanSessionController, ScanSession>(
  ScanSessionController.new,
);