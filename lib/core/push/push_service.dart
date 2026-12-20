import 'dart:async';

enum PushPermission {
  /// Never asked, or this platform cannot say.
  unknown,
  granted,
  denied,
}

/// The two Android channels. People can mute one without the other.
enum PushChannel {
  alerts('alerts', 'Alerts', 'Price and red-flag alerts you set up'),
  updates('updates', 'Updates', 'Results and news about your stocks');

  const PushChannel(this.id, this.label, this.about);
  final String id, label, about;

  static PushChannel fromId(String? id) => id == updates.id ? updates : alerts;
}

/// Push notifications behind an interface (Firebase Messaging in the app, a
/// fake in tests). Every notification that opens the app arrives as a link
/// like `projectx://company/INFY`.
abstract class PushService {
  /// Sets up channels and listeners. Never asks for permission.
  Future<void> init();

  Future<PushPermission> permission();

  /// Shows the system permission prompt (Android 13+ / iOS).
  Future<PushPermission> requestPermission();

  /// The FCM token, or null if there is none yet.
  Future<String?> token();
  Stream<String> get onTokenRefresh;
  Future<void> deleteToken();

  /// Links from notifications tapped while the app was in the background or
  /// in the foreground.
  Stream<String> get opened;

  /// The link from the notification that started the app from killed, if any.
  Future<String?> initialLink();
}

/// For tests and platforms without Firebase. Nothing is sent anywhere.
class FakePushService implements PushService {
  FakePushService({this.current = PushPermission.unknown, this.answer = PushPermission.unknown});

  PushPermission current;

  /// What the system prompt will answer.
  PushPermission answer;
  String? tokenValue = 'fake-fcm-token';
  String? initial;
  int prompts = 0;
  bool inited = false;
  bool tokenDeleted = false;
  final _opened = StreamController<String>.broadcast();
  final _refresh = StreamController<String>.broadcast();

  @override
  Future<void> init() async => inited = true;
  @override
  Future<PushPermission> permission() async => current;
  @override
  Future<PushPermission> requestPermission() async {
    prompts++;
    return current = answer;
  }

  @override
  Future<String?> token() async => tokenValue;
  @override
  Stream<String> get onTokenRefresh => _refresh.stream;
  @override
  Future<void> deleteToken() async {
    tokenDeleted = true;
    tokenValue = null;
  }

  @override
  Stream<String> get opened => _opened.stream;
  @override
  Future<String?> initialLink() async => initial;

  /// Test helpers.
  void tap(String link) => _opened.add(link);
  void refreshToken(String t) {
    tokenValue = t;
    _refresh.add(t);
  }
}
