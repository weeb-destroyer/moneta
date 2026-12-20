// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ledger_api_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransactionCountDto {

/// Aggregated number of related transactions.
 int get count;
/// Create a copy of TransactionCountDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCountDtoCopyWith<TransactionCountDto> get copyWith => _$TransactionCountDtoCopyWithImpl<TransactionCountDto>(this as TransactionCountDto, _$identity);

  /// Serializes this TransactionCountDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionCountDto&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,count);

@override
String toString() {
  return 'TransactionCountDto(count: $count)';
}


}

/// @nodoc
abstract mixin class $TransactionCountDtoCopyWith<$Res>  {
  factory $TransactionCountDtoCopyWith(TransactionCountDto value, $Res Function(TransactionCountDto) _then) = _$TransactionCountDtoCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$TransactionCountDtoCopyWithImpl<$Res>
    implements $TransactionCountDtoCopyWith<$Res> {
  _$TransactionCountDtoCopyWithImpl(this._self, this._then);

  final TransactionCountDto _self;
  final $Res Function(TransactionCountDto) _then;

/// Create a copy of TransactionCountDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? count = null,}) {
  return _then(_self.copyWith(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionCountDto].
extension TransactionCountDtoPatterns on TransactionCountDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionCountDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionCountDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionCountDto value)  $default,){
final _that = this;
switch (_that) {
case _TransactionCountDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionCountDto value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionCountDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionCountDto() when $default != null:
return $default(_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int count)  $default,) {final _that = this;
switch (_that) {
case _TransactionCountDto():
return $default(_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int count)?  $default,) {final _that = this;
switch (_that) {
case _TransactionCountDto() when $default != null:
return $default(_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionCountDto implements TransactionCountDto {
  const _TransactionCountDto({this.count = 0});
  factory _TransactionCountDto.fromJson(Map<String, dynamic> json) => _$TransactionCountDtoFromJson(json);

/// Aggregated number of related transactions.
@override@JsonKey() final  int count;

/// Create a copy of TransactionCountDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCountDtoCopyWith<_TransactionCountDto> get copyWith => __$TransactionCountDtoCopyWithImpl<_TransactionCountDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionCountDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionCountDto&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,count);

@override
String toString() {
  return 'TransactionCountDto(count: $count)';
}


}

/// @nodoc
abstract mixin class _$TransactionCountDtoCopyWith<$Res> implements $TransactionCountDtoCopyWith<$Res> {
  factory _$TransactionCountDtoCopyWith(_TransactionCountDto value, $Res Function(_TransactionCountDto) _then) = __$TransactionCountDtoCopyWithImpl;
@override @useResult
$Res call({
 int count
});




}
/// @nodoc
class __$TransactionCountDtoCopyWithImpl<$Res>
    implements _$TransactionCountDtoCopyWith<$Res> {
  __$TransactionCountDtoCopyWithImpl(this._self, this._then);

  final _TransactionCountDto _self;
  final $Res Function(_TransactionCountDto) _then;

/// Create a copy of TransactionCountDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(_TransactionCountDto(
count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$LedgerDto {

/// Unique ledger UUID.
 String get id;/// Owner's Firebase Auth UID.
@JsonKey(name: 'owner_id') String get ownerId;/// Display name of the ledger.
 String get name;/// Three-letter ISO 4217 base currency code.
@JsonKey(name: 'base_currency_code') String get baseCurrencyCode;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Last update timestamp.
@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Embedded PostgREST aggregate list for related transactions.
 List<TransactionCountDto> get transactions;/// Embedded PostgREST aggregate list for related active categories.
 List<TransactionCountDto> get categories;
/// Create a copy of LedgerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LedgerDtoCopyWith<LedgerDto> get copyWith => _$LedgerDtoCopyWithImpl<LedgerDto>(this as LedgerDto, _$identity);

  /// Serializes this LedgerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LedgerDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.transactions, transactions)&&const DeepCollectionEquality().equals(other.categories, categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ownerId,name,baseCurrencyCode,createdAt,updatedAt,const DeepCollectionEquality().hash(transactions),const DeepCollectionEquality().hash(categories));

@override
String toString() {
  return 'LedgerDto(id: $id, ownerId: $ownerId, name: $name, baseCurrencyCode: $baseCurrencyCode, createdAt: $createdAt, updatedAt: $updatedAt, transactions: $transactions, categories: $categories)';
}


}

/// @nodoc
abstract mixin class $LedgerDtoCopyWith<$Res>  {
  factory $LedgerDtoCopyWith(LedgerDto value, $Res Function(LedgerDto) _then) = _$LedgerDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'owner_id') String ownerId, String name,@JsonKey(name: 'base_currency_code') String baseCurrencyCode,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, List<TransactionCountDto> transactions, List<TransactionCountDto> categories
});




}
/// @nodoc
class _$LedgerDtoCopyWithImpl<$Res>
    implements $LedgerDtoCopyWith<$Res> {
  _$LedgerDtoCopyWithImpl(this._self, this._then);

  final LedgerDto _self;
  final $Res Function(LedgerDto) _then;

/// Create a copy of LedgerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? name = null,Object? baseCurrencyCode = null,Object? createdAt = null,Object? updatedAt = null,Object? transactions = null,Object? categories = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactions: null == transactions ? _self.transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<TransactionCountDto>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<TransactionCountDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [LedgerDto].
extension LedgerDtoPatterns on LedgerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LedgerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LedgerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LedgerDto value)  $default,){
final _that = this;
switch (_that) {
case _LedgerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LedgerDto value)?  $default,){
final _that = this;
switch (_that) {
case _LedgerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'owner_id')  String ownerId,  String name, @JsonKey(name: 'base_currency_code')  String baseCurrencyCode, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  List<TransactionCountDto> transactions,  List<TransactionCountDto> categories)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LedgerDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.name,_that.baseCurrencyCode,_that.createdAt,_that.updatedAt,_that.transactions,_that.categories);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'owner_id')  String ownerId,  String name, @JsonKey(name: 'base_currency_code')  String baseCurrencyCode, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  List<TransactionCountDto> transactions,  List<TransactionCountDto> categories)  $default,) {final _that = this;
switch (_that) {
case _LedgerDto():
return $default(_that.id,_that.ownerId,_that.name,_that.baseCurrencyCode,_that.createdAt,_that.updatedAt,_that.transactions,_that.categories);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'owner_id')  String ownerId,  String name, @JsonKey(name: 'base_currency_code')  String baseCurrencyCode, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  List<TransactionCountDto> transactions,  List<TransactionCountDto> categories)?  $default,) {final _that = this;
switch (_that) {
case _LedgerDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.name,_that.baseCurrencyCode,_that.createdAt,_that.updatedAt,_that.transactions,_that.categories);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LedgerDto implements LedgerDto {
  const _LedgerDto({required this.id, @JsonKey(name: 'owner_id') required this.ownerId, required this.name, @JsonKey(name: 'base_currency_code') required this.baseCurrencyCode, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, final  List<TransactionCountDto> transactions = const <TransactionCountDto>[], final  List<TransactionCountDto> categories = const <TransactionCountDto>[]}): _transactions = transactions,_categories = categories;
  factory _LedgerDto.fromJson(Map<String, dynamic> json) => _$LedgerDtoFromJson(json);

/// Unique ledger UUID.
@override final  String id;
/// Owner's Firebase Auth UID.
@override@JsonKey(name: 'owner_id') final  String ownerId;
/// Display name of the ledger.
@override final  String name;
/// Three-letter ISO 4217 base currency code.
@override@JsonKey(name: 'base_currency_code') final  String baseCurrencyCode;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Last update timestamp.
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Embedded PostgREST aggregate list for related transactions.
 final  List<TransactionCountDto> _transactions;
/// Embedded PostgREST aggregate list for related transactions.
@override@JsonKey() List<TransactionCountDto> get transactions {
  if (_transactions is EqualUnmodifiableListView) return _transactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transactions);
}

/// Embedded PostgREST aggregate list for related active categories.
 final  List<TransactionCountDto> _categories;
/// Embedded PostgREST aggregate list for related active categories.
@override@JsonKey() List<TransactionCountDto> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}


/// Create a copy of LedgerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerDtoCopyWith<_LedgerDto> get copyWith => __$LedgerDtoCopyWithImpl<_LedgerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LedgerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other._transactions, _transactions)&&const DeepCollectionEquality().equals(other._categories, _categories));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ownerId,name,baseCurrencyCode,createdAt,updatedAt,const DeepCollectionEquality().hash(_transactions),const DeepCollectionEquality().hash(_categories));

@override
String toString() {
  return 'LedgerDto(id: $id, ownerId: $ownerId, name: $name, baseCurrencyCode: $baseCurrencyCode, createdAt: $createdAt, updatedAt: $updatedAt, transactions: $transactions, categories: $categories)';
}


}

/// @nodoc
abstract mixin class _$LedgerDtoCopyWith<$Res> implements $LedgerDtoCopyWith<$Res> {
  factory _$LedgerDtoCopyWith(_LedgerDto value, $Res Function(_LedgerDto) _then) = __$LedgerDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'owner_id') String ownerId, String name,@JsonKey(name: 'base_currency_code') String baseCurrencyCode,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, List<TransactionCountDto> transactions, List<TransactionCountDto> categories
});




}
/// @nodoc
class __$LedgerDtoCopyWithImpl<$Res>
    implements _$LedgerDtoCopyWith<$Res> {
  __$LedgerDtoCopyWithImpl(this._self, this._then);

  final _LedgerDto _self;
  final $Res Function(_LedgerDto) _then;

/// Create a copy of LedgerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? name = null,Object? baseCurrencyCode = null,Object? createdAt = null,Object? updatedAt = null,Object? transactions = null,Object? categories = null,}) {
  return _then(_LedgerDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactions: null == transactions ? _self._transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<TransactionCountDto>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<TransactionCountDto>,
  ));
}


}

// dart format on
