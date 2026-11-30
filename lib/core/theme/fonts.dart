import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Fonts embedded under `assets/fonts/` (DECISIONS K6, DESIGN §6).
///
/// All are OFL-licensed variable fonts with Turkish glyph coverage; Flutter
/// maps `FontWeight` onto the `wght` axis, so one file covers every weight.
/// [family] must match the `family` name declared in `pubspec.yaml`.
enum AppFont {
  inter(family: 'Inter', dir: 'inter', file: 'Inter-Variable.ttf'),
  nunito(family: 'Nunito', dir: 'nunito', file: 'Nunito-Variable.ttf'),
  roboto(family: 'Roboto', dir: 'roboto', file: 'Roboto-Variable.ttf'),
  sourceSerif4(
    family: 'Source Serif 4',
    dir: 'source_serif_4',
    file: 'SourceSerif4-Variable.ttf',
  ),
  jetBrainsMono(
    family: 'JetBrains Mono',
    dir: 'jetbrains_mono',
    file: 'JetBrainsMono-Variable.ttf',
    monospace: true,
  ),
  caveat(family: 'Caveat', dir: 'caveat', file: 'Caveat-Variable.ttf');

  new({
    required this.family,
    required this.dir,
    required this.file,
    this.monospace = false,
  });

  final String family;
  final String dir;
  final String file;
  final bool monospace;

  String get asset => 'assets/fonts/$dir/$file';

  String get licenseAsset => 'assets/fonts/$dir/OFL.txt';
}

/// Adds the OFL licence of every embedded font to the app's licence page,
/// as the OFL requires the licence to accompany the font.
void registerFontLicenses({AssetBundle? bundle}) {
  final source = bundle ?? rootBundle;
  LicenseRegistry.addLicense(() => fontLicenseEntries(source));
}

@visibleForTesting
Stream<LicenseEntry> fontLicenseEntries(AssetBundle bundle) async* {
  for (final font in AppFont.values) {
    final text = await bundle.loadString(font.licenseAsset);
    yield LicenseEntryWithLineBreaks([font.family], text);
  }
}
