import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Things that leave the app: opening a web page or the store, and the system
/// share sheet. Behind an interface so tests do not need a phone.
abstract class ExternalActions {
  /// True if something opened.
  Future<bool> openUrl(String url);
  Future<void> share(String text);
}

class SystemExternalActions implements ExternalActions {
  @override
  Future<bool> openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('openUrl failed: $e');
      return false;
    }
  }

  @override
  Future<void> share(String text) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (e) {
      debugPrint('share failed: $e');
    }
  }
}

class FakeExternalActions implements ExternalActions {
  final opened = <String>[];
  final shared = <String>[];
  bool canOpen = true;

  @override
  Future<bool> openUrl(String url) async {
    opened.add(url);
    return canOpen;
  }

  @override
  Future<void> share(String text) async => shared.add(text);
}
