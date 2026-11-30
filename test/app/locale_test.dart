import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:task_flow/app/locale.dart';

void main() {
  setUpAll(initializeAppLocale);

  test('default intl locale is tr_TR', () {
    expect(Intl.defaultLocale, 'tr_TR');
  });

  test('dates use Turkish names', () {
    final monday = DateTime(2026, 11, 30);
    expect(DateFormat.EEEE().format(monday), 'Pazartesi');
    expect(DateFormat.yMMMMd().format(monday), '30 Kasım 2026');
  });

  test('numbers use Turkish separators', () {
    expect(NumberFormat.decimalPattern().format(1234.5), '1.234,5');
  });
}
