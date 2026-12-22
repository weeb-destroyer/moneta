// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Wallet {

/// Unique wallet identifier (UUID).
 String get id;/// Firebase Auth UID of the wallet owner.
 String get ownerId;/// Human-readable wallet name.
 String get name;/// Classification of the wallet.
 WalletType get type;/// Three-letter ISO 4217 currency code of this wallet.
 String get currencyCode;/// Initial balance stored in minor currency units.
 int get openingBalanceMinor;/// Current synchronized balance stored in minor currency units.
 int get currentBalanceMinor;/// Display ordering within its ledger.
 int get sortOrder;/// Whether this wallet is archived and hidden from new entries.
 bool get isArchived;/// Whether this wallet's balance is counted toward the total available balance on the Home screen.
 bool get includeInTotal;/// Timestamp when the wallet was created.
 DateTime get createdAt;/// Timestamp when the wallet was last updated.
 DateTime get updatedAt;/// Optional UI icon token.
 String? get icon;/// Optional hex display color.
 String? get color;/// Total number of transactions referencing this wallet as source or destination.
 int get transactionCount;
/// Create a copy of Wallet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletCopyWith<Wallet> get copyWith => _$WalletCopyWithImpl<Wallet>(this as Wallet, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Wallet&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.currentBalanceMinor, currentBalanceMinor) || other.currentBalanceMinor == currentBalanceMinor)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.includeInTotal, includeInTotal) || other.includeInTotal == includeInTotal)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,name,type,currencyCode,openingBalanceMinor,currentBalanceMinor,sortOrder,isArchived,includeInTotal,createdAt,updatedAt,icon,color,transactionCount);

@override
String toString() {
  return 'Wallet(id: $id, ownerId: $ownerId, name: $name, type: $type, currencyCode: $currencyCode, openingBalanceMinor: $openingBalanceMinor, currentBalanceMinor: $currentBalanceMinor, sortOrder: $sortOrder, isArchived: $isArchived, includeInTotal: $includeInTotal, createdAt: $createdAt, updatedAt: $updatedAt, icon: $icon, color: $color, transactionCount: $transactionCount)';
}


}

/// @nodoc
abstract mixin class $WalletCopyWith<$Res>  {
  factory $WalletCopyWith(Wallet value, $Res Function(Wallet) _then) = _$WalletCopyWithImpl;
@useResult
$Res call({
 String id, String ownerId, String name, WalletType type, String currencyCode, int openingBalanceMinor, int currentBalanceMinor, int sortOrder, bool isArchived, bool includeInTotal, DateTime createdAt, DateTime updatedAt, String? icon, String? color, int transactionCount
});




}
/// @nodoc
class _$WalletCopyWithImpl<$Res>
    implements $WalletCopyWith<$Res> {
  _$WalletCopyWithImpl(this._self, this._then);

  final Wallet _self;
  final $Res Function(Wallet) _then;

/// Create a copy of Wallet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? name = null,Object? type = null,Object? currencyCode = null,Object? openingBalanceMinor = null,Object? currentBalanceMinor = null,Object? sortOrder = null,Object? isArchived = null,Object? includeInTotal = null,Object? createdAt = null,Object? updatedAt = null,Object? icon = freezed,Object? color = freezed,Object? transactionCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WalletType,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,currentBalanceMinor: null == currentBalanceMinor ? _self.currentBalanceMinor : currentBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,includeInTotal: null == includeInTotal ? _self.includeInTotal : includeInTotal // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Wallet].
extension WalletPatterns on Wallet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Wallet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Wallet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Wallet value)  $default,){
final _that = this;
switch (_that) {
case _Wallet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Wallet value)?  $default,){
final _that = this;
switch (_that) {
case _Wallet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerId,  String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  int currentBalanceMinor,  int sortOrder,  bool isArchived,  bool includeInTotal,  DateTime createdAt,  DateTime updatedAt,  String? icon,  String? color,  int transactionCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Wallet() when $default != null:
return $default(_that.id,_that.ownerId,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.currentBalanceMinor,_that.sortOrder,_that.isArchived,_that.includeInTotal,_that.createdAt,_that.updatedAt,_that.icon,_that.color,_that.transactionCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerId,  String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  int currentBalanceMinor,  int sortOrder,  bool isArchived,  bool includeInTotal,  DateTime createdAt,  DateTime updatedAt,  String? icon,  String? color,  int transactionCount)  $default,) {final _that = this;
switch (_that) {
case _Wallet():
return $default(_that.id,_that.ownerId,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.currentBalanceMinor,_that.sortOrder,_that.isArchived,_that.includeInTotal,_that.createdAt,_that.updatedAt,_that.icon,_that.color,_that.transactionCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerId,  String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  int currentBalanceMinor,  int sortOrder,  bool isArchived,  bool includeInTotal,  DateTime createdAt,  DateTime updatedAt,  String? icon,  String? color,  int transactionCount)?  $default,) {final _that = this;
switch (_that) {
case _Wallet() when $default != null:
return $default(_that.id,_that.ownerId,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.currentBalanceMinor,_that.sortOrder,_that.isArchived,_that.includeInTotal,_that.createdAt,_that.updatedAt,_that.icon,_that.color,_that.transactionCount);case _:
  return null;

}
}

}

/// @nodoc


class _Wallet implements Wallet {
  const _Wallet({required this.id, required this.ownerId, required this.name, required this.type, required this.currencyCode, required this.openingBalanceMinor, required this.currentBalanceMinor, required this.sortOrder, required this.isArchived, this.includeInTotal = true, required this.createdAt, required this.updatedAt, this.icon, this.color, this.transactionCount = 0});
  

/// Unique wallet identifier (UUID).
@override final  String id;
/// Firebase Auth UID of the wallet owner.
@override final  String ownerId;
/// Human-readable wallet name.
@override final  String name;
/// Classification of the wallet.
@override final  WalletType type;
/// Three-letter ISO 4217 currency code of this wallet.
@override final  String currencyCode;
/// Initial balance stored in minor currency units.
@override final  int openingBalanceMinor;
/// Current synchronized balance stored in minor currency units.
@override final  int currentBalanceMinor;
/// Display ordering within its ledger.
@override final  int sortOrder;
/// Whether this wallet is archived and hidden from new entries.
@override final  bool isArchived;
/// Whether this wallet's balance is counted toward the total available balance on the Home screen.
@override@JsonKey() final  bool includeInTotal;
/// Timestamp when the wallet was created.
@override final  DateTime createdAt;
/// Timestamp when the wallet was last updated.
@override final  DateTime updatedAt;
/// Optional UI icon token.
@override final  String? icon;
/// Optional hex display color.
@override final  String? color;
/// Total number of transactions referencing this wallet as source or destination.
@override@JsonKey() final  int transactionCount;

/// Create a copy of Wallet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletCopyWith<_Wallet> get copyWith => __$WalletCopyWithImpl<_Wallet>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Wallet&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.currentBalanceMinor, currentBalanceMinor) || other.currentBalanceMinor == currentBalanceMinor)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.includeInTotal, includeInTotal) || other.includeInTotal == includeInTotal)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,name,type,currencyCode,openingBalanceMinor,currentBalanceMinor,sortOrder,isArchived,includeInTotal,createdAt,updatedAt,icon,color,transactionCount);

@override
String toString() {
  return 'Wallet(id: $id, ownerId: $ownerId, name: $name, type: $type, currencyCode: $currencyCode, openingBalanceMinor: $openingBalanceMinor, currentBalanceMinor: $currentBalanceMinor, sortOrder: $sortOrder, isArchived: $isArchived, includeInTotal: $includeInTotal, createdAt: $createdAt, updatedAt: $updatedAt, icon: $icon, color: $color, transactionCount: $transactionCount)';
}


}

/// @nodoc
abstract mixin class _$WalletCopyWith<$Res> implements $WalletCopyWith<$Res> {
  factory _$WalletCopyWith(_Wallet value, $Res Function(_Wallet) _then) = __$WalletCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerId, String name, WalletType type, String currencyCode, int openingBalanceMinor, int currentBalanceMinor, int sortOrder, bool isArchived, bool includeInTotal, DateTime createdAt, DateTime updatedAt, String? icon, String? color, int transactionCount
});




}
/// @nodoc
class __$WalletCopyWithImpl<$Res>
    implements _$WalletCopyWith<$Res> {
  __$WalletCopyWithImpl(this._self, this._then);

  final _Wallet _self;
  final $Res Function(_Wallet) _then;

/// Create a copy of Wallet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? name = null,Object? type = null,Object? currencyCode = null,Object? openingBalanceMinor = null,Object? currentBalanceMinor = null,Object? sortOrder = null,Object? isArchived = null,Object? includeInTotal = null,Object? createdAt = null,Object? updatedAt = null,Object? icon = freezed,Object? color = freezed,Object? transactionCount = null,}) {
  return _then(_Wallet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WalletType,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,currentBalanceMinor: null == currentBalanceMinor ? _self.currentBalanceMinor : currentBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,includeInTotal: null == includeInTotal ? _self.includeInTotal : includeInTotal // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
