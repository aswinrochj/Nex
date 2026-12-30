import 'package:intl/intl.dart';

/// Amounts are whole numbers of hundredths (paise, cents), because decimal
/// fractions cannot be added exactly.
enum Currency {
  inr('Indian rupee', '₹', 'en_IN'),
  usd('US dollar', r'$', 'en_US'),
  eur('Euro', '€', 'en_US'),
  gbp('British pound', '£', 'en_US'),
  aed('UAE dirham', 'AED ', 'en_US');

  const Currency(this.label, this.symbol, this._locale);

  final String label;
  final String symbol;
  final String _locale;

  /// "₹1,20,000" or "₹99.50". Hundredths are shown only if there are any.
  String format(int amount) => NumberFormat.currency(
    locale: _locale,
    symbol: symbol,
    decimalDigits: amount % 100 == 0 ? 0 : 2,
  ).format(amount / 100);
}

final _amount = RegExp(
  r'^(-?)(\d{1,9}|\d{1,3}(?:,\d{2,3})*,\d{3})(?:\.(\d{1,2}))?$',
);

/// The largest amount that can be entered, in hundredths.
const maxAmount = 99999999999;

/// Reads "1,250.50" as 125050. Returns null for anything that is not clearly
/// an amount, such as "12,50".
int? parseAmount(String text, {bool allowNegative = false}) {
  final match = _amount.firstMatch(text.replaceAll(RegExp(r'\s'), ''));
  if (match == null) return null;
  final isNegative = match[1]!.isNotEmpty;
  if (isNegative && !allowNegative) return null;
  final whole = int.parse(match[2]!.replaceAll(',', ''));
  final amount = whole * 100 + int.parse((match[3] ?? '').padRight(2, '0'));
  if (amount > maxAmount) return null;
  return isNegative ? -amount : amount;
}

/// For editing: "1250.50", which [parseAmount] reads back.
String amountForInput(int amount) =>
    amount % 100 == 0 ? '${amount ~/ 100}' : (amount / 100).toStringAsFixed(2);
