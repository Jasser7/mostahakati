/// Money for «مستحقاتي»: everything is stored in minor units (piastres for the
/// pound, cents for the dollar) so no sum ever drifts.
library;

enum MoneyCurrency {
  egp,
  usd;

  String get key => name;

  String get label => switch (this) {
        MoneyCurrency.egp => 'جنيه',
        MoneyCurrency.usd => r'$',
      };

  String get nameInArabic => switch (this) {
        MoneyCurrency.egp => 'جنيه',
        MoneyCurrency.usd => 'دولار',
      };

  static MoneyCurrency fromKey(String? key) {
    for (final currency in MoneyCurrency.values) {
      if (currency.key == key) return currency;
    }
    return MoneyCurrency.egp;
  }
}

const minorPerUnit = 100;

/// `125050` in pounds becomes «1,250.50 ج.م»; whole amounts drop the decimals.
String formatMoney(int minor, MoneyCurrency currency, {bool withCurrency = true}) {
  final negative = minor < 0;
  final absolute = minor.abs();
  final units = absolute ~/ minorPerUnit;
  final fraction = absolute % minorPerUnit;
  final grouped = _group(units.toString());
  final body = fraction == 0 ? grouped : '$grouped.${two(fraction)}';
  final text = negative ? '-$body' : body;
  return withCurrency ? '$text ${currency.label}' : text;
}

String two(int value) => value < 10 ? '0$value' : '$value';

String _group(String digits) {
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(',');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}

const _arabicDigits = {
  '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
  '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
  '٫': '.',
};

/// Reads what a person types: Arabic or Western digits, thousands separators,
/// a trailing currency word. Returns null when there is no number in it.
int? parseAmount(String raw) {
  final mapped = StringBuffer();
  for (final rune in raw.trim().split('')) {
    mapped.write(_arabicDigits[rune] ?? rune);
  }
  final text = mapped.toString().replaceAll(',', '').replaceAll(' ', '');
  final match = RegExp(r'\d+(?:\.\d+)?').firstMatch(text);
  if (match == null) return null;
  final value = double.tryParse(match.group(0)!);
  if (value == null || value.isNaN || value.isInfinite || value < 0) return null;
  return (value * minorPerUnit).round();
}

/// The plain decimal form used in CSV files: `1250.50`.
String plainAmount(int minor) {
  final negative = minor < 0;
  final absolute = minor.abs();
  final units = absolute ~/ minorPerUnit;
  final fraction = absolute % minorPerUnit;
  final body = fraction == 0 ? '$units' : '$units.${two(fraction)}';
  return negative ? '-$body' : body;
}
