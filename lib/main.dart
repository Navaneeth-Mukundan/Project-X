import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'app.dart';
import 'core/app_providers.dart';
import 'core/licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  registerFontLicenses();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // Firebase isn't configured on every platform yet (e.g. desktop).
    // The app must still start; auth arrives in step 5.
    debugPrint('Firebase init skipped: $e');
  }
  runApp(const AppProviders(child: ProjectXApp()));
}
