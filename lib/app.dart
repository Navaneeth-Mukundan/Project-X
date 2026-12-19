import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/theme/theme.dart';

class ProjectXApp extends StatefulWidget {
  const ProjectXApp({super.key, this.initialLocation = Routes.home});
  final String initialLocation;

  @override
  State<ProjectXApp> createState() => _ProjectXAppState();
}

class _ProjectXAppState extends State<ProjectXApp> {
  // Built once: rebuilding the router would reset navigation.
  late final GoRouter _router = buildRouter(initialLocation: widget.initialLocation);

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
