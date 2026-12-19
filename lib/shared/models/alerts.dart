import 'package:freezed_annotation/freezed_annotation.dart';

part 'alerts.freezed.dart';
part 'alerts.g.dart';

enum AlertType { priceAbove, priceBelow, redFlag, results }

/// One alert saved on the phone. While [firedAt] is null it is an active
/// alert (it can still be switched off); once it fires it lives in History.
@freezed
abstract class PriceAlert with _$PriceAlert {
  const factory PriceAlert({
    required String id,
    required String symbol,
    @Default('') String name,
    required AlertType type,
    /// The price the user typed. Only for [AlertType.priceAbove] / [AlertType.priceBelow].
    double? value,
    @Default(true) bool active,
    required DateTime createdAt,
    DateTime? firedAt,
    /// What happened, in words (e.g. the red flag that appeared). Set when it fires.
    String? firedNote,
  }) = _PriceAlert;
  factory PriceAlert.fromJson(Map<String, dynamic> json) => _$PriceAlertFromJson(json);
}
