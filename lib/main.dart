import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'app.dart';
import 'core/app_providers.dart';
import 'core/auth/auth_service.dart';
import 'core/auth/fake_auth_service.dart';
import 'core/auth/firebase_auth_service.dart';
import 'core/gate/app_gate.dart';
import 'core/push/fcm_push_service.dart';
import 'core/push/push_service.dart';
import 'core/router/deep_links.dart';
import 'firebase_options.dart';
import 'core/licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  registerFontLicenses();
  AuthService auth;
  AppGate gate;
  PushService push;
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    auth = FirebaseAuthService();
    gate = RemoteConfigGate()..refresh();
    push = FcmPushService();
  } catch (e) {
    // Firebase is only configured for Android so far. Elsewhere (desktop,
    // web) the app still starts, on a demo sign-in that talks to nobody.
    debugPrint('Firebase init skipped: $e');
    auth = FakeAuthService();
    gate = FakeAppGate();
    push = FakePushService();
  }
  final links = DeepLinks()..listenToSystem();
  runApp(AppProviders(auth: auth, gate: gate, push: push, links: links, child: const ProjectXApp()));
}
