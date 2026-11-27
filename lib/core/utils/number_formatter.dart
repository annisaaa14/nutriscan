import 'package:nutriscan/core/localization/app_strings.dart';

/// Indonesian number formatting: "." for thousands, "," for decimals.
class NumberFormatter {
  NumberFormatter._();

  /// 1500 -> "1.500", 12.5 -> "12,5", 25 -> "25"
  static String decimal(double value, {int maxDecimals = 1}) {
    final fixed = value.abs().toStringAsFixed(maxDecimals);
    final parts = fixed.split('.');
    final intPart = parts[0];
    var fraction = parts.length > 1 ? parts[1] : '';
    fraction = fraction.replaceFirst(RegExp(r'0+$'), '');

    final buffer = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      final remaining = intPart.length - i;
      buffer.write(intPart[i]);
      if (remaining > 1 && remaining % 3 == 1) buffer.write('.');
    }

    final sign = value < 0 && (intPart != '0' || fraction.isNotEmpty) ? '-' : '';
    return fraction.isEmpty
        ? '$sign$buffer'
        : '$sign$buffer,$fraction';
  }

  /// "1.500 mg", or "Tidak tersedia" when the value is missing.
  static String withUnit(double? value, String unit) {
    if (value == null) return AppStrings.notAvailable;
    return '${decimal(value)} $unit';
  }

  /// Text for an input field: no thousands separator, comma decimal.
  static String forInput(double? value) {
    if (value == null) return '';
    final rounded = double.parse(value.toStringAsFixed(2));
    final text = rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toString();
    return text.replaceAll('.', ',');
  }

  /// Reads what a person typed: "12,5", "12.5", "1.500" or "1500".
  static double? parseInput(String raw) {
    final text = raw.trim().replaceAll(' ', '');
    if (text.isEmpty) return null;
    if (text.contains(',')) {
      return double.tryParse(text.replaceAll('.', '').replaceAll(',', '.'));
    }
    if (RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$').hasMatch(text)) {
      return double.tryParse(text.replaceAll('.', ''));
    }
    return double.tryParse(text);
  }
}