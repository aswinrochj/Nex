String greetingFor(DateTime time, {String? name}) {
  final greeting = switch (time.hour) {
    < 5 => 'Good night',
    < 12 => 'Good morning',
    < 17 => 'Good afternoon',
    _ => 'Good evening',
  };
  return name == null ? greeting : '$greeting, $name';
}
