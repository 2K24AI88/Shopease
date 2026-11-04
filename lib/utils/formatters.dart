/// Formats a price with two decimals, for example "$49.99".
String formatPrice(double value) => '\$${value.toStringAsFixed(2)}';

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Example: "2 Nov 2026"
String formatDay(DateTime date) {
  return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
}

/// Example: "2 Nov 2026, 5:42 PM"
String formatDateTime(DateTime date) {
  final int hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final String minute = date.minute.toString().padLeft(2, '0');
  final String period = date.hour >= 12 ? 'PM' : 'AM';
  return '${formatDay(date)}, $hour12:$minute $period';
}
