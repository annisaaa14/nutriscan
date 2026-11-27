import 'dart:ui';

enum LabelDetectionStatus { notConnected, detected, notFound }

class LabelDetectionResult {
  const LabelDetectionResult({
    required this.status,
    required this.message,
    this.normalizedBox,
  });

  final LabelDetectionStatus status;
  final String message;

  /// Bounding box of the nutrition facts table as fractions of the image
  /// (0.0 to 1.0): left, top, right, bottom. Null unless a real detector
  /// found a table.
  final Rect? normalizedBox;
}