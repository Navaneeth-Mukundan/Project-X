import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/auth/auth_service.dart';
import 'core/gate/app_gate.dart';
import 'core/storage/onboarding_flag.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/theme/theme.dart';

class ProjectXApp extends StatefulWidget {
  const ProjectXApp({super.key, this.initialLocation = Routes.splash});
  final String initialLocation;

  @override
  State<ProjectXApp> createState() => _ProjectXAppState();
}

class _ProjectXAppState extends State<ProjectXApp> {
  // Built once: rebuilding the router would reset navigation.
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
    auth: context.read<AuthService>(),
    onboarding: context.read<OnboardingFlag>(),
    gate: context.read<AppGate>(),
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Project X',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        darkTheme: buildTheme(),
        themeMode: ThemeMode.dark,
        routerConfig: _router,
      );
}
