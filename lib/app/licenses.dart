import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds bundled fonts and icons to Flutter's license page, as their
/// licenses (SIL OFL, MIT) require.
void registerBundledLicenses() {
  const bundled = {
    'Atkinson Hyperlegible Next':
        'assets/fonts/OFL-AtkinsonHyperlegibleNext.txt',
    'Literata': 'assets/fonts/OFL-Literata.txt',
    'Papicons': 'assets/icons/LICENSE-Papicons.txt',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: path) in bundled.entries) {
      yield LicenseEntryWithLineBreaks([
        name,
      ], await rootBundle.loadString(path));
    }
  });
}
