// Hand-written from android/app/google-services.json because `flutterfire
// configure` needs Node + the Firebase CLI, which are not installed here.
// Android only. Re-run `flutterfire configure` to add iOS/web.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) return android;
    throw UnsupportedError('Firebase is only configured for Android so far.');
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAMEFLIu03wOwYd3_RSJT3zPhr8Q1zifFc',
    appId: '1:615436870058:android:af13d1a8b1d0f333228bd3',
    messagingSenderId: '615436870058',
    projectId: 'project-x-5bc80',
    storageBucket: 'project-x-5bc80.firebasestorage.app',
  );

  /// Web client of the project: Google sign-in needs it as the server client id.
  static const googleServerClientId =
      '615436870058-qjvnrf7gsdtv10k6i942q35nuv0slqgt.apps.googleusercontent.com';
}
