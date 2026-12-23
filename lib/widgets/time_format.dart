// Display formatting for Panchang/muhurta times. Exact instants are
// used for all determination; minute rounding is for display only.

const _monthAbbreviations = [
  '',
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

const _monthNamesTelugu = [
  '',
  'జనవరి',
  'ఫిబ్రవరి',
  'మార్చి',
  'ఏప్రిల్',
  'మే',
  'జూన్',
  'జూలై',
  'ఆగస్టు',
  'సెప్టెంబర్',
  'అక్టోబర్',
  'నవంబర్',
  'డిసెంబర్',
];

/// Local time rounded to the nearest minute, e.g. `5:39 AM`.
String formatTimeOfDay(DateTime time) {
  final t = time.second >= 30 ? time.add(const Duration(minutes: 1)) : time;
  final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final minute = t.minute.toString().padLeft(2, '0');
  final suffix = t.hour < 12 ? 'AM' : 'PM';
  return '$hour12:$minute $suffix';
}

bool _sameCivilDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// `, 23 Dec` when [time] falls on a different civil date than the
/// selected Hindu day's date, otherwise empty. Hindu-day events after
/// midnight belong to the next civil date and are labelled with it.
String nextCivilDateSuffix(
  DateTime time,
  DateTime selectedDate, {
  bool telugu = false,
}) => _sameCivilDate(time, selectedDate)
    ? ''
    : ', ${time.day} '
          '${telugu ? _monthNamesTelugu[time.month] : _monthAbbreviations[time.month]}';

/// Moonrise/moonset value: the time (labelled with its civil date when
/// it falls after midnight), or a clear none indicator in the chosen
/// language when no event occurs in the Hindu day.
String formatMoonEvent(
  DateTime? localEvent,
  DateTime selectedDate, {
  required bool telugu,
}) {
  if (localEvent == null) return telugu ? 'లేదు' : 'None';
  return '${formatTimeOfDay(localEvent)}'
      '${nextCivilDateSuffix(localEvent, selectedDate, telugu: telugu)}';
}

/// Timing window range, labelled with the start's civil date when the
/// window begins after midnight (next civil date).
String formatWindowRange(
  DateTime start,
  DateTime end,
  DateTime selectedDate, {
  bool telugu = false,
}) =>
    '${formatTimeOfDay(start)}'
    '${nextCivilDateSuffix(start, selectedDate, telugu: telugu)}'
    ' – ${formatTimeOfDay(end)}';
