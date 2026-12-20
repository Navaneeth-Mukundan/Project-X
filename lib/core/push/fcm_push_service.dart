import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'push_service.dart';

/// Firebase Cloud Messaging + local notifications.
///
/// Where a push shows up:
/// - killed / background: Android draws it. The `channel_id` in the message (or
///   the manifest default, "updates") picks the channel. Tapping it starts the
///   app and [initialLink] / [opened] carry its `link`.
/// - foreground: FCM draws nothing, so we draw the notification ourselves on the
///   right channel. Tapping it comes back through [opened].
///
/// The `link` lives in the message `data`: `{"link": "projectx://company/INFY"}`.
class FcmPushService implements PushService {
  FcmPushService({FirebaseMessaging? messaging, FlutterLocalNotificationsPlugin? local})
      : _fcm = messaging ?? FirebaseMessaging.instance,
        _local = local ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _fcm;
  final FlutterLocalNotificationsPlugin _local;
  final _opened = StreamController<String>.broadcast();
  String? _launchLink;
  var _inited = false;
  var _nextId = 1;

  @override
  Stream<String> get opened => _opened.stream;

  @override
  Future<String?> initialLink() async => _launchLink;

  @override
  Future<void> init() async {
    if (_inited) return;
    _inited = true;
    try {
      await _local.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat_notification')),
        onDidReceiveNotificationResponse: (r) {
          final link = r.payload;
          if (link != null && link.isNotEmpty) _opened.add(link);
        },
      );
      final android = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        await android.createNotificationChannel(AndroidNotificationChannel(
          PushChannel.alerts.id, PushChannel.alerts.label,
          description: PushChannel.alerts.about, importance: Importance.high,
        ));
        await android.createNotificationChannel(AndroidNotificationChannel(
          PushChannel.updates.id, PushChannel.updates.label,
          description: PushChannel.updates.about, importance: Importance.defaultImportance,
        ));
      }

      // Started from killed by tapping a push (FCM) or one we drew ourselves.
      final first = await _fcm.getInitialMessage();
      _launchLink = _linkOf(first);
      if (_launchLink == null) {
        final launch = await _local.getNotificationAppLaunchDetails();
        if (launch?.didNotificationLaunchApp ?? false) _launchLink = launch?.notificationResponse?.payload;
      }

      FirebaseMessaging.onMessageOpenedApp.listen((m) {
        final l = _linkOf(m);
        if (l != null) _opened.add(l);
      });
      FirebaseMessaging.onMessage.listen(_showInForeground);
    } catch (e) {
      debugPrint('Push init failed: $e');
    }
  }

  static String? _linkOf(RemoteMessage? m) {
    final l = m?.data['link'];
    return l is String && l.isNotEmpty ? l : null;
  }

  Future<void> _showInForeground(RemoteMessage m) async {
    final n = m.notification;
    final title = n?.title ?? m.data['title'] as String?;
    final body = n?.body ?? m.data['body'] as String?;
    if (title == null && body == null) return;
    final channel = PushChannel.fromId((m.data['channel'] ?? n?.android?.channelId) as String?);
    try {
      await _local.show(
        id: _nextId++,
        title: title,
        body: body,
        payload: _linkOf(m),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id, channel.label,
            channelDescription: channel.about,
            importance: channel == PushChannel.alerts ? Importance.high : Importance.defaultImportance,
            priority: channel == PushChannel.alerts ? Priority.high : Priority.defaultPriority,
            icon: 'ic_stat_notification',
          ),
        ),
      );
    } catch (e) {
      debugPrint('Could not show notification: $e');
    }
  }

  @override
  Future<PushPermission> permission() async {
    try {
      return _map((await _fcm.getNotificationSettings()).authorizationStatus);
    } catch (_) {
      return PushPermission.unknown;
    }
  }

  @override
  Future<PushPermission> requestPermission() async {
    try {
      return _map((await _fcm.requestPermission()).authorizationStatus);
    } catch (_) {
      return PushPermission.unknown;
    }
  }

  static PushPermission _map(AuthorizationStatus s) => switch (s) {
        AuthorizationStatus.authorized || AuthorizationStatus.provisional => PushPermission.granted,
        AuthorizationStatus.denied || AuthorizationStatus.deniedPermanently => PushPermission.denied,
        AuthorizationStatus.notDetermined => PushPermission.unknown,
      };

  // The Firebase console's "Send test message" and the backend's FCM sends need
  // the classic registration token, which is still getToken (the newer
  // register() API hands out installation ids for a different kind of send).
  @override
  Future<String?> token() async {
    try {
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _fcm.onTokenRefresh;

  @override
  Future<void> deleteToken() async {
    try {
      // ignore: deprecated_member_use
      await _fcm.deleteToken();
    } catch (_) {}
  }
}
