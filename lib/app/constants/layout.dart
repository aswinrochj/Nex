/// Spacing scale. Use these instead of literal paddings.
abstract final class Insets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

abstract final class Corners {
  static const double control = 12;
  static const double card = 16;
  static const double sheet = 24;
}

abstract final class Breakpoints {
  /// Window width from which the side rail replaces the bottom bar.
  static const double rail = 600;

  /// Content stops growing here so lines stay readable on tablets.
  static const double maxContentWidth = 720;
}
