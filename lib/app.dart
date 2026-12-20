import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'core/auth/auth_service.dart';
import 'core/gate/app_gate.dart';
import 'core/router/auth_redirect.dart' show entryRoutes;
import 'core/router/deep_links.dart';
import 'core/widgets/metric_widgets.dart' show NumberFormatScope;
import 'shared/stores/settings_store.dart';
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
  late final AuthService _auth = context.read<AuthService>();
  late final OnboardingFlag _onboarding = context.read<OnboardingFlag>();
  late final AppGate _gate = context.read<AppGate>();
  late final DeepLinks _links = context.read<DeepLinks>();
  late final GoRouter _router = buildRouter(
    initialLocation: widget.initialLocation,
    auth: _auth,
    onboarding: _onboarding,
    gate: _gate,
    onLink: (l) => _links.submit(l),
  );
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    // A deep link (a tapped push, or projectx://… from the system) waits until
    // the person is signed in and past the startup screens, then opens.
    for (final l in [_links, _auth, _gate, _onboarding, _router.routerDelegate]) {
      l.addListener(_tryOpenLink);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryOpenLink());
  }

  void _tryOpenLink() {
    final route = _links.pending;
    if (route == null || _opening) return;
    // Signed out for good: a link must not survive into the next login.
    if (_auth.ready && _gate.loaded && _auth.user == null) {
      _links.clear();
      return;
    }
    if (redirectFor(route, auth: _auth, onboarding: _onboarding, gate: _gate) != null) return;
    final here = _router.routerDelegate.currentConfiguration.uri.path;
    if (entryRoutes.contains(here)) return; // still on a startup screen
    _opening = true;
    _links.take();
    // Tabs are switched, companies open on top of whatever tab is showing.
    scheduleMicrotask(() {
      if (!mounted) return;
      if (route.startsWith('/company/')) {
        _router.push(route);
      } else {
        _router.go(route);
      }
      _opening = false;
    });
  }

  @override
  void dispose() {
    for (final l in [_links, _auth, _gate, _onboarding, _router.routerDelegate]) {
      l.removeListener(_tryOpenLink);
    }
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
        builder: (context, child) => NumberFormatScope(
          pref: context.watch<SettingsStore>().preferences.numberFormat,
          child: child ?? const SizedBox.shrink(),
        ),
      );
}
