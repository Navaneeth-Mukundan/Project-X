// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'company.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Quote {

 Metric get price; Metric get change; Metric get changePct; int get delayMinutes;
/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuoteCopyWith<Quote> get copyWith => _$QuoteCopyWithImpl<Quote>(this as Quote, _$identity);

  /// Serializes this Quote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Quote&&(identical(other.price, price) || other.price == price)&&(identical(other.change, change) || other.change == change)&&(identical(other.changePct, changePct) || other.changePct == changePct)&&(identical(other.delayMinutes, delayMinutes) || other.delayMinutes == delayMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,price,change,changePct,delayMinutes);

@override
String toString() {
  return 'Quote(price: $price, change: $change, changePct: $changePct, delayMinutes: $delayMinutes)';
}


}

/// @nodoc
abstract mixin class $QuoteCopyWith<$Res>  {
  factory $QuoteCopyWith(Quote value, $Res Function(Quote) _then) = _$QuoteCopyWithImpl;
@useResult
$Res call({
 Metric price, Metric change, Metric changePct, int delayMinutes
});


$MetricCopyWith<$Res> get price;$MetricCopyWith<$Res> get change;$MetricCopyWith<$Res> get changePct;

}
/// @nodoc
class _$QuoteCopyWithImpl<$Res>
    implements $QuoteCopyWith<$Res> {
  _$QuoteCopyWithImpl(this._self, this._then);

  final Quote _self;
  final $Res Function(Quote) _then;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? price = null,Object? change = null,Object? changePct = null,Object? delayMinutes = null,}) {
  return _then(_self.copyWith(
price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Metric,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Metric,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as Metric,delayMinutes: null == delayMinutes ? _self.delayMinutes : delayMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get price {
  
  return $MetricCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get change {
  
  return $MetricCopyWith<$Res>(_self.change, (value) {
    return _then(_self.copyWith(change: value));
  });
}/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get changePct {
  
  return $MetricCopyWith<$Res>(_self.changePct, (value) {
    return _then(_self.copyWith(changePct: value));
  });
}
}


/// Adds pattern-matching-related methods to [Quote].
extension QuotePatterns on Quote {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Quote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Quote value)  $default,){
final _that = this;
switch (_that) {
case _Quote():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Quote value)?  $default,){
final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Metric price,  Metric change,  Metric changePct,  int delayMinutes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that.price,_that.change,_that.changePct,_that.delayMinutes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Metric price,  Metric change,  Metric changePct,  int delayMinutes)  $default,) {final _that = this;
switch (_that) {
case _Quote():
return $default(_that.price,_that.change,_that.changePct,_that.delayMinutes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Metric price,  Metric change,  Metric changePct,  int delayMinutes)?  $default,) {final _that = this;
switch (_that) {
case _Quote() when $default != null:
return $default(_that.price,_that.change,_that.changePct,_that.delayMinutes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Quote implements Quote {
  const _Quote({required this.price, required this.change, required this.changePct, this.delayMinutes = 15});
  factory _Quote.fromJson(Map<String, dynamic> json) => _$QuoteFromJson(json);

@override final  Metric price;
@override final  Metric change;
@override final  Metric changePct;
@override@JsonKey() final  int delayMinutes;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuoteCopyWith<_Quote> get copyWith => __$QuoteCopyWithImpl<_Quote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Quote&&(identical(other.price, price) || other.price == price)&&(identical(other.change, change) || other.change == change)&&(identical(other.changePct, changePct) || other.changePct == changePct)&&(identical(other.delayMinutes, delayMinutes) || other.delayMinutes == delayMinutes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,price,change,changePct,delayMinutes);

@override
String toString() {
  return 'Quote(price: $price, change: $change, changePct: $changePct, delayMinutes: $delayMinutes)';
}


}

/// @nodoc
abstract mixin class _$QuoteCopyWith<$Res> implements $QuoteCopyWith<$Res> {
  factory _$QuoteCopyWith(_Quote value, $Res Function(_Quote) _then) = __$QuoteCopyWithImpl;
@override @useResult
$Res call({
 Metric price, Metric change, Metric changePct, int delayMinutes
});


@override $MetricCopyWith<$Res> get price;@override $MetricCopyWith<$Res> get change;@override $MetricCopyWith<$Res> get changePct;

}
/// @nodoc
class __$QuoteCopyWithImpl<$Res>
    implements _$QuoteCopyWith<$Res> {
  __$QuoteCopyWithImpl(this._self, this._then);

  final _Quote _self;
  final $Res Function(_Quote) _then;

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? price = null,Object? change = null,Object? changePct = null,Object? delayMinutes = null,}) {
  return _then(_Quote(
price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Metric,change: null == change ? _self.change : change // ignore: cast_nullable_to_non_nullable
as Metric,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as Metric,delayMinutes: null == delayMinutes ? _self.delayMinutes : delayMinutes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get price {
  
  return $MetricCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get change {
  
  return $MetricCopyWith<$Res>(_self.change, (value) {
    return _then(_self.copyWith(change: value));
  });
}/// Create a copy of Quote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get changePct {
  
  return $MetricCopyWith<$Res>(_self.changePct, (value) {
    return _then(_self.copyWith(changePct: value));
  });
}
}


/// @nodoc
mixin _$WhyMoved {

 String get say; String get source; DateTime get asOf; String? get link;
/// Create a copy of WhyMoved
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WhyMovedCopyWith<WhyMoved> get copyWith => _$WhyMovedCopyWithImpl<WhyMoved>(this as WhyMoved, _$identity);

  /// Serializes this WhyMoved to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WhyMoved&&(identical(other.say, say) || other.say == say)&&(identical(other.source, source) || other.source == source)&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.link, link) || other.link == link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,say,source,asOf,link);

@override
String toString() {
  return 'WhyMoved(say: $say, source: $source, asOf: $asOf, link: $link)';
}


}

/// @nodoc
abstract mixin class $WhyMovedCopyWith<$Res>  {
  factory $WhyMovedCopyWith(WhyMoved value, $Res Function(WhyMoved) _then) = _$WhyMovedCopyWithImpl;
@useResult
$Res call({
 String say, String source, DateTime asOf, String? link
});




}
/// @nodoc
class _$WhyMovedCopyWithImpl<$Res>
    implements $WhyMovedCopyWith<$Res> {
  _$WhyMovedCopyWithImpl(this._self, this._then);

  final WhyMoved _self;
  final $Res Function(WhyMoved) _then;

/// Create a copy of WhyMoved
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? say = null,Object? source = null,Object? asOf = null,Object? link = freezed,}) {
  return _then(_self.copyWith(
say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WhyMoved].
extension WhyMovedPatterns on WhyMoved {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WhyMoved value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WhyMoved() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WhyMoved value)  $default,){
final _that = this;
switch (_that) {
case _WhyMoved():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WhyMoved value)?  $default,){
final _that = this;
switch (_that) {
case _WhyMoved() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String say,  String source,  DateTime asOf,  String? link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WhyMoved() when $default != null:
return $default(_that.say,_that.source,_that.asOf,_that.link);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String say,  String source,  DateTime asOf,  String? link)  $default,) {final _that = this;
switch (_that) {
case _WhyMoved():
return $default(_that.say,_that.source,_that.asOf,_that.link);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String say,  String source,  DateTime asOf,  String? link)?  $default,) {final _that = this;
switch (_that) {
case _WhyMoved() when $default != null:
return $default(_that.say,_that.source,_that.asOf,_that.link);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WhyMoved implements WhyMoved {
  const _WhyMoved({required this.say, this.source = '', required this.asOf, this.link});
  factory _WhyMoved.fromJson(Map<String, dynamic> json) => _$WhyMovedFromJson(json);

@override final  String say;
@override@JsonKey() final  String source;
@override final  DateTime asOf;
@override final  String? link;

/// Create a copy of WhyMoved
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WhyMovedCopyWith<_WhyMoved> get copyWith => __$WhyMovedCopyWithImpl<_WhyMoved>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WhyMovedToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WhyMoved&&(identical(other.say, say) || other.say == say)&&(identical(other.source, source) || other.source == source)&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.link, link) || other.link == link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,say,source,asOf,link);

@override
String toString() {
  return 'WhyMoved(say: $say, source: $source, asOf: $asOf, link: $link)';
}


}

/// @nodoc
abstract mixin class _$WhyMovedCopyWith<$Res> implements $WhyMovedCopyWith<$Res> {
  factory _$WhyMovedCopyWith(_WhyMoved value, $Res Function(_WhyMoved) _then) = __$WhyMovedCopyWithImpl;
@override @useResult
$Res call({
 String say, String source, DateTime asOf, String? link
});




}
/// @nodoc
class __$WhyMovedCopyWithImpl<$Res>
    implements _$WhyMovedCopyWith<$Res> {
  __$WhyMovedCopyWithImpl(this._self, this._then);

  final _WhyMoved _self;
  final $Res Function(_WhyMoved) _then;

/// Create a copy of WhyMoved
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? say = null,Object? source = null,Object? asOf = null,Object? link = freezed,}) {
  return _then(_WhyMoved(
say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

HealthCard _$HealthCardFromJson(
  Map<String, dynamic> json
) {
        switch (json['key']) {
                  case 'profit':
          return ProfitCard.fromJson(
            json
          );
                case 'debt':
          return DebtCard.fromJson(
            json
          );
                case 'valuation':
          return ValuationCard.fromJson(
            json
          );
                case 'dividends':
          return DividendsCard.fromJson(
            json
          );
        
          default:
            return UnknownCard.fromJson(
  json
);
        }
      
}

/// @nodoc
mixin _$HealthCard {

@JsonKey(name: 'key', includeToJson: false) String get id; String get title;@StatusConverter() Status get status; String get say; Metric get metric;
/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HealthCardCopyWith<HealthCard> get copyWith => _$HealthCardCopyWithImpl<HealthCard>(this as HealthCard, _$identity);

  /// Serializes this HealthCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HealthCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.say, say) || other.say == say)&&(identical(other.metric, metric) || other.metric == metric));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,status,say,metric);

@override
String toString() {
  return 'HealthCard(id: $id, title: $title, status: $status, say: $say, metric: $metric)';
}


}

/// @nodoc
abstract mixin class $HealthCardCopyWith<$Res>  {
  factory $HealthCardCopyWith(HealthCard value, $Res Function(HealthCard) _then) = _$HealthCardCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'key', includeToJson: false) String id, String title,@StatusConverter() Status status, String say, Metric metric
});


$MetricCopyWith<$Res> get metric;

}
/// @nodoc
class _$HealthCardCopyWithImpl<$Res>
    implements $HealthCardCopyWith<$Res> {
  _$HealthCardCopyWithImpl(this._self, this._then);

  final HealthCard _self;
  final $Res Function(HealthCard) _then;

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? status = null,Object? say = null,Object? metric = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as Metric,
  ));
}
/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get metric {
  
  return $MetricCopyWith<$Res>(_self.metric, (value) {
    return _then(_self.copyWith(metric: value));
  });
}
}


/// Adds pattern-matching-related methods to [HealthCard].
extension HealthCardPatterns on HealthCard {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ProfitCard value)?  profit,TResult Function( DebtCard value)?  debt,TResult Function( ValuationCard value)?  valuation,TResult Function( DividendsCard value)?  dividends,TResult Function( UnknownCard value)?  unknown,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ProfitCard() when profit != null:
return profit(_that);case DebtCard() when debt != null:
return debt(_that);case ValuationCard() when valuation != null:
return valuation(_that);case DividendsCard() when dividends != null:
return dividends(_that);case UnknownCard() when unknown != null:
return unknown(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ProfitCard value)  profit,required TResult Function( DebtCard value)  debt,required TResult Function( ValuationCard value)  valuation,required TResult Function( DividendsCard value)  dividends,required TResult Function( UnknownCard value)  unknown,}){
final _that = this;
switch (_that) {
case ProfitCard():
return profit(_that);case DebtCard():
return debt(_that);case ValuationCard():
return valuation(_that);case DividendsCard():
return dividends(_that);case UnknownCard():
return unknown(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ProfitCard value)?  profit,TResult? Function( DebtCard value)?  debt,TResult? Function( ValuationCard value)?  valuation,TResult? Function( DividendsCard value)?  dividends,TResult? Function( UnknownCard value)?  unknown,}){
final _that = this;
switch (_that) {
case ProfitCard() when profit != null:
return profit(_that);case DebtCard() when debt != null:
return debt(_that);case ValuationCard() when valuation != null:
return valuation(_that);case DividendsCard() when dividends != null:
return dividends(_that);case UnknownCard() when unknown != null:
return unknown(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  List<double> spark)?  profit,TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  double gauge)?  debt,TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  double gauge,  double? peerMark)?  valuation,TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  List<bool> streak)?  dividends,TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric)?  unknown,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ProfitCard() when profit != null:
return profit(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.spark);case DebtCard() when debt != null:
return debt(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.gauge);case ValuationCard() when valuation != null:
return valuation(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.gauge,_that.peerMark);case DividendsCard() when dividends != null:
return dividends(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.streak);case UnknownCard() when unknown != null:
return unknown(_that.id,_that.title,_that.status,_that.say,_that.metric);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  List<double> spark)  profit,required TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  double gauge)  debt,required TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  double gauge,  double? peerMark)  valuation,required TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  List<bool> streak)  dividends,required TResult Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric)  unknown,}) {final _that = this;
switch (_that) {
case ProfitCard():
return profit(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.spark);case DebtCard():
return debt(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.gauge);case ValuationCard():
return valuation(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.gauge,_that.peerMark);case DividendsCard():
return dividends(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.streak);case UnknownCard():
return unknown(_that.id,_that.title,_that.status,_that.say,_that.metric);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  List<double> spark)?  profit,TResult? Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  double gauge)?  debt,TResult? Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  double gauge,  double? peerMark)?  valuation,TResult? Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric,  List<bool> streak)?  dividends,TResult? Function(@JsonKey(name: 'key', includeToJson: false)  String id,  String title, @StatusConverter()  Status status,  String say,  Metric metric)?  unknown,}) {final _that = this;
switch (_that) {
case ProfitCard() when profit != null:
return profit(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.spark);case DebtCard() when debt != null:
return debt(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.gauge);case ValuationCard() when valuation != null:
return valuation(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.gauge,_that.peerMark);case DividendsCard() when dividends != null:
return dividends(_that.id,_that.title,_that.status,_that.say,_that.metric,_that.streak);case UnknownCard() when unknown != null:
return unknown(_that.id,_that.title,_that.status,_that.say,_that.metric);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class ProfitCard implements HealthCard {
  const ProfitCard({@JsonKey(name: 'key', includeToJson: false) required this.id, required this.title, @StatusConverter() required this.status, required this.say, required this.metric, final  List<double> spark = const [], final  String? $type}): _spark = spark,$type = $type ?? 'profit';
  factory ProfitCard.fromJson(Map<String, dynamic> json) => _$ProfitCardFromJson(json);

@override@JsonKey(name: 'key', includeToJson: false) final  String id;
@override final  String title;
@override@StatusConverter() final  Status status;
@override final  String say;
@override final  Metric metric;
 final  List<double> _spark;
@JsonKey() List<double> get spark {
  if (_spark is EqualUnmodifiableListView) return _spark;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_spark);
}


@JsonKey(name: 'key')
final String $type;


/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfitCardCopyWith<ProfitCard> get copyWith => _$ProfitCardCopyWithImpl<ProfitCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfitCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfitCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.say, say) || other.say == say)&&(identical(other.metric, metric) || other.metric == metric)&&const DeepCollectionEquality().equals(other._spark, _spark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,status,say,metric,const DeepCollectionEquality().hash(_spark));

@override
String toString() {
  return 'HealthCard.profit(id: $id, title: $title, status: $status, say: $say, metric: $metric, spark: $spark)';
}


}

/// @nodoc
abstract mixin class $ProfitCardCopyWith<$Res> implements $HealthCardCopyWith<$Res> {
  factory $ProfitCardCopyWith(ProfitCard value, $Res Function(ProfitCard) _then) = _$ProfitCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'key', includeToJson: false) String id, String title,@StatusConverter() Status status, String say, Metric metric, List<double> spark
});


@override $MetricCopyWith<$Res> get metric;

}
/// @nodoc
class _$ProfitCardCopyWithImpl<$Res>
    implements $ProfitCardCopyWith<$Res> {
  _$ProfitCardCopyWithImpl(this._self, this._then);

  final ProfitCard _self;
  final $Res Function(ProfitCard) _then;

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? say = null,Object? metric = null,Object? spark = null,}) {
  return _then(ProfitCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as Metric,spark: null == spark ? _self._spark : spark // ignore: cast_nullable_to_non_nullable
as List<double>,
  ));
}

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get metric {
  
  return $MetricCopyWith<$Res>(_self.metric, (value) {
    return _then(_self.copyWith(metric: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class DebtCard implements HealthCard {
  const DebtCard({@JsonKey(name: 'key', includeToJson: false) required this.id, required this.title, @StatusConverter() required this.status, required this.say, required this.metric, this.gauge = 0, final  String? $type}): $type = $type ?? 'debt';
  factory DebtCard.fromJson(Map<String, dynamic> json) => _$DebtCardFromJson(json);

@override@JsonKey(name: 'key', includeToJson: false) final  String id;
@override final  String title;
@override@StatusConverter() final  Status status;
@override final  String say;
@override final  Metric metric;
@JsonKey() final  double gauge;

@JsonKey(name: 'key')
final String $type;


/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtCardCopyWith<DebtCard> get copyWith => _$DebtCardCopyWithImpl<DebtCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DebtCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.say, say) || other.say == say)&&(identical(other.metric, metric) || other.metric == metric)&&(identical(other.gauge, gauge) || other.gauge == gauge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,status,say,metric,gauge);

@override
String toString() {
  return 'HealthCard.debt(id: $id, title: $title, status: $status, say: $say, metric: $metric, gauge: $gauge)';
}


}

/// @nodoc
abstract mixin class $DebtCardCopyWith<$Res> implements $HealthCardCopyWith<$Res> {
  factory $DebtCardCopyWith(DebtCard value, $Res Function(DebtCard) _then) = _$DebtCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'key', includeToJson: false) String id, String title,@StatusConverter() Status status, String say, Metric metric, double gauge
});


@override $MetricCopyWith<$Res> get metric;

}
/// @nodoc
class _$DebtCardCopyWithImpl<$Res>
    implements $DebtCardCopyWith<$Res> {
  _$DebtCardCopyWithImpl(this._self, this._then);

  final DebtCard _self;
  final $Res Function(DebtCard) _then;

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? say = null,Object? metric = null,Object? gauge = null,}) {
  return _then(DebtCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as Metric,gauge: null == gauge ? _self.gauge : gauge // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get metric {
  
  return $MetricCopyWith<$Res>(_self.metric, (value) {
    return _then(_self.copyWith(metric: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ValuationCard implements HealthCard {
  const ValuationCard({@JsonKey(name: 'key', includeToJson: false) required this.id, required this.title, @StatusConverter() required this.status, required this.say, required this.metric, this.gauge = 0, this.peerMark, final  String? $type}): $type = $type ?? 'valuation';
  factory ValuationCard.fromJson(Map<String, dynamic> json) => _$ValuationCardFromJson(json);

@override@JsonKey(name: 'key', includeToJson: false) final  String id;
@override final  String title;
@override@StatusConverter() final  Status status;
@override final  String say;
@override final  Metric metric;
@JsonKey() final  double gauge;
 final  double? peerMark;

@JsonKey(name: 'key')
final String $type;


/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValuationCardCopyWith<ValuationCard> get copyWith => _$ValuationCardCopyWithImpl<ValuationCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ValuationCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ValuationCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.say, say) || other.say == say)&&(identical(other.metric, metric) || other.metric == metric)&&(identical(other.gauge, gauge) || other.gauge == gauge)&&(identical(other.peerMark, peerMark) || other.peerMark == peerMark));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,status,say,metric,gauge,peerMark);

@override
String toString() {
  return 'HealthCard.valuation(id: $id, title: $title, status: $status, say: $say, metric: $metric, gauge: $gauge, peerMark: $peerMark)';
}


}

/// @nodoc
abstract mixin class $ValuationCardCopyWith<$Res> implements $HealthCardCopyWith<$Res> {
  factory $ValuationCardCopyWith(ValuationCard value, $Res Function(ValuationCard) _then) = _$ValuationCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'key', includeToJson: false) String id, String title,@StatusConverter() Status status, String say, Metric metric, double gauge, double? peerMark
});


@override $MetricCopyWith<$Res> get metric;

}
/// @nodoc
class _$ValuationCardCopyWithImpl<$Res>
    implements $ValuationCardCopyWith<$Res> {
  _$ValuationCardCopyWithImpl(this._self, this._then);

  final ValuationCard _self;
  final $Res Function(ValuationCard) _then;

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? say = null,Object? metric = null,Object? gauge = null,Object? peerMark = freezed,}) {
  return _then(ValuationCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as Metric,gauge: null == gauge ? _self.gauge : gauge // ignore: cast_nullable_to_non_nullable
as double,peerMark: freezed == peerMark ? _self.peerMark : peerMark // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get metric {
  
  return $MetricCopyWith<$Res>(_self.metric, (value) {
    return _then(_self.copyWith(metric: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class DividendsCard implements HealthCard {
  const DividendsCard({@JsonKey(name: 'key', includeToJson: false) required this.id, required this.title, @StatusConverter() required this.status, required this.say, required this.metric, final  List<bool> streak = const [], final  String? $type}): _streak = streak,$type = $type ?? 'dividends';
  factory DividendsCard.fromJson(Map<String, dynamic> json) => _$DividendsCardFromJson(json);

@override@JsonKey(name: 'key', includeToJson: false) final  String id;
@override final  String title;
@override@StatusConverter() final  Status status;
@override final  String say;
@override final  Metric metric;
 final  List<bool> _streak;
@JsonKey() List<bool> get streak {
  if (_streak is EqualUnmodifiableListView) return _streak;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_streak);
}


@JsonKey(name: 'key')
final String $type;


/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DividendsCardCopyWith<DividendsCard> get copyWith => _$DividendsCardCopyWithImpl<DividendsCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DividendsCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DividendsCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.say, say) || other.say == say)&&(identical(other.metric, metric) || other.metric == metric)&&const DeepCollectionEquality().equals(other._streak, _streak));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,status,say,metric,const DeepCollectionEquality().hash(_streak));

@override
String toString() {
  return 'HealthCard.dividends(id: $id, title: $title, status: $status, say: $say, metric: $metric, streak: $streak)';
}


}

/// @nodoc
abstract mixin class $DividendsCardCopyWith<$Res> implements $HealthCardCopyWith<$Res> {
  factory $DividendsCardCopyWith(DividendsCard value, $Res Function(DividendsCard) _then) = _$DividendsCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'key', includeToJson: false) String id, String title,@StatusConverter() Status status, String say, Metric metric, List<bool> streak
});


@override $MetricCopyWith<$Res> get metric;

}
/// @nodoc
class _$DividendsCardCopyWithImpl<$Res>
    implements $DividendsCardCopyWith<$Res> {
  _$DividendsCardCopyWithImpl(this._self, this._then);

  final DividendsCard _self;
  final $Res Function(DividendsCard) _then;

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? say = null,Object? metric = null,Object? streak = null,}) {
  return _then(DividendsCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as Metric,streak: null == streak ? _self._streak : streak // ignore: cast_nullable_to_non_nullable
as List<bool>,
  ));
}

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get metric {
  
  return $MetricCopyWith<$Res>(_self.metric, (value) {
    return _then(_self.copyWith(metric: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class UnknownCard implements HealthCard {
  const UnknownCard({@JsonKey(name: 'key', includeToJson: false) required this.id, required this.title, @StatusConverter() required this.status, required this.say, required this.metric, final  String? $type}): $type = $type ?? 'unknown';
  factory UnknownCard.fromJson(Map<String, dynamic> json) => _$UnknownCardFromJson(json);

@override@JsonKey(name: 'key', includeToJson: false) final  String id;
@override final  String title;
@override@StatusConverter() final  Status status;
@override final  String say;
@override final  Metric metric;

@JsonKey(name: 'key')
final String $type;


/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnknownCardCopyWith<UnknownCard> get copyWith => _$UnknownCardCopyWithImpl<UnknownCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UnknownCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UnknownCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.say, say) || other.say == say)&&(identical(other.metric, metric) || other.metric == metric));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,status,say,metric);

@override
String toString() {
  return 'HealthCard.unknown(id: $id, title: $title, status: $status, say: $say, metric: $metric)';
}


}

/// @nodoc
abstract mixin class $UnknownCardCopyWith<$Res> implements $HealthCardCopyWith<$Res> {
  factory $UnknownCardCopyWith(UnknownCard value, $Res Function(UnknownCard) _then) = _$UnknownCardCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'key', includeToJson: false) String id, String title,@StatusConverter() Status status, String say, Metric metric
});


@override $MetricCopyWith<$Res> get metric;

}
/// @nodoc
class _$UnknownCardCopyWithImpl<$Res>
    implements $UnknownCardCopyWith<$Res> {
  _$UnknownCardCopyWithImpl(this._self, this._then);

  final UnknownCard _self;
  final $Res Function(UnknownCard) _then;

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? status = null,Object? say = null,Object? metric = null,}) {
  return _then(UnknownCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,metric: null == metric ? _self.metric : metric // ignore: cast_nullable_to_non_nullable
as Metric,
  ));
}

/// Create a copy of HealthCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get metric {
  
  return $MetricCopyWith<$Res>(_self.metric, (value) {
    return _then(_self.copyWith(metric: value));
  });
}
}


/// @nodoc
mixin _$RedFlag {

 String get key; String get title;@StatusConverter() Status get status; String get display;
/// Create a copy of RedFlag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedFlagCopyWith<RedFlag> get copyWith => _$RedFlagCopyWithImpl<RedFlag>(this as RedFlag, _$identity);

  /// Serializes this RedFlag to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedFlag&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.display, display) || other.display == display));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,title,status,display);

@override
String toString() {
  return 'RedFlag(key: $key, title: $title, status: $status, display: $display)';
}


}

/// @nodoc
abstract mixin class $RedFlagCopyWith<$Res>  {
  factory $RedFlagCopyWith(RedFlag value, $Res Function(RedFlag) _then) = _$RedFlagCopyWithImpl;
@useResult
$Res call({
 String key, String title,@StatusConverter() Status status, String display
});




}
/// @nodoc
class _$RedFlagCopyWithImpl<$Res>
    implements $RedFlagCopyWith<$Res> {
  _$RedFlagCopyWithImpl(this._self, this._then);

  final RedFlag _self;
  final $Res Function(RedFlag) _then;

/// Create a copy of RedFlag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? title = null,Object? status = null,Object? display = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,display: null == display ? _self.display : display // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [RedFlag].
extension RedFlagPatterns on RedFlag {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedFlag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedFlag() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedFlag value)  $default,){
final _that = this;
switch (_that) {
case _RedFlag():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedFlag value)?  $default,){
final _that = this;
switch (_that) {
case _RedFlag() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String title, @StatusConverter()  Status status,  String display)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedFlag() when $default != null:
return $default(_that.key,_that.title,_that.status,_that.display);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String title, @StatusConverter()  Status status,  String display)  $default,) {final _that = this;
switch (_that) {
case _RedFlag():
return $default(_that.key,_that.title,_that.status,_that.display);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String title, @StatusConverter()  Status status,  String display)?  $default,) {final _that = this;
switch (_that) {
case _RedFlag() when $default != null:
return $default(_that.key,_that.title,_that.status,_that.display);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RedFlag implements RedFlag {
  const _RedFlag({required this.key, required this.title, @StatusConverter() required this.status, this.display = '—'});
  factory _RedFlag.fromJson(Map<String, dynamic> json) => _$RedFlagFromJson(json);

@override final  String key;
@override final  String title;
@override@StatusConverter() final  Status status;
@override@JsonKey() final  String display;

/// Create a copy of RedFlag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedFlagCopyWith<_RedFlag> get copyWith => __$RedFlagCopyWithImpl<_RedFlag>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RedFlagToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedFlag&&(identical(other.key, key) || other.key == key)&&(identical(other.title, title) || other.title == title)&&(identical(other.status, status) || other.status == status)&&(identical(other.display, display) || other.display == display));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,title,status,display);

@override
String toString() {
  return 'RedFlag(key: $key, title: $title, status: $status, display: $display)';
}


}

/// @nodoc
abstract mixin class _$RedFlagCopyWith<$Res> implements $RedFlagCopyWith<$Res> {
  factory _$RedFlagCopyWith(_RedFlag value, $Res Function(_RedFlag) _then) = __$RedFlagCopyWithImpl;
@override @useResult
$Res call({
 String key, String title,@StatusConverter() Status status, String display
});




}
/// @nodoc
class __$RedFlagCopyWithImpl<$Res>
    implements _$RedFlagCopyWith<$Res> {
  __$RedFlagCopyWithImpl(this._self, this._then);

  final _RedFlag _self;
  final $Res Function(_RedFlag) _then;

/// Create a copy of RedFlag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? title = null,Object? status = null,Object? display = null,}) {
  return _then(_RedFlag(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as Status,display: null == display ? _self.display : display // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$RedFlags {

 String get summary; List<RedFlag> get items;
/// Create a copy of RedFlags
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RedFlagsCopyWith<RedFlags> get copyWith => _$RedFlagsCopyWithImpl<RedFlags>(this as RedFlags, _$identity);

  /// Serializes this RedFlags to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RedFlags&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'RedFlags(summary: $summary, items: $items)';
}


}

/// @nodoc
abstract mixin class $RedFlagsCopyWith<$Res>  {
  factory $RedFlagsCopyWith(RedFlags value, $Res Function(RedFlags) _then) = _$RedFlagsCopyWithImpl;
@useResult
$Res call({
 String summary, List<RedFlag> items
});




}
/// @nodoc
class _$RedFlagsCopyWithImpl<$Res>
    implements $RedFlagsCopyWith<$Res> {
  _$RedFlagsCopyWithImpl(this._self, this._then);

  final RedFlags _self;
  final $Res Function(RedFlags) _then;

/// Create a copy of RedFlags
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? summary = null,Object? items = null,}) {
  return _then(_self.copyWith(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<RedFlag>,
  ));
}

}


/// Adds pattern-matching-related methods to [RedFlags].
extension RedFlagsPatterns on RedFlags {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RedFlags value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RedFlags() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RedFlags value)  $default,){
final _that = this;
switch (_that) {
case _RedFlags():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RedFlags value)?  $default,){
final _that = this;
switch (_that) {
case _RedFlags() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String summary,  List<RedFlag> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RedFlags() when $default != null:
return $default(_that.summary,_that.items);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String summary,  List<RedFlag> items)  $default,) {final _that = this;
switch (_that) {
case _RedFlags():
return $default(_that.summary,_that.items);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String summary,  List<RedFlag> items)?  $default,) {final _that = this;
switch (_that) {
case _RedFlags() when $default != null:
return $default(_that.summary,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RedFlags implements RedFlags {
  const _RedFlags({this.summary = '', final  List<RedFlag> items = const []}): _items = items;
  factory _RedFlags.fromJson(Map<String, dynamic> json) => _$RedFlagsFromJson(json);

@override@JsonKey() final  String summary;
 final  List<RedFlag> _items;
@override@JsonKey() List<RedFlag> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of RedFlags
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RedFlagsCopyWith<_RedFlags> get copyWith => __$RedFlagsCopyWithImpl<_RedFlags>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RedFlagsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RedFlags&&(identical(other.summary, summary) || other.summary == summary)&&const DeepCollectionEquality().equals(other._items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,summary,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'RedFlags(summary: $summary, items: $items)';
}


}

/// @nodoc
abstract mixin class _$RedFlagsCopyWith<$Res> implements $RedFlagsCopyWith<$Res> {
  factory _$RedFlagsCopyWith(_RedFlags value, $Res Function(_RedFlags) _then) = __$RedFlagsCopyWithImpl;
@override @useResult
$Res call({
 String summary, List<RedFlag> items
});




}
/// @nodoc
class __$RedFlagsCopyWithImpl<$Res>
    implements _$RedFlagsCopyWith<$Res> {
  __$RedFlagsCopyWithImpl(this._self, this._then);

  final _RedFlags _self;
  final $Res Function(_RedFlags) _then;

/// Create a copy of RedFlags
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? summary = null,Object? items = null,}) {
  return _then(_RedFlags(
summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<RedFlag>,
  ));
}


}


/// @nodoc
mixin _$RevenueSlice {

 String get label; double get pct;
/// Create a copy of RevenueSlice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RevenueSliceCopyWith<RevenueSlice> get copyWith => _$RevenueSliceCopyWithImpl<RevenueSlice>(this as RevenueSlice, _$identity);

  /// Serializes this RevenueSlice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RevenueSlice&&(identical(other.label, label) || other.label == label)&&(identical(other.pct, pct) || other.pct == pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,pct);

@override
String toString() {
  return 'RevenueSlice(label: $label, pct: $pct)';
}


}

/// @nodoc
abstract mixin class $RevenueSliceCopyWith<$Res>  {
  factory $RevenueSliceCopyWith(RevenueSlice value, $Res Function(RevenueSlice) _then) = _$RevenueSliceCopyWithImpl;
@useResult
$Res call({
 String label, double pct
});




}
/// @nodoc
class _$RevenueSliceCopyWithImpl<$Res>
    implements $RevenueSliceCopyWith<$Res> {
  _$RevenueSliceCopyWithImpl(this._self, this._then);

  final RevenueSlice _self;
  final $Res Function(RevenueSlice) _then;

/// Create a copy of RevenueSlice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? pct = null,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,pct: null == pct ? _self.pct : pct // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RevenueSlice].
extension RevenueSlicePatterns on RevenueSlice {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RevenueSlice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RevenueSlice() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RevenueSlice value)  $default,){
final _that = this;
switch (_that) {
case _RevenueSlice():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RevenueSlice value)?  $default,){
final _that = this;
switch (_that) {
case _RevenueSlice() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label,  double pct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RevenueSlice() when $default != null:
return $default(_that.label,_that.pct);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label,  double pct)  $default,) {final _that = this;
switch (_that) {
case _RevenueSlice():
return $default(_that.label,_that.pct);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label,  double pct)?  $default,) {final _that = this;
switch (_that) {
case _RevenueSlice() when $default != null:
return $default(_that.label,_that.pct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RevenueSlice implements RevenueSlice {
  const _RevenueSlice({required this.label, required this.pct});
  factory _RevenueSlice.fromJson(Map<String, dynamic> json) => _$RevenueSliceFromJson(json);

@override final  String label;
@override final  double pct;

/// Create a copy of RevenueSlice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RevenueSliceCopyWith<_RevenueSlice> get copyWith => __$RevenueSliceCopyWithImpl<_RevenueSlice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RevenueSliceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RevenueSlice&&(identical(other.label, label) || other.label == label)&&(identical(other.pct, pct) || other.pct == pct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,pct);

@override
String toString() {
  return 'RevenueSlice(label: $label, pct: $pct)';
}


}

/// @nodoc
abstract mixin class _$RevenueSliceCopyWith<$Res> implements $RevenueSliceCopyWith<$Res> {
  factory _$RevenueSliceCopyWith(_RevenueSlice value, $Res Function(_RevenueSlice) _then) = __$RevenueSliceCopyWithImpl;
@override @useResult
$Res call({
 String label, double pct
});




}
/// @nodoc
class __$RevenueSliceCopyWithImpl<$Res>
    implements _$RevenueSliceCopyWith<$Res> {
  __$RevenueSliceCopyWithImpl(this._self, this._then);

  final _RevenueSlice _self;
  final $Res Function(_RevenueSlice) _then;

/// Create a copy of RevenueSlice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? pct = null,}) {
  return _then(_RevenueSlice(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,pct: null == pct ? _self.pct : pct // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$About {

 String get say; List<RevenueSlice> get revenueSplit;
/// Create a copy of About
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AboutCopyWith<About> get copyWith => _$AboutCopyWithImpl<About>(this as About, _$identity);

  /// Serializes this About to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is About&&(identical(other.say, say) || other.say == say)&&const DeepCollectionEquality().equals(other.revenueSplit, revenueSplit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,say,const DeepCollectionEquality().hash(revenueSplit));

@override
String toString() {
  return 'About(say: $say, revenueSplit: $revenueSplit)';
}


}

/// @nodoc
abstract mixin class $AboutCopyWith<$Res>  {
  factory $AboutCopyWith(About value, $Res Function(About) _then) = _$AboutCopyWithImpl;
@useResult
$Res call({
 String say, List<RevenueSlice> revenueSplit
});




}
/// @nodoc
class _$AboutCopyWithImpl<$Res>
    implements $AboutCopyWith<$Res> {
  _$AboutCopyWithImpl(this._self, this._then);

  final About _self;
  final $Res Function(About) _then;

/// Create a copy of About
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? say = null,Object? revenueSplit = null,}) {
  return _then(_self.copyWith(
say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,revenueSplit: null == revenueSplit ? _self.revenueSplit : revenueSplit // ignore: cast_nullable_to_non_nullable
as List<RevenueSlice>,
  ));
}

}


/// Adds pattern-matching-related methods to [About].
extension AboutPatterns on About {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _About value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _About() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _About value)  $default,){
final _that = this;
switch (_that) {
case _About():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _About value)?  $default,){
final _that = this;
switch (_that) {
case _About() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String say,  List<RevenueSlice> revenueSplit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _About() when $default != null:
return $default(_that.say,_that.revenueSplit);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String say,  List<RevenueSlice> revenueSplit)  $default,) {final _that = this;
switch (_that) {
case _About():
return $default(_that.say,_that.revenueSplit);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String say,  List<RevenueSlice> revenueSplit)?  $default,) {final _that = this;
switch (_that) {
case _About() when $default != null:
return $default(_that.say,_that.revenueSplit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _About implements About {
  const _About({this.say = '', final  List<RevenueSlice> revenueSplit = const []}): _revenueSplit = revenueSplit;
  factory _About.fromJson(Map<String, dynamic> json) => _$AboutFromJson(json);

@override@JsonKey() final  String say;
 final  List<RevenueSlice> _revenueSplit;
@override@JsonKey() List<RevenueSlice> get revenueSplit {
  if (_revenueSplit is EqualUnmodifiableListView) return _revenueSplit;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_revenueSplit);
}


/// Create a copy of About
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AboutCopyWith<_About> get copyWith => __$AboutCopyWithImpl<_About>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AboutToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _About&&(identical(other.say, say) || other.say == say)&&const DeepCollectionEquality().equals(other._revenueSplit, _revenueSplit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,say,const DeepCollectionEquality().hash(_revenueSplit));

@override
String toString() {
  return 'About(say: $say, revenueSplit: $revenueSplit)';
}


}

/// @nodoc
abstract mixin class _$AboutCopyWith<$Res> implements $AboutCopyWith<$Res> {
  factory _$AboutCopyWith(_About value, $Res Function(_About) _then) = __$AboutCopyWithImpl;
@override @useResult
$Res call({
 String say, List<RevenueSlice> revenueSplit
});




}
/// @nodoc
class __$AboutCopyWithImpl<$Res>
    implements _$AboutCopyWith<$Res> {
  __$AboutCopyWithImpl(this._self, this._then);

  final _About _self;
  final $Res Function(_About) _then;

/// Create a copy of About
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? say = null,Object? revenueSplit = null,}) {
  return _then(_About(
say: null == say ? _self.say : say // ignore: cast_nullable_to_non_nullable
as String,revenueSplit: null == revenueSplit ? _self._revenueSplit : revenueSplit // ignore: cast_nullable_to_non_nullable
as List<RevenueSlice>,
  ));
}


}


/// @nodoc
mixin _$Meta {

 DateTime get generatedAt; String get dataDelay;
/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MetaCopyWith<Meta> get copyWith => _$MetaCopyWithImpl<Meta>(this as Meta, _$identity);

  /// Serializes this Meta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Meta&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.dataDelay, dataDelay) || other.dataDelay == dataDelay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,generatedAt,dataDelay);

@override
String toString() {
  return 'Meta(generatedAt: $generatedAt, dataDelay: $dataDelay)';
}


}

/// @nodoc
abstract mixin class $MetaCopyWith<$Res>  {
  factory $MetaCopyWith(Meta value, $Res Function(Meta) _then) = _$MetaCopyWithImpl;
@useResult
$Res call({
 DateTime generatedAt, String dataDelay
});




}
/// @nodoc
class _$MetaCopyWithImpl<$Res>
    implements $MetaCopyWith<$Res> {
  _$MetaCopyWithImpl(this._self, this._then);

  final Meta _self;
  final $Res Function(Meta) _then;

/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? generatedAt = null,Object? dataDelay = null,}) {
  return _then(_self.copyWith(
generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dataDelay: null == dataDelay ? _self.dataDelay : dataDelay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Meta].
extension MetaPatterns on Meta {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Meta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Meta value)  $default,){
final _that = this;
switch (_that) {
case _Meta():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Meta value)?  $default,){
final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime generatedAt,  String dataDelay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that.generatedAt,_that.dataDelay);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime generatedAt,  String dataDelay)  $default,) {final _that = this;
switch (_that) {
case _Meta():
return $default(_that.generatedAt,_that.dataDelay);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime generatedAt,  String dataDelay)?  $default,) {final _that = this;
switch (_that) {
case _Meta() when $default != null:
return $default(_that.generatedAt,_that.dataDelay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Meta implements Meta {
  const _Meta({required this.generatedAt, this.dataDelay = ''});
  factory _Meta.fromJson(Map<String, dynamic> json) => _$MetaFromJson(json);

@override final  DateTime generatedAt;
@override@JsonKey() final  String dataDelay;

/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MetaCopyWith<_Meta> get copyWith => __$MetaCopyWithImpl<_Meta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MetaToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Meta&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.dataDelay, dataDelay) || other.dataDelay == dataDelay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,generatedAt,dataDelay);

@override
String toString() {
  return 'Meta(generatedAt: $generatedAt, dataDelay: $dataDelay)';
}


}

/// @nodoc
abstract mixin class _$MetaCopyWith<$Res> implements $MetaCopyWith<$Res> {
  factory _$MetaCopyWith(_Meta value, $Res Function(_Meta) _then) = __$MetaCopyWithImpl;
@override @useResult
$Res call({
 DateTime generatedAt, String dataDelay
});




}
/// @nodoc
class __$MetaCopyWithImpl<$Res>
    implements _$MetaCopyWith<$Res> {
  __$MetaCopyWithImpl(this._self, this._then);

  final _Meta _self;
  final $Res Function(_Meta) _then;

/// Create a copy of Meta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? generatedAt = null,Object? dataDelay = null,}) {
  return _then(_Meta(
generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dataDelay: null == dataDelay ? _self.dataDelay : dataDelay // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Company {

 String get symbol; String get name; String get exchange; String get sector; String get capSize; Quote get quote; WhyMoved? get whyMoved; List<HealthCard> get health; RedFlags get redFlags; About get about; Meta get meta;
/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyCopyWith<Company> get copyWith => _$CompanyCopyWithImpl<Company>(this as Company, _$identity);

  /// Serializes this Company to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Company&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.exchange, exchange) || other.exchange == exchange)&&(identical(other.sector, sector) || other.sector == sector)&&(identical(other.capSize, capSize) || other.capSize == capSize)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.whyMoved, whyMoved) || other.whyMoved == whyMoved)&&const DeepCollectionEquality().equals(other.health, health)&&(identical(other.redFlags, redFlags) || other.redFlags == redFlags)&&(identical(other.about, about) || other.about == about)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,symbol,name,exchange,sector,capSize,quote,whyMoved,const DeepCollectionEquality().hash(health),redFlags,about,meta);

@override
String toString() {
  return 'Company(symbol: $symbol, name: $name, exchange: $exchange, sector: $sector, capSize: $capSize, quote: $quote, whyMoved: $whyMoved, health: $health, redFlags: $redFlags, about: $about, meta: $meta)';
}


}

/// @nodoc
abstract mixin class $CompanyCopyWith<$Res>  {
  factory $CompanyCopyWith(Company value, $Res Function(Company) _then) = _$CompanyCopyWithImpl;
@useResult
$Res call({
 String symbol, String name, String exchange, String sector, String capSize, Quote quote, WhyMoved? whyMoved, List<HealthCard> health, RedFlags redFlags, About about, Meta meta
});


$QuoteCopyWith<$Res> get quote;$WhyMovedCopyWith<$Res>? get whyMoved;$RedFlagsCopyWith<$Res> get redFlags;$AboutCopyWith<$Res> get about;$MetaCopyWith<$Res> get meta;

}
/// @nodoc
class _$CompanyCopyWithImpl<$Res>
    implements $CompanyCopyWith<$Res> {
  _$CompanyCopyWithImpl(this._self, this._then);

  final Company _self;
  final $Res Function(Company) _then;

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? symbol = null,Object? name = null,Object? exchange = null,Object? sector = null,Object? capSize = null,Object? quote = null,Object? whyMoved = freezed,Object? health = null,Object? redFlags = null,Object? about = null,Object? meta = null,}) {
  return _then(_self.copyWith(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exchange: null == exchange ? _self.exchange : exchange // ignore: cast_nullable_to_non_nullable
as String,sector: null == sector ? _self.sector : sector // ignore: cast_nullable_to_non_nullable
as String,capSize: null == capSize ? _self.capSize : capSize // ignore: cast_nullable_to_non_nullable
as String,quote: null == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as Quote,whyMoved: freezed == whyMoved ? _self.whyMoved : whyMoved // ignore: cast_nullable_to_non_nullable
as WhyMoved?,health: null == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as List<HealthCard>,redFlags: null == redFlags ? _self.redFlags : redFlags // ignore: cast_nullable_to_non_nullable
as RedFlags,about: null == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as About,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Meta,
  ));
}
/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteCopyWith<$Res> get quote {
  
  return $QuoteCopyWith<$Res>(_self.quote, (value) {
    return _then(_self.copyWith(quote: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhyMovedCopyWith<$Res>? get whyMoved {
    if (_self.whyMoved == null) {
    return null;
  }

  return $WhyMovedCopyWith<$Res>(_self.whyMoved!, (value) {
    return _then(_self.copyWith(whyMoved: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RedFlagsCopyWith<$Res> get redFlags {
  
  return $RedFlagsCopyWith<$Res>(_self.redFlags, (value) {
    return _then(_self.copyWith(redFlags: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AboutCopyWith<$Res> get about {
  
  return $AboutCopyWith<$Res>(_self.about, (value) {
    return _then(_self.copyWith(about: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetaCopyWith<$Res> get meta {
  
  return $MetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// Adds pattern-matching-related methods to [Company].
extension CompanyPatterns on Company {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Company value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Company() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Company value)  $default,){
final _that = this;
switch (_that) {
case _Company():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Company value)?  $default,){
final _that = this;
switch (_that) {
case _Company() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String symbol,  String name,  String exchange,  String sector,  String capSize,  Quote quote,  WhyMoved? whyMoved,  List<HealthCard> health,  RedFlags redFlags,  About about,  Meta meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Company() when $default != null:
return $default(_that.symbol,_that.name,_that.exchange,_that.sector,_that.capSize,_that.quote,_that.whyMoved,_that.health,_that.redFlags,_that.about,_that.meta);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String symbol,  String name,  String exchange,  String sector,  String capSize,  Quote quote,  WhyMoved? whyMoved,  List<HealthCard> health,  RedFlags redFlags,  About about,  Meta meta)  $default,) {final _that = this;
switch (_that) {
case _Company():
return $default(_that.symbol,_that.name,_that.exchange,_that.sector,_that.capSize,_that.quote,_that.whyMoved,_that.health,_that.redFlags,_that.about,_that.meta);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String symbol,  String name,  String exchange,  String sector,  String capSize,  Quote quote,  WhyMoved? whyMoved,  List<HealthCard> health,  RedFlags redFlags,  About about,  Meta meta)?  $default,) {final _that = this;
switch (_that) {
case _Company() when $default != null:
return $default(_that.symbol,_that.name,_that.exchange,_that.sector,_that.capSize,_that.quote,_that.whyMoved,_that.health,_that.redFlags,_that.about,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Company implements Company {
  const _Company({required this.symbol, required this.name, this.exchange = 'NSE', this.sector = '', this.capSize = '', required this.quote, this.whyMoved, final  List<HealthCard> health = const [], this.redFlags = const RedFlags(), this.about = const About(), required this.meta}): _health = health;
  factory _Company.fromJson(Map<String, dynamic> json) => _$CompanyFromJson(json);

@override final  String symbol;
@override final  String name;
@override@JsonKey() final  String exchange;
@override@JsonKey() final  String sector;
@override@JsonKey() final  String capSize;
@override final  Quote quote;
@override final  WhyMoved? whyMoved;
 final  List<HealthCard> _health;
@override@JsonKey() List<HealthCard> get health {
  if (_health is EqualUnmodifiableListView) return _health;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_health);
}

@override@JsonKey() final  RedFlags redFlags;
@override@JsonKey() final  About about;
@override final  Meta meta;

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyCopyWith<_Company> get copyWith => __$CompanyCopyWithImpl<_Company>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Company&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.exchange, exchange) || other.exchange == exchange)&&(identical(other.sector, sector) || other.sector == sector)&&(identical(other.capSize, capSize) || other.capSize == capSize)&&(identical(other.quote, quote) || other.quote == quote)&&(identical(other.whyMoved, whyMoved) || other.whyMoved == whyMoved)&&const DeepCollectionEquality().equals(other._health, _health)&&(identical(other.redFlags, redFlags) || other.redFlags == redFlags)&&(identical(other.about, about) || other.about == about)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,symbol,name,exchange,sector,capSize,quote,whyMoved,const DeepCollectionEquality().hash(_health),redFlags,about,meta);

@override
String toString() {
  return 'Company(symbol: $symbol, name: $name, exchange: $exchange, sector: $sector, capSize: $capSize, quote: $quote, whyMoved: $whyMoved, health: $health, redFlags: $redFlags, about: $about, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$CompanyCopyWith<$Res> implements $CompanyCopyWith<$Res> {
  factory _$CompanyCopyWith(_Company value, $Res Function(_Company) _then) = __$CompanyCopyWithImpl;
@override @useResult
$Res call({
 String symbol, String name, String exchange, String sector, String capSize, Quote quote, WhyMoved? whyMoved, List<HealthCard> health, RedFlags redFlags, About about, Meta meta
});


@override $QuoteCopyWith<$Res> get quote;@override $WhyMovedCopyWith<$Res>? get whyMoved;@override $RedFlagsCopyWith<$Res> get redFlags;@override $AboutCopyWith<$Res> get about;@override $MetaCopyWith<$Res> get meta;

}
/// @nodoc
class __$CompanyCopyWithImpl<$Res>
    implements _$CompanyCopyWith<$Res> {
  __$CompanyCopyWithImpl(this._self, this._then);

  final _Company _self;
  final $Res Function(_Company) _then;

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? symbol = null,Object? name = null,Object? exchange = null,Object? sector = null,Object? capSize = null,Object? quote = null,Object? whyMoved = freezed,Object? health = null,Object? redFlags = null,Object? about = null,Object? meta = null,}) {
  return _then(_Company(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,exchange: null == exchange ? _self.exchange : exchange // ignore: cast_nullable_to_non_nullable
as String,sector: null == sector ? _self.sector : sector // ignore: cast_nullable_to_non_nullable
as String,capSize: null == capSize ? _self.capSize : capSize // ignore: cast_nullable_to_non_nullable
as String,quote: null == quote ? _self.quote : quote // ignore: cast_nullable_to_non_nullable
as Quote,whyMoved: freezed == whyMoved ? _self.whyMoved : whyMoved // ignore: cast_nullable_to_non_nullable
as WhyMoved?,health: null == health ? _self._health : health // ignore: cast_nullable_to_non_nullable
as List<HealthCard>,redFlags: null == redFlags ? _self.redFlags : redFlags // ignore: cast_nullable_to_non_nullable
as RedFlags,about: null == about ? _self.about : about // ignore: cast_nullable_to_non_nullable
as About,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Meta,
  ));
}

/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuoteCopyWith<$Res> get quote {
  
  return $QuoteCopyWith<$Res>(_self.quote, (value) {
    return _then(_self.copyWith(quote: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WhyMovedCopyWith<$Res>? get whyMoved {
    if (_self.whyMoved == null) {
    return null;
  }

  return $WhyMovedCopyWith<$Res>(_self.whyMoved!, (value) {
    return _then(_self.copyWith(whyMoved: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RedFlagsCopyWith<$Res> get redFlags {
  
  return $RedFlagsCopyWith<$Res>(_self.redFlags, (value) {
    return _then(_self.copyWith(redFlags: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AboutCopyWith<$Res> get about {
  
  return $AboutCopyWith<$Res>(_self.about, (value) {
    return _then(_self.copyWith(about: value));
  });
}/// Create a copy of Company
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetaCopyWith<$Res> get meta {
  
  return $MetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}

// dart format on
