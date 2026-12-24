/// The locative ending ("-de/-da/-te/-ta") of a time of day as it is read
/// out: `21:30'da`, `21:00'de`, `20:05'te`. A time read "on dört kırk" ends
/// like its minutes, a full hour like the hour.
String atTimeSuffix(int minuteOfDay) {
  final minute = minuteOfDay % 60;
  final said = minute == 0 ? (minuteOfDay ~/ 60) % 24 : minute;
  final unit = said % 10;
  if (unit != 0) {
    return const [
      '',
      'de',
      'de',
      'te',
      'te',
      'te',
      'da',
      'de',
      'de',
      'da',
    ][unit];
  }
  return switch (said) {
    20 || 50 => 'de',
    40 => 'ta',
    // sıfır, on, otuz
    _ => 'da',
  };
}
