import 'dart:io';

class ImagePreprocessor {
  Future<File> preprocess(File imageFile) async {
    if (!await imageFile.exists()) {
      throw FileSystemException(
        'File gambar tidak ditemukan.',
        imageFile.path,
      );
    }

    final fileSize = await imageFile.length();

    if (fileSize == 0) {
      throw FormatException('File gambar kosong.');
    }

    // Validasi gambar sebelum diteruskan ke proses scanning.
    return imageFile;
  }
}