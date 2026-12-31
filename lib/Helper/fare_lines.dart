double _num(dynamic v) => double.tryParse(v?.toString() ?? '') ?? 0;

/// The base charge is the sum of the distance, day and night charges. It only
/// gets its own line when none of these is shown, otherwise the same money
/// would stand in the list twice.
bool showBaseCharge({dynamic base, dynamic distance, dynamic day, dynamic night}) =>
    _num(base) != 0 &&
    _num(distance) == 0 &&
    _num(day) == 0 &&
    _num(night) == 0;

/// "60 min" or, for a ride that was paid before, also who got the money.
String overtimeText(dynamic minutes, dynamic paymentMedia) {
  final int min = _num(minutes).round();
  final String media = (paymentMedia ?? '').toString().trim().toLowerCase();
  final String paid = media.isEmpty || media == 'cash'
      ? ''
      : 'paid to the driver in cash';
  return [if (min > 0) '$min min', if (paid.isNotEmpty) paid].join(', ');
}

/// "18:05:09" -> "06:05 PM". Empty when there is no usable time.
String endTimeText(dynamic endTime) {
  final match = RegExp(r'(\d{1,2}):(\d{2})(?::\d{2})?\s*$')
      .firstMatch((endTime ?? '').toString());
  if (match == null) return '';
  final int hour = int.parse(match.group(1)!);
  if (hour > 23) return '';
  final int h = hour % 12 == 0 ? 12 : hour % 12;
  return '${h.toString().padLeft(2, '0')}:${match.group(2)} '
      '${hour < 12 ? 'AM' : 'PM'}';
}
