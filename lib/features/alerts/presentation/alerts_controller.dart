import 'package:flutter/foundation.dart';
import '../../../shared/stores/alerts_store.dart';

enum AlertsTab { active, history }

/// State for the Alerts tab. The alerts themselves live in [AlertsStore];
/// this only knows which segment is open and marks History as seen.
class AlertsController extends ChangeNotifier {
  AlertsController(this._store) {
    _store.addListener(_onStore);
  }
  final AlertsStore _store;

  AlertsTab tab = AlertsTab.active;

  void setTab(AlertsTab t) {
    if (t == tab) return;
    tab = t;
    if (t == AlertsTab.history) _store.markHistorySeen();
    notifyListeners();
  }

  // An alert that fires while History is open is seen the moment it appears.
  void _onStore() {
    if (tab == AlertsTab.history && _store.unread > 0) _store.markHistorySeen();
  }

  @override
  void dispose() {
    _store.removeListener(_onStore);
    super.dispose();
  }
}
