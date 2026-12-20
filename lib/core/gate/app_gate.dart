import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';

enum GateStatus { ok, updateRequired, maintenance }

/// 1.2.10 vs 1.2.9 → positive. Missing or non-numeric parts count as 0.
int compareVersions(String a, String b) {
  List<int> parts(String v) =>
      [for (final p in v.split('+').first.split('.')) int.tryParse(p.trim()) ?? 0];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}

/// The "should this version run at all" check (APP_PLAN M1): force update, then
/// maintenance. Read from Firebase Remote Config. Never blocks the app: if the
/// check fails, the last good values (or "ok") are used.
abstract class AppGate extends ChangeNotifier {
  /// False until the first answer (the splash waits, at most about 1.5 s).
  bool get loaded;
  GateStatus get status;
  String get maintenanceMessage;
  String get storeUrl;

  /// When the config was last fetched, for "last updated" on the maintenance screen.
  DateTime? get fetchedAt;

  Future<void> refresh();
}

/// Keys in Remote Config (see remoteconfig.template.json).
abstract final class GateKeys {
  static const minVersion = 'min_app_version';
  static const maintenance = 'maintenance_mode';
  static const message = 'maintenance_message';
  static const storeUrl = 'store_url';
}

class RemoteConfigGate extends AppGate with WidgetsBindingObserver {
  RemoteConfigGate({FirebaseRemoteConfig? config, Future<String> Function()? version})
      : _rc = config ?? FirebaseRemoteConfig.instance,
        _version = version ?? _installedVersion {
    WidgetsBinding.instance.addObserver(this);
  }

  final FirebaseRemoteConfig _rc;
  final Future<String> Function() _version;
  bool _loaded = false;
  GateStatus _status = GateStatus.ok;
  String _message = '';
  String _url = '';
  DateTime? _fetchedAt;
  bool _busy = false;

  static Future<String> _installedVersion() async => (await PackageInfo.fromPlatform()).version;

  @override
  bool get loaded => _loaded;
  @override
  GateStatus get status => _status;
  @override
  String get maintenanceMessage => _message;
  @override
  String get storeUrl => _url;
  @override
  DateTime? get fetchedAt => _fetchedAt;

  @override
  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      await _rc.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 3),
        minimumFetchInterval: kDebugMode ? Duration.zero : const Duration(minutes: 5),
      ));
      await _rc.setDefaults(const {
        GateKeys.minVersion: '0.0.0',
        GateKeys.maintenance: false,
        GateKeys.message: '',
        GateKeys.storeUrl: '',
      });
      // A slow network must not hold the splash: use what we have after 1.5 s.
      await _rc.fetchAndActivate().timeout(const Duration(milliseconds: 1500));
    } catch (_) {/* offline or slow: keep the last good values */}
    try {
      final installed = await _version();
      final min = _rc.getString(GateKeys.minVersion);
      _message = _rc.getString(GateKeys.message);
      _url = _rc.getString(GateKeys.storeUrl);
      final t = _rc.lastFetchTime;
      _fetchedAt = t.millisecondsSinceEpoch > 0 ? t : null;
      _status = compareVersions(installed, min) < 0
          ? GateStatus.updateRequired
          : _rc.getBool(GateKeys.maintenance)
              ? GateStatus.maintenance
              : GateStatus.ok;
    } catch (_) {
      _status = GateStatus.ok;
    }
    _busy = false;
    _loaded = true;
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _loaded) refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

/// For tests and platforms without Firebase: a fixed answer.
class FakeAppGate extends AppGate {
  FakeAppGate({GateStatus status = GateStatus.ok, this.message = '', this.url = 'https://example.com/store', this.at})
      : _status = status;
  GateStatus _status;
  final String message, url;
  final DateTime? at;
  int refreshes = 0;

  set status(GateStatus s) {
    _status = s;
    notifyListeners();
  }

  @override
  bool get loaded => true;
  @override
  GateStatus get status => _status;
  @override
  String get maintenanceMessage => message;
  @override
  String get storeUrl => url;
  @override
  DateTime? get fetchedAt => at;
  @override
  Future<void> refresh() async {
    refreshes++;
    notifyListeners();
  }
}
