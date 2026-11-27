class OcrResult {
  const OcrResult({required this.rows});

  /// Text rebuilt row by row (left to right, top to bottom).
  final List<String> rows;

  String get rawText => rows.join('\n');
  bool get isEmpty => rows.isEmpty;
}

abstract class TextRecognitionService {
  Future<OcrResult> recognize(String imagePath);
}