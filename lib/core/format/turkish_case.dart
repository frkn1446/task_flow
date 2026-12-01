/// Turkish letter case: `i` upper-cases to `İ` and `ı` to `I`, which Dart's
/// locale-free `toUpperCase` does not do ("aktif" must become "AKTİF").
String upperTr(String text) =>
    text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Lower-cases Turkish text: `I` becomes `ı` and `İ` becomes `i`.
String lowerTr(String text) =>
    text.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
