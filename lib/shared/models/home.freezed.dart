// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeUser {

 String get firstName; int get unreadAlerts;
/// Create a copy of HomeUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeUserCopyWith<HomeUser> get copyWith => _$HomeUserCopyWithImpl<HomeUser>(this as HomeUser, _$identity);

  /// Serializes this HomeUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeUser&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.unreadAlerts, unreadAlerts) || other.unreadAlerts == unreadAlerts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,firstName,unreadAlerts);

@override
String toString() {
  return 'HomeUser(firstName: $firstName, unreadAlerts: $unreadAlerts)';
}


}

/// @nodoc
abstract mixin class $HomeUserCopyWith<$Res>  {
  factory $HomeUserCopyWith(HomeUser value, $Res Function(HomeUser) _then) = _$HomeUserCopyWithImpl;
@useResult
$Res call({
 String firstName, int unreadAlerts
});




}
/// @nodoc
class _$HomeUserCopyWithImpl<$Res>
    implements $HomeUserCopyWith<$Res> {
  _$HomeUserCopyWithImpl(this._self, this._then);

  final HomeUser _self;
  final $Res Function(HomeUser) _then;

/// Create a copy of HomeUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? firstName = null,Object? unreadAlerts = null,}) {
  return _then(_self.copyWith(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,unreadAlerts: null == unreadAlerts ? _self.unreadAlerts : unreadAlerts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeUser].
extension HomeUserPatterns on HomeUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeUser value)  $default,){
final _that = this;
switch (_that) {
case _HomeUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeUser value)?  $default,){
final _that = this;
switch (_that) {
case _HomeUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String firstName,  int unreadAlerts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeUser() when $default != null:
return $default(_that.firstName,_that.unreadAlerts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String firstName,  int unreadAlerts)  $default,) {final _that = this;
switch (_that) {
case _HomeUser():
return $default(_that.firstName,_that.unreadAlerts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String firstName,  int unreadAlerts)?  $default,) {final _that = this;
switch (_that) {
case _HomeUser() when $default != null:
return $default(_that.firstName,_that.unreadAlerts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeUser implements HomeUser {
  const _HomeUser({this.firstName = '', this.unreadAlerts = 0});
  factory _HomeUser.fromJson(Map<String, dynamic> json) => _$HomeUserFromJson(json);

@override@JsonKey() final  String firstName;
@override@JsonKey() final  int unreadAlerts;

/// Create a copy of HomeUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeUserCopyWith<_HomeUser> get copyWith => __$HomeUserCopyWithImpl<_HomeUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeUser&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.unreadAlerts, unreadAlerts) || other.unreadAlerts == unreadAlerts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,firstName,unreadAlerts);

@override
String toString() {
  return 'HomeUser(firstName: $firstName, unreadAlerts: $unreadAlerts)';
}


}

/// @nodoc
abstract mixin class _$HomeUserCopyWith<$Res> implements $HomeUserCopyWith<$Res> {
  factory _$HomeUserCopyWith(_HomeUser value, $Res Function(_HomeUser) _then) = __$HomeUserCopyWithImpl;
@override @useResult
$Res call({
 String firstName, int unreadAlerts
});




}
/// @nodoc
class __$HomeUserCopyWithImpl<$Res>
    implements _$HomeUserCopyWith<$Res> {
  __$HomeUserCopyWithImpl(this._self, this._then);

  final _HomeUser _self;
  final $Res Function(_HomeUser) _then;

/// Create a copy of HomeUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? firstName = null,Object? unreadAlerts = null,}) {
  return _then(_HomeUser(
firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,unreadAlerts: null == unreadAlerts ? _self.unreadAlerts : unreadAlerts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$IndexQuote {

 String get key; String get name; Metric get price; Metric get changePct;
/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IndexQuoteCopyWith<IndexQuote> get copyWith => _$IndexQuoteCopyWithImpl<IndexQuote>(this as IndexQuote, _$identity);

  /// Serializes this IndexQuote to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IndexQuote&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.changePct, changePct) || other.changePct == changePct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,name,price,changePct);

@override
String toString() {
  return 'IndexQuote(key: $key, name: $name, price: $price, changePct: $changePct)';
}


}

/// @nodoc
abstract mixin class $IndexQuoteCopyWith<$Res>  {
  factory $IndexQuoteCopyWith(IndexQuote value, $Res Function(IndexQuote) _then) = _$IndexQuoteCopyWithImpl;
@useResult
$Res call({
 String key, String name, Metric price, Metric changePct
});


$MetricCopyWith<$Res> get price;$MetricCopyWith<$Res> get changePct;

}
/// @nodoc
class _$IndexQuoteCopyWithImpl<$Res>
    implements $IndexQuoteCopyWith<$Res> {
  _$IndexQuoteCopyWithImpl(this._self, this._then);

  final IndexQuote _self;
  final $Res Function(IndexQuote) _then;

/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? name = null,Object? price = null,Object? changePct = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Metric,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as Metric,
  ));
}
/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get price {
  
  return $MetricCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get changePct {
  
  return $MetricCopyWith<$Res>(_self.changePct, (value) {
    return _then(_self.copyWith(changePct: value));
  });
}
}


/// Adds pattern-matching-related methods to [IndexQuote].
extension IndexQuotePatterns on IndexQuote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IndexQuote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IndexQuote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IndexQuote value)  $default,){
final _that = this;
switch (_that) {
case _IndexQuote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IndexQuote value)?  $default,){
final _that = this;
switch (_that) {
case _IndexQuote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String name,  Metric price,  Metric changePct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IndexQuote() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.changePct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String name,  Metric price,  Metric changePct)  $default,) {final _that = this;
switch (_that) {
case _IndexQuote():
return $default(_that.key,_that.name,_that.price,_that.changePct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String name,  Metric price,  Metric changePct)?  $default,) {final _that = this;
switch (_that) {
case _IndexQuote() when $default != null:
return $default(_that.key,_that.name,_that.price,_that.changePct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IndexQuote implements IndexQuote {
  const _IndexQuote({required this.key, required this.name, required this.price, required this.changePct});
  factory _IndexQuote.fromJson(Map<String, dynamic> json) => _$IndexQuoteFromJson(json);

@override final  String key;
@override final  String name;
@override final  Metric price;
@override final  Metric changePct;

/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IndexQuoteCopyWith<_IndexQuote> get copyWith => __$IndexQuoteCopyWithImpl<_IndexQuote>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IndexQuoteToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IndexQuote&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.changePct, changePct) || other.changePct == changePct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,name,price,changePct);

@override
String toString() {
  return 'IndexQuote(key: $key, name: $name, price: $price, changePct: $changePct)';
}


}

/// @nodoc
abstract mixin class _$IndexQuoteCopyWith<$Res> implements $IndexQuoteCopyWith<$Res> {
  factory _$IndexQuoteCopyWith(_IndexQuote value, $Res Function(_IndexQuote) _then) = __$IndexQuoteCopyWithImpl;
@override @useResult
$Res call({
 String key, String name, Metric price, Metric changePct
});


@override $MetricCopyWith<$Res> get price;@override $MetricCopyWith<$Res> get changePct;

}
/// @nodoc
class __$IndexQuoteCopyWithImpl<$Res>
    implements _$IndexQuoteCopyWith<$Res> {
  __$IndexQuoteCopyWithImpl(this._self, this._then);

  final _IndexQuote _self;
  final $Res Function(_IndexQuote) _then;

/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? name = null,Object? price = null,Object? changePct = null,}) {
  return _then(_IndexQuote(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Metric,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as Metric,
  ));
}

/// Create a copy of IndexQuote
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get price {
  
  return $MetricCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of IndexQuote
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
mixin _$WatchItem {

 String get symbol; String get name; Metric get price; Metric get changePct; int get flags; String? get whyMovedSay;
/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchItemCopyWith<WatchItem> get copyWith => _$WatchItemCopyWithImpl<WatchItem>(this as WatchItem, _$identity);

  /// Serializes this WatchItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchItem&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.changePct, changePct) || other.changePct == changePct)&&(identical(other.flags, flags) || other.flags == flags)&&(identical(other.whyMovedSay, whyMovedSay) || other.whyMovedSay == whyMovedSay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,symbol,name,price,changePct,flags,whyMovedSay);

@override
String toString() {
  return 'WatchItem(symbol: $symbol, name: $name, price: $price, changePct: $changePct, flags: $flags, whyMovedSay: $whyMovedSay)';
}


}

/// @nodoc
abstract mixin class $WatchItemCopyWith<$Res>  {
  factory $WatchItemCopyWith(WatchItem value, $Res Function(WatchItem) _then) = _$WatchItemCopyWithImpl;
@useResult
$Res call({
 String symbol, String name, Metric price, Metric changePct, int flags, String? whyMovedSay
});


$MetricCopyWith<$Res> get price;$MetricCopyWith<$Res> get changePct;

}
/// @nodoc
class _$WatchItemCopyWithImpl<$Res>
    implements $WatchItemCopyWith<$Res> {
  _$WatchItemCopyWithImpl(this._self, this._then);

  final WatchItem _self;
  final $Res Function(WatchItem) _then;

/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? symbol = null,Object? name = null,Object? price = null,Object? changePct = null,Object? flags = null,Object? whyMovedSay = freezed,}) {
  return _then(_self.copyWith(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Metric,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as Metric,flags: null == flags ? _self.flags : flags // ignore: cast_nullable_to_non_nullable
as int,whyMovedSay: freezed == whyMovedSay ? _self.whyMovedSay : whyMovedSay // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get price {
  
  return $MetricCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get changePct {
  
  return $MetricCopyWith<$Res>(_self.changePct, (value) {
    return _then(_self.copyWith(changePct: value));
  });
}
}


/// Adds pattern-matching-related methods to [WatchItem].
extension WatchItemPatterns on WatchItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchItem value)  $default,){
final _that = this;
switch (_that) {
case _WatchItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchItem value)?  $default,){
final _that = this;
switch (_that) {
case _WatchItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String symbol,  String name,  Metric price,  Metric changePct,  int flags,  String? whyMovedSay)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchItem() when $default != null:
return $default(_that.symbol,_that.name,_that.price,_that.changePct,_that.flags,_that.whyMovedSay);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String symbol,  String name,  Metric price,  Metric changePct,  int flags,  String? whyMovedSay)  $default,) {final _that = this;
switch (_that) {
case _WatchItem():
return $default(_that.symbol,_that.name,_that.price,_that.changePct,_that.flags,_that.whyMovedSay);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String symbol,  String name,  Metric price,  Metric changePct,  int flags,  String? whyMovedSay)?  $default,) {final _that = this;
switch (_that) {
case _WatchItem() when $default != null:
return $default(_that.symbol,_that.name,_that.price,_that.changePct,_that.flags,_that.whyMovedSay);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WatchItem implements WatchItem {
  const _WatchItem({required this.symbol, required this.name, required this.price, required this.changePct, this.flags = 0, this.whyMovedSay});
  factory _WatchItem.fromJson(Map<String, dynamic> json) => _$WatchItemFromJson(json);

@override final  String symbol;
@override final  String name;
@override final  Metric price;
@override final  Metric changePct;
@override@JsonKey() final  int flags;
@override final  String? whyMovedSay;

/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchItemCopyWith<_WatchItem> get copyWith => __$WatchItemCopyWithImpl<_WatchItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WatchItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchItem&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.changePct, changePct) || other.changePct == changePct)&&(identical(other.flags, flags) || other.flags == flags)&&(identical(other.whyMovedSay, whyMovedSay) || other.whyMovedSay == whyMovedSay));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,symbol,name,price,changePct,flags,whyMovedSay);

@override
String toString() {
  return 'WatchItem(symbol: $symbol, name: $name, price: $price, changePct: $changePct, flags: $flags, whyMovedSay: $whyMovedSay)';
}


}

/// @nodoc
abstract mixin class _$WatchItemCopyWith<$Res> implements $WatchItemCopyWith<$Res> {
  factory _$WatchItemCopyWith(_WatchItem value, $Res Function(_WatchItem) _then) = __$WatchItemCopyWithImpl;
@override @useResult
$Res call({
 String symbol, String name, Metric price, Metric changePct, int flags, String? whyMovedSay
});


@override $MetricCopyWith<$Res> get price;@override $MetricCopyWith<$Res> get changePct;

}
/// @nodoc
class __$WatchItemCopyWithImpl<$Res>
    implements _$WatchItemCopyWith<$Res> {
  __$WatchItemCopyWithImpl(this._self, this._then);

  final _WatchItem _self;
  final $Res Function(_WatchItem) _then;

/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? symbol = null,Object? name = null,Object? price = null,Object? changePct = null,Object? flags = null,Object? whyMovedSay = freezed,}) {
  return _then(_WatchItem(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Metric,changePct: null == changePct ? _self.changePct : changePct // ignore: cast_nullable_to_non_nullable
as Metric,flags: null == flags ? _self.flags : flags // ignore: cast_nullable_to_non_nullable
as int,whyMovedSay: freezed == whyMovedSay ? _self.whyMovedSay : whyMovedSay // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of WatchItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetricCopyWith<$Res> get price {
  
  return $MetricCopyWith<$Res>(_self.price, (value) {
    return _then(_self.copyWith(price: value));
  });
}/// Create a copy of WatchItem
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
mixin _$FlaggedStock {

 String get symbol; String get name; RedFlag get flag;
/// Create a copy of FlaggedStock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlaggedStockCopyWith<FlaggedStock> get copyWith => _$FlaggedStockCopyWithImpl<FlaggedStock>(this as FlaggedStock, _$identity);

  /// Serializes this FlaggedStock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlaggedStock&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.flag, flag) || other.flag == flag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,symbol,name,flag);

@override
String toString() {
  return 'FlaggedStock(symbol: $symbol, name: $name, flag: $flag)';
}


}

/// @nodoc
abstract mixin class $FlaggedStockCopyWith<$Res>  {
  factory $FlaggedStockCopyWith(FlaggedStock value, $Res Function(FlaggedStock) _then) = _$FlaggedStockCopyWithImpl;
@useResult
$Res call({
 String symbol, String name, RedFlag flag
});


$RedFlagCopyWith<$Res> get flag;

}
/// @nodoc
class _$FlaggedStockCopyWithImpl<$Res>
    implements $FlaggedStockCopyWith<$Res> {
  _$FlaggedStockCopyWithImpl(this._self, this._then);

  final FlaggedStock _self;
  final $Res Function(FlaggedStock) _then;

/// Create a copy of FlaggedStock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? symbol = null,Object? name = null,Object? flag = null,}) {
  return _then(_self.copyWith(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,flag: null == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as RedFlag,
  ));
}
/// Create a copy of FlaggedStock
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RedFlagCopyWith<$Res> get flag {
  
  return $RedFlagCopyWith<$Res>(_self.flag, (value) {
    return _then(_self.copyWith(flag: value));
  });
}
}


/// Adds pattern-matching-related methods to [FlaggedStock].
extension FlaggedStockPatterns on FlaggedStock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlaggedStock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlaggedStock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlaggedStock value)  $default,){
final _that = this;
switch (_that) {
case _FlaggedStock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlaggedStock value)?  $default,){
final _that = this;
switch (_that) {
case _FlaggedStock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String symbol,  String name,  RedFlag flag)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlaggedStock() when $default != null:
return $default(_that.symbol,_that.name,_that.flag);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String symbol,  String name,  RedFlag flag)  $default,) {final _that = this;
switch (_that) {
case _FlaggedStock():
return $default(_that.symbol,_that.name,_that.flag);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String symbol,  String name,  RedFlag flag)?  $default,) {final _that = this;
switch (_that) {
case _FlaggedStock() when $default != null:
return $default(_that.symbol,_that.name,_that.flag);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FlaggedStock implements FlaggedStock {
  const _FlaggedStock({required this.symbol, required this.name, required this.flag});
  factory _FlaggedStock.fromJson(Map<String, dynamic> json) => _$FlaggedStockFromJson(json);

@override final  String symbol;
@override final  String name;
@override final  RedFlag flag;

/// Create a copy of FlaggedStock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlaggedStockCopyWith<_FlaggedStock> get copyWith => __$FlaggedStockCopyWithImpl<_FlaggedStock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlaggedStockToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlaggedStock&&(identical(other.symbol, symbol) || other.symbol == symbol)&&(identical(other.name, name) || other.name == name)&&(identical(other.flag, flag) || other.flag == flag));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,symbol,name,flag);

@override
String toString() {
  return 'FlaggedStock(symbol: $symbol, name: $name, flag: $flag)';
}


}

/// @nodoc
abstract mixin class _$FlaggedStockCopyWith<$Res> implements $FlaggedStockCopyWith<$Res> {
  factory _$FlaggedStockCopyWith(_FlaggedStock value, $Res Function(_FlaggedStock) _then) = __$FlaggedStockCopyWithImpl;
@override @useResult
$Res call({
 String symbol, String name, RedFlag flag
});


@override $RedFlagCopyWith<$Res> get flag;

}
/// @nodoc
class __$FlaggedStockCopyWithImpl<$Res>
    implements _$FlaggedStockCopyWith<$Res> {
  __$FlaggedStockCopyWithImpl(this._self, this._then);

  final _FlaggedStock _self;
  final $Res Function(_FlaggedStock) _then;

/// Create a copy of FlaggedStock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? symbol = null,Object? name = null,Object? flag = null,}) {
  return _then(_FlaggedStock(
symbol: null == symbol ? _self.symbol : symbol // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,flag: null == flag ? _self.flag : flag // ignore: cast_nullable_to_non_nullable
as RedFlag,
  ));
}

/// Create a copy of FlaggedStock
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RedFlagCopyWith<$Res> get flag {
  
  return $RedFlagCopyWith<$Res>(_self.flag, (value) {
    return _then(_self.copyWith(flag: value));
  });
}
}


/// @nodoc
mixin _$HomeData {

 HomeUser get user; List<IndexQuote> get indices; List<WatchItem> get watchlist; List<FlaggedStock> get redFlags; List<SearchResult> get mostSearched; Meta get meta;
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeDataCopyWith<HomeData> get copyWith => _$HomeDataCopyWithImpl<HomeData>(this as HomeData, _$identity);

  /// Serializes this HomeData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeData&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other.indices, indices)&&const DeepCollectionEquality().equals(other.watchlist, watchlist)&&const DeepCollectionEquality().equals(other.redFlags, redFlags)&&const DeepCollectionEquality().equals(other.mostSearched, mostSearched)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,const DeepCollectionEquality().hash(indices),const DeepCollectionEquality().hash(watchlist),const DeepCollectionEquality().hash(redFlags),const DeepCollectionEquality().hash(mostSearched),meta);

@override
String toString() {
  return 'HomeData(user: $user, indices: $indices, watchlist: $watchlist, redFlags: $redFlags, mostSearched: $mostSearched, meta: $meta)';
}


}

/// @nodoc
abstract mixin class $HomeDataCopyWith<$Res>  {
  factory $HomeDataCopyWith(HomeData value, $Res Function(HomeData) _then) = _$HomeDataCopyWithImpl;
@useResult
$Res call({
 HomeUser user, List<IndexQuote> indices, List<WatchItem> watchlist, List<FlaggedStock> redFlags, List<SearchResult> mostSearched, Meta meta
});


$HomeUserCopyWith<$Res> get user;$MetaCopyWith<$Res> get meta;

}
/// @nodoc
class _$HomeDataCopyWithImpl<$Res>
    implements $HomeDataCopyWith<$Res> {
  _$HomeDataCopyWithImpl(this._self, this._then);

  final HomeData _self;
  final $Res Function(HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? user = null,Object? indices = null,Object? watchlist = null,Object? redFlags = null,Object? mostSearched = null,Object? meta = null,}) {
  return _then(_self.copyWith(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as HomeUser,indices: null == indices ? _self.indices : indices // ignore: cast_nullable_to_non_nullable
as List<IndexQuote>,watchlist: null == watchlist ? _self.watchlist : watchlist // ignore: cast_nullable_to_non_nullable
as List<WatchItem>,redFlags: null == redFlags ? _self.redFlags : redFlags // ignore: cast_nullable_to_non_nullable
as List<FlaggedStock>,mostSearched: null == mostSearched ? _self.mostSearched : mostSearched // ignore: cast_nullable_to_non_nullable
as List<SearchResult>,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Meta,
  ));
}
/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeUserCopyWith<$Res> get user {
  
  return $HomeUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MetaCopyWith<$Res> get meta {
  
  return $MetaCopyWith<$Res>(_self.meta, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeData].
extension HomeDataPatterns on HomeData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeData value)  $default,){
final _that = this;
switch (_that) {
case _HomeData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeData value)?  $default,){
final _that = this;
switch (_that) {
case _HomeData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( HomeUser user,  List<IndexQuote> indices,  List<WatchItem> watchlist,  List<FlaggedStock> redFlags,  List<SearchResult> mostSearched,  Meta meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.user,_that.indices,_that.watchlist,_that.redFlags,_that.mostSearched,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( HomeUser user,  List<IndexQuote> indices,  List<WatchItem> watchlist,  List<FlaggedStock> redFlags,  List<SearchResult> mostSearched,  Meta meta)  $default,) {final _that = this;
switch (_that) {
case _HomeData():
return $default(_that.user,_that.indices,_that.watchlist,_that.redFlags,_that.mostSearched,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( HomeUser user,  List<IndexQuote> indices,  List<WatchItem> watchlist,  List<FlaggedStock> redFlags,  List<SearchResult> mostSearched,  Meta meta)?  $default,) {final _that = this;
switch (_that) {
case _HomeData() when $default != null:
return $default(_that.user,_that.indices,_that.watchlist,_that.redFlags,_that.mostSearched,_that.meta);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeData implements HomeData {
  const _HomeData({this.user = const HomeUser(), final  List<IndexQuote> indices = const [], final  List<WatchItem> watchlist = const [], final  List<FlaggedStock> redFlags = const [], final  List<SearchResult> mostSearched = const [], required this.meta}): _indices = indices,_watchlist = watchlist,_redFlags = redFlags,_mostSearched = mostSearched;
  factory _HomeData.fromJson(Map<String, dynamic> json) => _$HomeDataFromJson(json);

@override@JsonKey() final  HomeUser user;
 final  List<IndexQuote> _indices;
@override@JsonKey() List<IndexQuote> get indices {
  if (_indices is EqualUnmodifiableListView) return _indices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_indices);
}

 final  List<WatchItem> _watchlist;
@override@JsonKey() List<WatchItem> get watchlist {
  if (_watchlist is EqualUnmodifiableListView) return _watchlist;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_watchlist);
}

 final  List<FlaggedStock> _redFlags;
@override@JsonKey() List<FlaggedStock> get redFlags {
  if (_redFlags is EqualUnmodifiableListView) return _redFlags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_redFlags);
}

 final  List<SearchResult> _mostSearched;
@override@JsonKey() List<SearchResult> get mostSearched {
  if (_mostSearched is EqualUnmodifiableListView) return _mostSearched;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mostSearched);
}

@override final  Meta meta;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeDataCopyWith<_HomeData> get copyWith => __$HomeDataCopyWithImpl<_HomeData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeData&&(identical(other.user, user) || other.user == user)&&const DeepCollectionEquality().equals(other._indices, _indices)&&const DeepCollectionEquality().equals(other._watchlist, _watchlist)&&const DeepCollectionEquality().equals(other._redFlags, _redFlags)&&const DeepCollectionEquality().equals(other._mostSearched, _mostSearched)&&(identical(other.meta, meta) || other.meta == meta));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,user,const DeepCollectionEquality().hash(_indices),const DeepCollectionEquality().hash(_watchlist),const DeepCollectionEquality().hash(_redFlags),const DeepCollectionEquality().hash(_mostSearched),meta);

@override
String toString() {
  return 'HomeData(user: $user, indices: $indices, watchlist: $watchlist, redFlags: $redFlags, mostSearched: $mostSearched, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$HomeDataCopyWith<$Res> implements $HomeDataCopyWith<$Res> {
  factory _$HomeDataCopyWith(_HomeData value, $Res Function(_HomeData) _then) = __$HomeDataCopyWithImpl;
@override @useResult
$Res call({
 HomeUser user, List<IndexQuote> indices, List<WatchItem> watchlist, List<FlaggedStock> redFlags, List<SearchResult> mostSearched, Meta meta
});


@override $HomeUserCopyWith<$Res> get user;@override $MetaCopyWith<$Res> get meta;

}
/// @nodoc
class __$HomeDataCopyWithImpl<$Res>
    implements _$HomeDataCopyWith<$Res> {
  __$HomeDataCopyWithImpl(this._self, this._then);

  final _HomeData _self;
  final $Res Function(_HomeData) _then;

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? user = null,Object? indices = null,Object? watchlist = null,Object? redFlags = null,Object? mostSearched = null,Object? meta = null,}) {
  return _then(_HomeData(
user: null == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as HomeUser,indices: null == indices ? _self._indices : indices // ignore: cast_nullable_to_non_nullable
as List<IndexQuote>,watchlist: null == watchlist ? _self._watchlist : watchlist // ignore: cast_nullable_to_non_nullable
as List<WatchItem>,redFlags: null == redFlags ? _self._redFlags : redFlags // ignore: cast_nullable_to_non_nullable
as List<FlaggedStock>,mostSearched: null == mostSearched ? _self._mostSearched : mostSearched // ignore: cast_nullable_to_non_nullable
as List<SearchResult>,meta: null == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as Meta,
  ));
}

/// Create a copy of HomeData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeUserCopyWith<$Res> get user {
  
  return $HomeUserCopyWith<$Res>(_self.user, (value) {
    return _then(_self.copyWith(user: value));
  });
}/// Create a copy of HomeData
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
