const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Dec 2026"
String formatDay(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// "12 – 14 Dec 2026", "30 Dec 2026 – 2 Jan 2027" or a single day.
String formatRange(DateTime start, DateTime end) {
  final sameDay = start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
  if (sameDay) return formatDay(start);
  if (start.year == end.year && start.month == end.month) {
    return '${start.day} – ${end.day} ${_months[end.month - 1]} ${end.year}';
  }
  return '${formatDay(start)} – ${formatDay(end)}';
}