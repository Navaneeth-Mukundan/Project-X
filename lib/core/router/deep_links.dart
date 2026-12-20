import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'routes.dart';

/// `projectx://company/INFY` → `/company/INFY`, `projectx://alerts` → `/alerts`.
/// Anything else (another scheme, an unknown host, a odd symbol) is null, so a
/// bad link can never open a screen that does not exist.
String? routeForLink(String link) {
  final u = Uri.tryParse(link.trim());
  if (u == null || u.scheme != 'projectx') return null;
  switch (u.host) {
    case 'alerts':
      return Routes.alerts;
    case 'company':
      final parts = u.pathSegments.where((s) => s.isNotEmpty).toList();
      if (parts.isEmpty) return null;
      final symbol = Uri.decodeComponent(parts.first).toUpperCase();
      return _symbol.hasMatch(symbol) ? Routes.company(symbol) : null;
  }
  return null;
}

final _symbol = RegExp(r'^[A-Z0-9&:.\-]{1,24}$');

/// The one door every deep link goes through: taps on a push (killed,
/// background or foreground) and links from the system. The app opens
/// [pending] once the person is signed in and past the startup screens, so a
/// link that arrives on the splash is not lost.
class DeepLinks extends ChangeNotifier {
  String? _pending;

  /// The route waiting to be opened, if any.
  String? get pending => _pending;

  /// Takes a raw link. Returns false (and ignores it) if it is not one of ours.
  bool submit(String link) {
    final route = routeForLink(link);
    if (route == null) return false;
    _pending = route;
    notifyListeners();
    return true;
  }

  /// Hands over the waiting route and forgets it.
  String? take() {
    final r = _pending;
    _pending = null;
    return r;
  }

  void clear() => _pending = null;

  StreamSubscription<Uri>? _sub;

  /// Listens to links the system hands us (a tap on projectx://… anywhere).
  /// Safe to call on platforms without support: it just does nothing.
  Future<void> listenToSystem() async {
    try {
      final links = AppLinks();
      final first = await links.getInitialLink();
      if (first != null) submit(first.toString());
      _sub = links.uriLinkStream.listen((u) => submit(u.toString()), onError: (_) {});
    } catch (e) {
      debugPrint('System links unavailable: $e');
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
