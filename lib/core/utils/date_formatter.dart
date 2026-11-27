class DateFormatter {
  DateFormatter._();

  static const List<String> _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  /// Example: 24 November 2026
  static String fullDate(DateTime date) {
    return '${date.day} ${_months[date.month - 1]} ${date.year}';
  }
}