/// Date helpers for «مستحقاتي». A day is a `YYYY-MM-DD` key, which sorts
/// correctly as text and survives storage unchanged.
library;

const monthNames = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

const monthNamesShort = [
  'ينا', 'فبر', 'مار', 'أبر', 'ماي', 'يون',
  'يول', 'أغس', 'سبت', 'أكت', 'نوف', 'ديس',
];

/// `DateTime.weekday` is 1 (Monday) through 7 (Sunday).
const weekdayNames = ['الاتنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

DateTime dayOnly(DateTime value) => DateTime(value.year, value.month, value.day);

String two(int value) => value < 10 ? '0$value' : '$value';

String dayKey(DateTime value) => '${value.year}-${two(value.month)}-${two(value.day)}';

DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

String arabicDate(DateTime value) =>
    '${weekdayNames[value.weekday - 1]} ${value.day} ${monthNames[value.month - 1]} ${value.year}';

String shortDate(DateTime value) => '${value.day} ${monthNames[value.month - 1]}';

String monthKey(DateTime value) => '${value.year}-${two(value.month)}';

String monthLabel(String key) {
  final parts = key.split('-');
  return '${monthNames[int.parse(parts[1]) - 1]} ${parts[0]}';
}

String monthLabelShort(String key) {
  final parts = key.split('-');
  return monthNamesShort[int.parse(parts[1]) - 1];
}

/// Whole calendar days from [from] to [to], counted in UTC so a daylight
/// saving switch can never turn a day into 23 or 25 hours.
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime.utc(from.year, from.month, from.day);
  final b = DateTime.utc(to.year, to.month, to.day);
  return b.difference(a).inDays;
}

String shiftDay(String key, int days) => dayKey(parseDayKey(key).add(Duration(days: days)));

String shiftDate(DateTime value, int days) => shiftDay(dayKey(value), days);

/// The first day of [months] months before [value]'s month.
String monthKeyBack(DateTime value, int months) {
  var year = value.year;
  var month = value.month - months;
  while (month < 1) {
    month += 12;
    year -= 1;
  }
  return '$year-${two(month)}';
}
