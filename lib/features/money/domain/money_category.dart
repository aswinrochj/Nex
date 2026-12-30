import 'package:flutter/material.dart';

/// What money was spent on, or where it came from. The category also says
/// whether an entry adds to the balance or takes from it.
enum MoneyCategory {
  food('Food and drinks', Icons.restaurant),
  travel('Travel', Icons.directions_bus_outlined),
  bills('Rent and bills', Icons.receipt_long_outlined),
  shopping('Shopping', Icons.shopping_bag_outlined),
  education('Education and fees', Icons.school_outlined),
  health('Health', Icons.medical_services_outlined),
  entertainment('Entertainment', Icons.movie_outlined),
  savings('Savings and investments', Icons.savings_outlined),
  otherSpent('Other', Icons.more_horiz),

  salary('Salary or stipend', Icons.work_outline, isIncome: true),
  family('From family', Icons.family_restroom, isIncome: true),
  prize('Prize money', Icons.emoji_events_outlined, isIncome: true),
  refund('Refund', Icons.undo, isIncome: true),
  otherReceived('Other', Icons.more_horiz, isIncome: true);

  const MoneyCategory(this.label, this.icon, {this.isIncome = false});

  final String label;
  final IconData icon;
  final bool isIncome;

  static List<MoneyCategory> of({required bool income}) => [
    for (final category in values)
      if (category.isIncome == income) category,
  ];
}
