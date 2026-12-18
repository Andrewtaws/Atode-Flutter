/// "9:32am today", "2:54pm yesterday", "9:32am, 1 Nov": when something
/// happened, relative to [now].
String whenText(DateTime at, DateTime now) {
  final h = at.hour % 12 == 0 ? 12 : at.hour % 12;
  final time =
      '$h:${at.minute.toString().padLeft(2, '0')}${at.hour < 12 ? 'am' : 'pm'}';
  final day = DateTime(at.year, at.month, at.day);
  final today = DateTime(now.year, now.month, now.day);
  // Rounded, as a day can be 23 or 25 hours when the clocks change.
  final days = (today.difference(day).inHours / 24).round();
  if (days == 0) return '$time today';
  if (days == 1) return '$time yesterday';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '$time, ${at.day} ${months[at.month - 1]}';
}
