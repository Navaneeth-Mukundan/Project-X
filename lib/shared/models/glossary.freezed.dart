// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'glossary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GlossaryTerm {

 String get key; String get term; String get meaning; String get example;@JsonKey(name: 'where') String get seenIn; List<String> get aliases;
/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlossaryTermCopyWith<GlossaryTerm> get copyWith => _$GlossaryTermCopyWithImpl<GlossaryTerm>(this as GlossaryTerm, _$identity);

  /// Serializes this GlossaryTerm to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlossaryTerm&&(identical(other.key, key) || other.key == key)&&(identical(other.term, term) || other.term == term)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.example, example) || other.example == example)&&(identical(other.seenIn, seenIn) || other.seenIn == seenIn)&&const DeepCollectionEquality().equals(other.aliases, aliases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,term,meaning,example,seenIn,const DeepCollectionEquality().hash(aliases));

@override
String toString() {
  return 'GlossaryTerm(key: $key, term: $term, meaning: $meaning, example: $example, seenIn: $seenIn, aliases: $aliases)';
}


}

/// @nodoc
abstract mixin class $GlossaryTermCopyWith<$Res>  {
  factory $GlossaryTermCopyWith(GlossaryTerm value, $Res Function(GlossaryTerm) _then) = _$GlossaryTermCopyWithImpl;
@useResult
$Res call({
 String key, String term, String meaning, String example,@JsonKey(name: 'where') String seenIn, List<String> aliases
});




}
/// @nodoc
class _$GlossaryTermCopyWithImpl<$Res>
    implements $GlossaryTermCopyWith<$Res> {
  _$GlossaryTermCopyWithImpl(this._self, this._then);

  final GlossaryTerm _self;
  final $Res Function(GlossaryTerm) _then;

/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? term = null,Object? meaning = null,Object? example = null,Object? seenIn = null,Object? aliases = null,}) {
  return _then(_self.copyWith(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,example: null == example ? _self.example : example // ignore: cast_nullable_to_non_nullable
as String,seenIn: null == seenIn ? _self.seenIn : seenIn // ignore: cast_nullable_to_non_nullable
as String,aliases: null == aliases ? _self.aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [GlossaryTerm].
extension GlossaryTermPatterns on GlossaryTerm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlossaryTerm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlossaryTerm value)  $default,){
final _that = this;
switch (_that) {
case _GlossaryTerm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlossaryTerm value)?  $default,){
final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String term,  String meaning,  String example, @JsonKey(name: 'where')  String seenIn,  List<String> aliases)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
return $default(_that.key,_that.term,_that.meaning,_that.example,_that.seenIn,_that.aliases);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String term,  String meaning,  String example, @JsonKey(name: 'where')  String seenIn,  List<String> aliases)  $default,) {final _that = this;
switch (_that) {
case _GlossaryTerm():
return $default(_that.key,_that.term,_that.meaning,_that.example,_that.seenIn,_that.aliases);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String term,  String meaning,  String example, @JsonKey(name: 'where')  String seenIn,  List<String> aliases)?  $default,) {final _that = this;
switch (_that) {
case _GlossaryTerm() when $default != null:
return $default(_that.key,_that.term,_that.meaning,_that.example,_that.seenIn,_that.aliases);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GlossaryTerm implements GlossaryTerm {
  const _GlossaryTerm({required this.key, required this.term, required this.meaning, required this.example, @JsonKey(name: 'where') this.seenIn = '', final  List<String> aliases = const []}): _aliases = aliases;
  factory _GlossaryTerm.fromJson(Map<String, dynamic> json) => _$GlossaryTermFromJson(json);

@override final  String key;
@override final  String term;
@override final  String meaning;
@override final  String example;
@override@JsonKey(name: 'where') final  String seenIn;
 final  List<String> _aliases;
@override@JsonKey() List<String> get aliases {
  if (_aliases is EqualUnmodifiableListView) return _aliases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_aliases);
}


/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlossaryTermCopyWith<_GlossaryTerm> get copyWith => __$GlossaryTermCopyWithImpl<_GlossaryTerm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GlossaryTermToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlossaryTerm&&(identical(other.key, key) || other.key == key)&&(identical(other.term, term) || other.term == term)&&(identical(other.meaning, meaning) || other.meaning == meaning)&&(identical(other.example, example) || other.example == example)&&(identical(other.seenIn, seenIn) || other.seenIn == seenIn)&&const DeepCollectionEquality().equals(other._aliases, _aliases));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,key,term,meaning,example,seenIn,const DeepCollectionEquality().hash(_aliases));

@override
String toString() {
  return 'GlossaryTerm(key: $key, term: $term, meaning: $meaning, example: $example, seenIn: $seenIn, aliases: $aliases)';
}


}

/// @nodoc
abstract mixin class _$GlossaryTermCopyWith<$Res> implements $GlossaryTermCopyWith<$Res> {
  factory _$GlossaryTermCopyWith(_GlossaryTerm value, $Res Function(_GlossaryTerm) _then) = __$GlossaryTermCopyWithImpl;
@override @useResult
$Res call({
 String key, String term, String meaning, String example,@JsonKey(name: 'where') String seenIn, List<String> aliases
});




}
/// @nodoc
class __$GlossaryTermCopyWithImpl<$Res>
    implements _$GlossaryTermCopyWith<$Res> {
  __$GlossaryTermCopyWithImpl(this._self, this._then);

  final _GlossaryTerm _self;
  final $Res Function(_GlossaryTerm) _then;

/// Create a copy of GlossaryTerm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? term = null,Object? meaning = null,Object? example = null,Object? seenIn = null,Object? aliases = null,}) {
  return _then(_GlossaryTerm(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,term: null == term ? _self.term : term // ignore: cast_nullable_to_non_nullable
as String,meaning: null == meaning ? _self.meaning : meaning // ignore: cast_nullable_to_non_nullable
as String,example: null == example ? _self.example : example // ignore: cast_nullable_to_non_nullable
as String,seenIn: null == seenIn ? _self.seenIn : seenIn // ignore: cast_nullable_to_non_nullable
as String,aliases: null == aliases ? _self._aliases : aliases // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$GlossaryData {

 List<GlossaryTerm> get terms;
/// Create a copy of GlossaryData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GlossaryDataCopyWith<GlossaryData> get copyWith => _$GlossaryDataCopyWithImpl<GlossaryData>(this as GlossaryData, _$identity);

  /// Serializes this GlossaryData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GlossaryData&&const DeepCollectionEquality().equals(other.terms, terms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(terms));

@override
String toString() {
  return 'GlossaryData(terms: $terms)';
}


}

/// @nodoc
abstract mixin class $GlossaryDataCopyWith<$Res>  {
  factory $GlossaryDataCopyWith(GlossaryData value, $Res Function(GlossaryData) _then) = _$GlossaryDataCopyWithImpl;
@useResult
$Res call({
 List<GlossaryTerm> terms
});




}
/// @nodoc
class _$GlossaryDataCopyWithImpl<$Res>
    implements $GlossaryDataCopyWith<$Res> {
  _$GlossaryDataCopyWithImpl(this._self, this._then);

  final GlossaryData _self;
  final $Res Function(GlossaryData) _then;

/// Create a copy of GlossaryData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? terms = null,}) {
  return _then(_self.copyWith(
terms: null == terms ? _self.terms : terms // ignore: cast_nullable_to_non_nullable
as List<GlossaryTerm>,
  ));
}

}


/// Adds pattern-matching-related methods to [GlossaryData].
extension GlossaryDataPatterns on GlossaryData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GlossaryData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GlossaryData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GlossaryData value)  $default,){
final _that = this;
switch (_that) {
case _GlossaryData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GlossaryData value)?  $default,){
final _that = this;
switch (_that) {
case _GlossaryData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GlossaryTerm> terms)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GlossaryData() when $default != null:
return $default(_that.terms);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GlossaryTerm> terms)  $default,) {final _that = this;
switch (_that) {
case _GlossaryData():
return $default(_that.terms);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GlossaryTerm> terms)?  $default,) {final _that = this;
switch (_that) {
case _GlossaryData() when $default != null:
return $default(_that.terms);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GlossaryData implements GlossaryData {
  const _GlossaryData({final  List<GlossaryTerm> terms = const []}): _terms = terms;
  factory _GlossaryData.fromJson(Map<String, dynamic> json) => _$GlossaryDataFromJson(json);

 final  List<GlossaryTerm> _terms;
@override@JsonKey() List<GlossaryTerm> get terms {
  if (_terms is EqualUnmodifiableListView) return _terms;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_terms);
}


/// Create a copy of GlossaryData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GlossaryDataCopyWith<_GlossaryData> get copyWith => __$GlossaryDataCopyWithImpl<_GlossaryData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GlossaryDataToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GlossaryData&&const DeepCollectionEquality().equals(other._terms, _terms));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_terms));

@override
String toString() {
  return 'GlossaryData(terms: $terms)';
}


}

/// @nodoc
abstract mixin class _$GlossaryDataCopyWith<$Res> implements $GlossaryDataCopyWith<$Res> {
  factory _$GlossaryDataCopyWith(_GlossaryData value, $Res Function(_GlossaryData) _then) = __$GlossaryDataCopyWithImpl;
@override @useResult
$Res call({
 List<GlossaryTerm> terms
});




}
/// @nodoc
class __$GlossaryDataCopyWithImpl<$Res>
    implements _$GlossaryDataCopyWith<$Res> {
  __$GlossaryDataCopyWithImpl(this._self, this._then);

  final _GlossaryData _self;
  final $Res Function(_GlossaryData) _then;

/// Create a copy of GlossaryData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? terms = null,}) {
  return _then(_GlossaryData(
terms: null == terms ? _self._terms : terms // ignore: cast_nullable_to_non_nullable
as List<GlossaryTerm>,
  ));
}


}

// dart format on
