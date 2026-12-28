const _months = [
  'january', 'february', 'march', 'april', 'may', 'june', //
  'july', 'august', 'september', 'october', 'november', 'december',
];

/// Months counted from year 0. [end] is exclusive, so a job that ends in April
/// covers all of April.
typedef MonthRange = ({int start, int end});

/// Reads "November 2024 – Present" or "Nov 2024 - Dec 2025".
/// Returns null when the text can't be read, so one typo in the JSON hides a
/// single bar instead of breaking the page.
MonthRange? parseMonthRange(String text, DateTime now) {
  final parts = text.split(RegExp(r'[–—-]'));
  if (parts.length != 2) return null;
  final start = _month(parts[0], now);
  final last = _month(parts[1], now);
  if (start == null || last == null || last < start) return null;
  return (start: start, end: last + 1);
}

int? _month(String text, DateTime now) {
  final clean = text.trim().toLowerCase();
  if (clean == 'present') return now.year * 12 + now.month - 1;
  final match = RegExp(r'^([a-z]{3,})\.?\s+(\d{4})$').firstMatch(clean);
  if (match == null) return null;
  final month = _months.indexWhere((m) => m.startsWith(match[1]!));
  return month < 0 ? null : int.parse(match[2]!) * 12 + month;
}

/// "November 2024 – Present" -> ["Nov 2024", "Present"], for tight columns.
List<String> shortDates(String duration) => [
      for (final part in duration.split(RegExp(r'[–—-]')))
        part.trim().replaceFirstMapped(
            RegExp(r'^([A-Za-z]{3})[a-z]*\.? '), (m) => '${m[1]} '),
    ];

/// "2025-12-22" -> "22 December 2025".
String formatDate(String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  final month = _months[date.month - 1];
  return '${date.day} ${month[0].toUpperCase()}${month.substring(1)} '
      '${date.year}';
}
