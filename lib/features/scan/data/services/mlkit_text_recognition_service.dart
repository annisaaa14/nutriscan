import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'package:nutriscan/features/scan/domain/services/text_recognition_service.dart';

/// On-device OCR using Google ML Kit (Latin script, works offline).
class MlKitTextRecognitionService implements TextRecognitionService {
  @override
  Future<OcrResult> recognize(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized =
          await recognizer.processImage(InputImage.fromFilePath(imagePath));

      final lines = <TextLine>[
        for (final block in recognized.blocks) ...block.lines,
      ];
      lines.sort((a, b) =>
          a.boundingBox.center.dy.compareTo(b.boundingBox.center.dy));

      // Group lines that sit on the same visual row, so a label column and
      // its value column end up in the same string ("Total Fat 4 g").
      final rows = <List<TextLine>>[];
      for (final line in lines) {
        if (rows.isNotEmpty) {
          final last = rows.last;
          final avgCenter = last
                  .map((l) => l.boundingBox.center.dy)
                  .reduce((a, b) => a + b) /
              last.length;
          final tolerance = line.boundingBox.height * 0.6;
          if ((line.boundingBox.center.dy - avgCenter).abs() <= tolerance) {
            last.add(line);
            continue;
          }
        }
        rows.add([line]);
      }

      final texts = rows.map((row) {
        row.sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
        return row.map((l) => l.text).join(' ');
      }).toList();

      return OcrResult(rows: texts);
    } finally {
      await recognizer.close();
    }
  }
}