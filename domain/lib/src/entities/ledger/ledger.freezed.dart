// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ledger.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Ledger {

/// Unique ledger identifier (UUID).
 String get id;/// Owner's Firebase Auth UID.
 String get ownerId;/// Human-readable ledger name.
 String get name;/// Three-letter ISO 4217 base currency code used for reporting.
 String get baseCurrencyCode;/// Timestamp when the ledger was created.
 DateTime get createdAt;/// Timestamp when the ledger was last updated.
 DateTime get updatedAt;/// Total number of transactions recorded in this ledger.
 int get transactionCount;/// Total number of active categories belonging to this ledger.
 int get categoryCount;
/// Create a copy of Ledger
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LedgerCopyWith<Ledger> get copyWith => _$LedgerCopyWithImpl<Ledger>(this as Ledger, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ledger&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount)&&(identical(other.categoryCount, categoryCount) || other.categoryCount == categoryCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,name,baseCurrencyCode,createdAt,updatedAt,transactionCount,categoryCount);

@override
String toString() {
  return 'Ledger(id: $id, ownerId: $ownerId, name: $name, baseCurrencyCode: $baseCurrencyCode, createdAt: $createdAt, updatedAt: $updatedAt, transactionCount: $transactionCount, categoryCount: $categoryCount)';
}


}

/// @nodoc
abstract mixin class $LedgerCopyWith<$Res>  {
  factory $LedgerCopyWith(Ledger value, $Res Function(Ledger) _then) = _$LedgerCopyWithImpl;
@useResult
$Res call({
 String id, String ownerId, String name, String baseCurrencyCode, DateTime createdAt, DateTime updatedAt, int transactionCount, int categoryCount
});




}
/// @nodoc
class _$LedgerCopyWithImpl<$Res>
    implements $LedgerCopyWith<$Res> {
  _$LedgerCopyWithImpl(this._self, this._then);

  final Ledger _self;
  final $Res Function(Ledger) _then;

/// Create a copy of Ledger
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? name = null,Object? baseCurrencyCode = null,Object? createdAt = null,Object? updatedAt = null,Object? transactionCount = null,Object? categoryCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,categoryCount: null == categoryCount ? _self.categoryCount : categoryCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Ledger].
extension LedgerPatterns on Ledger {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ledger value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ledger() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ledger value)  $default,){
final _that = this;
switch (_that) {
case _Ledger():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ledger value)?  $default,){
final _that = this;
switch (_that) {
case _Ledger() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerId,  String name,  String baseCurrencyCode,  DateTime createdAt,  DateTime updatedAt,  int transactionCount,  int categoryCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ledger() when $default != null:
return $default(_that.id,_that.ownerId,_that.name,_that.baseCurrencyCode,_that.createdAt,_that.updatedAt,_that.transactionCount,_that.categoryCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerId,  String name,  String baseCurrencyCode,  DateTime createdAt,  DateTime updatedAt,  int transactionCount,  int categoryCount)  $default,) {final _that = this;
switch (_that) {
case _Ledger():
return $default(_that.id,_that.ownerId,_that.name,_that.baseCurrencyCode,_that.createdAt,_that.updatedAt,_that.transactionCount,_that.categoryCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerId,  String name,  String baseCurrencyCode,  DateTime createdAt,  DateTime updatedAt,  int transactionCount,  int categoryCount)?  $default,) {final _that = this;
switch (_that) {
case _Ledger() when $default != null:
return $default(_that.id,_that.ownerId,_that.name,_that.baseCurrencyCode,_that.createdAt,_that.updatedAt,_that.transactionCount,_that.categoryCount);case _:
  return null;

}
}

}

/// @nodoc


class _Ledger implements Ledger {
  const _Ledger({required this.id, required this.ownerId, required this.name, required this.baseCurrencyCode, required this.createdAt, required this.updatedAt, this.transactionCount = 0, this.categoryCount = 0});
  

/// Unique ledger identifier (UUID).
@override final  String id;
/// Owner's Firebase Auth UID.
@override final  String ownerId;
/// Human-readable ledger name.
@override final  String name;
/// Three-letter ISO 4217 base currency code used for reporting.
@override final  String baseCurrencyCode;
/// Timestamp when the ledger was created.
@override final  DateTime createdAt;
/// Timestamp when the ledger was last updated.
@override final  DateTime updatedAt;
/// Total number of transactions recorded in this ledger.
@override@JsonKey() final  int transactionCount;
/// Total number of active categories belonging to this ledger.
@override@JsonKey() final  int categoryCount;

/// Create a copy of Ledger
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerCopyWith<_Ledger> get copyWith => __$LedgerCopyWithImpl<_Ledger>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ledger&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount)&&(identical(other.categoryCount, categoryCount) || other.categoryCount == categoryCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,name,baseCurrencyCode,createdAt,updatedAt,transactionCount,categoryCount);

@override
String toString() {
  return 'Ledger(id: $id, ownerId: $ownerId, name: $name, baseCurrencyCode: $baseCurrencyCode, createdAt: $createdAt, updatedAt: $updatedAt, transactionCount: $transactionCount, categoryCount: $categoryCount)';
}


}

/// @nodoc
abstract mixin class _$LedgerCopyWith<$Res> implements $LedgerCopyWith<$Res> {
  factory _$LedgerCopyWith(_Ledger value, $Res Function(_Ledger) _then) = __$LedgerCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerId, String name, String baseCurrencyCode, DateTime createdAt, DateTime updatedAt, int transactionCount, int categoryCount
});




}
/// @nodoc
class __$LedgerCopyWithImpl<$Res>
    implements _$LedgerCopyWith<$Res> {
  __$LedgerCopyWithImpl(this._self, this._then);

  final _Ledger _self;
  final $Res Function(_Ledger) _then;

/// Create a copy of Ledger
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? name = null,Object? baseCurrencyCode = null,Object? createdAt = null,Object? updatedAt = null,Object? transactionCount = null,Object? categoryCount = null,}) {
  return _then(_Ledger(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,categoryCount: null == categoryCount ? _self.categoryCount : categoryCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
