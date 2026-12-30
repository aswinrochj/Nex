import 'package:flutter/foundation.dart';

import 'money_amount.dart';
import 'money_category.dart';

/// What the user has set up for the Money section. Amounts are in hundredths.
@immutable
class MoneySettings {
  const MoneySettings({
    this.currency = Currency.inr,
    this.lowBalance = 10000,
    this.asksMonthly = true,
    this.monthlyLimit,
    this.categoryLimits = const {},
  });

  /// Unknown or missing values become the defaults.
  factory MoneySettings.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const MoneySettings();
    int? limit(Object? value) => value is int && value > 0 ? value : null;
    final limits = json['categoryLimits'];
    return MoneySettings(
      currency: Currency.values.asNameMap()[json['currency']] ?? Currency.inr,
      lowBalance: limit(json['lowBalance']),
      asksMonthly: json['asksMonthly'] != false,
      monthlyLimit: limit(json['monthlyLimit']),
      categoryLimits: {
        if (limits is Map<String, dynamic>)
          for (final category in MoneyCategory.of(income: false))
            category: ?limit(limits[category.name]),
      },
    );
  }

  final Currency currency;

  /// Warn when the balance is below this. Null turns the warning off.
  final int? lowBalance;

  /// Ask for the bank balance on the 1st.
  final bool asksMonthly;

  /// The most the user wants to spend in a month, in total and per category.
  final int? monthlyLimit;
  final Map<MoneyCategory, int> categoryLimits;

  bool isLow(int balance) => lowBalance != null && balance < lowBalance!;

  MoneySettings copyWith({
    Currency? currency,
    int? Function()? lowBalance,
    bool? asksMonthly,
    int? Function()? monthlyLimit,
    Map<MoneyCategory, int>? categoryLimits,
  }) => MoneySettings(
    currency: currency ?? this.currency,
    lowBalance: lowBalance == null ? this.lowBalance : lowBalance(),
    asksMonthly: asksMonthly ?? this.asksMonthly,
    monthlyLimit: monthlyLimit == null ? this.monthlyLimit : monthlyLimit(),
    categoryLimits: categoryLimits ?? this.categoryLimits,
  );

  Map<String, dynamic> toJson() => {
    'currency': currency.name,
    'lowBalance': lowBalance,
    'asksMonthly': asksMonthly,
    'monthlyLimit': monthlyLimit,
    'categoryLimits': {
      for (final MapEntry(:key, :value) in categoryLimits.entries)
        key.name: value,
    },
  };
}
