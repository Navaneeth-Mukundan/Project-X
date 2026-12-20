import 'package:package_info_plus/package_info_plus.dart';

/// "1.0.0 (1)". Falls back to "unknown" where the plugin is not there (tests).
Future<String> installedVersionLabel() async {
  try {
    final p = await PackageInfo.fromPlatform();
    return p.buildNumber.isEmpty ? p.version : '${p.version} (${p.buildNumber})';
  } catch (_) {
    return 'unknown';
  }
}
