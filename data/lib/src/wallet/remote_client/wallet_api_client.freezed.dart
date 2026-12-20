// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet_api_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WalletDto {

/// Unique wallet UUID.
 String get id;/// Owning ledger UUID.
@JsonKey(name: 'ledger_id') String get ledgerId;/// Human-readable wallet name.
 String get name;/// Backend wallet type code (`cash`, `bank`, `e_wallet`, `credit_card`, `savings`).
 String get type;/// Three-letter ISO 4217 currency code.
@JsonKey(name: 'currency_code') String get currencyCode;/// Initial balance in minor units.
@JsonKey(name: 'opening_balance_minor') int get openingBalanceMinor;/// Current synchronized balance in minor units.
@JsonKey(name: 'current_balance_minor') int get currentBalanceMinor;/// Display sort order.
@JsonKey(name: 'sort_order') int get sortOrder;/// Whether this wallet is archived.
@JsonKey(name: 'is_archived') bool get isArchived;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Last update timestamp.
@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Optional UI icon token.
 String? get icon;/// Optional hex display color.
 String? get color;
/// Create a copy of WalletDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletDtoCopyWith<WalletDto> get copyWith => _$WalletDtoCopyWithImpl<WalletDto>(this as WalletDto, _$identity);

  /// Serializes this WalletDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.currentBalanceMinor, currentBalanceMinor) || other.currentBalanceMinor == currentBalanceMinor)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ledgerId,name,type,currencyCode,openingBalanceMinor,currentBalanceMinor,sortOrder,isArchived,createdAt,updatedAt,icon,color);

@override
String toString() {
  return 'WalletDto(id: $id, ledgerId: $ledgerId, name: $name, type: $type, currencyCode: $currencyCode, openingBalanceMinor: $openingBalanceMinor, currentBalanceMinor: $currentBalanceMinor, sortOrder: $sortOrder, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class $WalletDtoCopyWith<$Res>  {
  factory $WalletDtoCopyWith(WalletDto value, $Res Function(WalletDto) _then) = _$WalletDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'ledger_id') String ledgerId, String name, String type,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'opening_balance_minor') int openingBalanceMinor,@JsonKey(name: 'current_balance_minor') int currentBalanceMinor,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, String? icon, String? color
});




}
/// @nodoc
class _$WalletDtoCopyWithImpl<$Res>
    implements $WalletDtoCopyWith<$Res> {
  _$WalletDtoCopyWithImpl(this._self, this._then);

  final WalletDto _self;
  final $Res Function(WalletDto) _then;

/// Create a copy of WalletDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ledgerId = null,Object? name = null,Object? type = null,Object? currencyCode = null,Object? openingBalanceMinor = null,Object? currentBalanceMinor = null,Object? sortOrder = null,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? icon = freezed,Object? color = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,currentBalanceMinor: null == currentBalanceMinor ? _self.currentBalanceMinor : currentBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WalletDto].
extension WalletDtoPatterns on WalletDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalletDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalletDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalletDto value)  $default,){
final _that = this;
switch (_that) {
case _WalletDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalletDto value)?  $default,){
final _that = this;
switch (_that) {
case _WalletDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String name,  String type, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'opening_balance_minor')  int openingBalanceMinor, @JsonKey(name: 'current_balance_minor')  int currentBalanceMinor, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  String? icon,  String? color)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalletDto() when $default != null:
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.currentBalanceMinor,_that.sortOrder,_that.isArchived,_that.createdAt,_that.updatedAt,_that.icon,_that.color);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String name,  String type, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'opening_balance_minor')  int openingBalanceMinor, @JsonKey(name: 'current_balance_minor')  int currentBalanceMinor, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  String? icon,  String? color)  $default,) {final _that = this;
switch (_that) {
case _WalletDto():
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.currentBalanceMinor,_that.sortOrder,_that.isArchived,_that.createdAt,_that.updatedAt,_that.icon,_that.color);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String name,  String type, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'opening_balance_minor')  int openingBalanceMinor, @JsonKey(name: 'current_balance_minor')  int currentBalanceMinor, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  String? icon,  String? color)?  $default,) {final _that = this;
switch (_that) {
case _WalletDto() when $default != null:
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.currentBalanceMinor,_that.sortOrder,_that.isArchived,_that.createdAt,_that.updatedAt,_that.icon,_that.color);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WalletDto implements WalletDto {
  const _WalletDto({required this.id, @JsonKey(name: 'ledger_id') required this.ledgerId, required this.name, required this.type, @JsonKey(name: 'currency_code') required this.currencyCode, @JsonKey(name: 'opening_balance_minor') required this.openingBalanceMinor, @JsonKey(name: 'current_balance_minor') required this.currentBalanceMinor, @JsonKey(name: 'sort_order') required this.sortOrder, @JsonKey(name: 'is_archived') required this.isArchived, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, this.icon, this.color});
  factory _WalletDto.fromJson(Map<String, dynamic> json) => _$WalletDtoFromJson(json);

/// Unique wallet UUID.
@override final  String id;
/// Owning ledger UUID.
@override@JsonKey(name: 'ledger_id') final  String ledgerId;
/// Human-readable wallet name.
@override final  String name;
/// Backend wallet type code (`cash`, `bank`, `e_wallet`, `credit_card`, `savings`).
@override final  String type;
/// Three-letter ISO 4217 currency code.
@override@JsonKey(name: 'currency_code') final  String currencyCode;
/// Initial balance in minor units.
@override@JsonKey(name: 'opening_balance_minor') final  int openingBalanceMinor;
/// Current synchronized balance in minor units.
@override@JsonKey(name: 'current_balance_minor') final  int currentBalanceMinor;
/// Display sort order.
@override@JsonKey(name: 'sort_order') final  int sortOrder;
/// Whether this wallet is archived.
@override@JsonKey(name: 'is_archived') final  bool isArchived;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Last update timestamp.
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Optional UI icon token.
@override final  String? icon;
/// Optional hex display color.
@override final  String? color;

/// Create a copy of WalletDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletDtoCopyWith<_WalletDto> get copyWith => __$WalletDtoCopyWithImpl<_WalletDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WalletDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalletDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.currentBalanceMinor, currentBalanceMinor) || other.currentBalanceMinor == currentBalanceMinor)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ledgerId,name,type,currencyCode,openingBalanceMinor,currentBalanceMinor,sortOrder,isArchived,createdAt,updatedAt,icon,color);

@override
String toString() {
  return 'WalletDto(id: $id, ledgerId: $ledgerId, name: $name, type: $type, currencyCode: $currencyCode, openingBalanceMinor: $openingBalanceMinor, currentBalanceMinor: $currentBalanceMinor, sortOrder: $sortOrder, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class _$WalletDtoCopyWith<$Res> implements $WalletDtoCopyWith<$Res> {
  factory _$WalletDtoCopyWith(_WalletDto value, $Res Function(_WalletDto) _then) = __$WalletDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'ledger_id') String ledgerId, String name, String type,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'opening_balance_minor') int openingBalanceMinor,@JsonKey(name: 'current_balance_minor') int currentBalanceMinor,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, String? icon, String? color
});




}
/// @nodoc
class __$WalletDtoCopyWithImpl<$Res>
    implements _$WalletDtoCopyWith<$Res> {
  __$WalletDtoCopyWithImpl(this._self, this._then);

  final _WalletDto _self;
  final $Res Function(_WalletDto) _then;

/// Create a copy of WalletDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ledgerId = null,Object? name = null,Object? type = null,Object? currencyCode = null,Object? openingBalanceMinor = null,Object? currentBalanceMinor = null,Object? sortOrder = null,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? icon = freezed,Object? color = freezed,}) {
  return _then(_WalletDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,currentBalanceMinor: null == currentBalanceMinor ? _self.currentBalanceMinor : currentBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
