import 'package:flutter/foundation.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/alerts.dart';
import '../../../shared/models/metric.dart';
import '../../../shared/models/search.dart';
import '../../../shared/stores/alerts_store.dart';
import '../../company/data/company_repository.dart';
import '../../search/presentation/stock_search_controller.dart';

/// State for the create-alert sheet: which stock, which of the 4 types, the
/// price, and whether it can be saved. [picker] drives the stock search when
/// no stock was fixed (opening the sheet from the Alerts tab).
class CreateAlertController extends ChangeNotifier {
  CreateAlertController({
    required AlertsStore store,
    required CompanyRepository companies,
    required this.picker,
    String? symbol,
    String? name,
  })  : _store = store,
        _companies = companies,
        fixedStock = symbol != null {
    picker.addListener(notifyListeners);
    if (symbol != null) _select(symbol, name ?? '');
  }

  final AlertsStore _store;
  final CompanyRepository _companies;
  final StockSearchController picker;

  /// True when opened from a Company screen: the stock cannot be changed.
  final bool fixedStock;

  String? symbol;
  String name = '';
  AlertType type = AlertType.priceAbove;
  String valueText = '';
  Metric? currentPrice;
  String? formError; // duplicate / limit, shown above the button
  bool _disposed = false;
  int _token = 0;

  bool get isPriceType => type == AlertType.priceAbove || type == AlertType.priceBelow;
  bool get isFull => _store.isFull;

  void choose(SearchResult r) => _select(r.symbol, r.name);

  void chooseSymbol(String s) => _select(s, '');

  /// Back to the stock picker.
  void changeStock() {
    if (fixedStock) return;
    symbol = null;
    name = '';
    currentPrice = null;
    formError = null;
    _token++;
    notifyListeners();
  }

  void setType(AlertType t) {
    type = t;
    formError = null;
    notifyListeners();
  }

  void setValue(String v) {
    valueText = v;
    formError = null;
    notifyListeners();
  }

  void _select(String s, String n) {
    symbol = s.toUpperCase();
    name = n;
    currentPrice = null;
    formError = null;
    notifyListeners();
    _loadPrice(symbol!);
  }

  /// Today's price, only to sanity-check the number the user types.
  Future<void> _loadPrice(String s) async {
    final token = ++_token;
    void apply(Metric price, String companyName) {
      if (_disposed || token != _token) return;
      currentPrice = price;
      if (name.isEmpty) name = companyName;
      notifyListeners();
    }

    try {
      final cached = await _companies.cachedCompany(s);
      if (cached != null) apply(cached.data.quote.price, cached.data.name);
      final fresh = await _companies.company(s);
      apply(fresh.data.quote.price, fresh.data.name);
    } catch (_) {/* no price to compare with: the number is accepted as typed */}
  }

  double? get value {
    final t = valueText.replaceAll(',', '').trim();
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  /// Shown under the price field. Null until there is something to say.
  String? get valueError {
    if (!isPriceType || valueText.trim().isEmpty) return null;
    final v = value;
    if (v == null || v <= 0) return 'Enter a price above 0.';
    final now = currentPrice?.value;
    if (now == null) return null;
    final today = formatInr(now);
    if (type == AlertType.priceAbove && v <= now) {
      return "Today's price is $today, so this would fire right away. Enter a higher price.";
    }
    if (type == AlertType.priceBelow && v >= now) {
      return "Today's price is $today, so this would fire right away. Enter a lower price.";
    }
    return null;
  }

  bool get canCreate {
    if (symbol == null || isFull) return false;
    if (!isPriceType) return true;
    return value != null && valueError == null;
  }

  /// Returns the saved alert, or null with [formError] set.
  PriceAlert? submit() {
    if (!canCreate) return null;
    final before = _store.active.map((a) => a.id).toSet();
    final r = _store.create(
      symbol: symbol!,
      name: name,
      type: type,
      value: isPriceType ? value : null,
    );
    switch (r) {
      case CreateAlertResult.created:
        return _store.active.firstWhere((a) => !before.contains(a.id));
      case CreateAlertResult.duplicate:
        formError = 'You already have this alert.';
      case CreateAlertResult.limitReached:
        formError = 'You have ${AlertsStore.maxActive} alerts, the most we allow. Delete one to add another.';
    }
    notifyListeners();
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    picker.removeListener(notifyListeners);
    picker.dispose();
    super.dispose();
  }
}
