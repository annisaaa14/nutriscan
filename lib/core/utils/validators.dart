/// Form validators. Each returns an error message, or null when valid.
class Validators {
  Validators._();

  static final RegExp _emailPattern =
      RegExp(r'^[\w.+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$');

  static String? requiredField(String? value, {String label = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi.';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email wajib diisi.';
    if (!_emailPattern.hasMatch(text)) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Kata sandi wajib diisi.';
    if (text.length < 8) return 'Kata sandi minimal 8 karakter.';
    return null;
  }

  /// Returns a validator that checks the confirmation matches the password.
  static String? Function(String?) confirmPassword(
    String Function() originalPassword,
  ) {
    return (value) {
      if (value == null || value.isEmpty) {
        return 'Silakan konfirmasi kata sandi Anda.';
      }
      if (value != originalPassword()) {
        return 'Kata sandi tidak cocok.';
      }
      return null;
    };
  }

  static String? age(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Usia wajib diisi.';
    final age = int.tryParse(text);
    if (age == null) return 'Masukkan usia dalam bilangan bulat.';
    if (age < 1 || age > 120) return 'Masukkan usia antara 1 dan 120.';
    return null;
  }
}