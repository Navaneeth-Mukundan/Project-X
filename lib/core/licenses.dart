import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Inter and Space Grotesk are SIL OFL 1.1: the license text has to ship with
/// the app. Registering it puts both under Flutter's license page
/// (showLicensePage), next to the package licenses.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    const fonts = [
      ('Inter', 'assets/licenses/Inter-OFL.txt'),
      ('Space Grotesk', 'assets/licenses/SpaceGrotesk-OFL.txt'),
    ];
    for (final (name, asset) in fonts) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString(asset));
    }
  });
}
