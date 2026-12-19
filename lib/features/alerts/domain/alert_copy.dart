import '../../../core/utils/formatters.dart';
import '../../../shared/models/alerts.dart';

String _price(double? v) {
  if (v == null) return '—';
  return formatInr(v, decimals: v == v.roundToDouble() ? 0 : 2);
}

/// "Price goes above ₹1,900": what an active alert is waiting for.
String alertCondition(PriceAlert a) => switch (a.type) {
      AlertType.priceAbove => 'Price goes above ${_price(a.value)}',
      AlertType.priceBelow => 'Price goes below ${_price(a.value)}',
      AlertType.redFlag => 'Any new red flag',
      AlertType.results => 'Quarterly results are out',
    };

/// "INFY went above ₹1,900": what a fired alert (History) says happened.
String alertFired(PriceAlert a) => switch (a.type) {
      AlertType.priceAbove => '${a.symbol} went above ${_price(a.value)}',
      AlertType.priceBelow => '${a.symbol} went below ${_price(a.value)}',
      AlertType.redFlag => 'New red flag on ${a.symbol}',
      AlertType.results => '${a.symbol} quarterly results are out',
    };

/// Short form for the "Alert set" snackbar.
String alertShort(PriceAlert a) => switch (a.type) {
      AlertType.priceAbove => '${a.symbol} above ${_price(a.value)}',
      AlertType.priceBelow => '${a.symbol} below ${_price(a.value)}',
      AlertType.redFlag => '${a.symbol} new red flags',
      AlertType.results => '${a.symbol} results',
    };

const delayNote = 'Prices are delayed 15 min, so alerts can be up to 15 min late.';
