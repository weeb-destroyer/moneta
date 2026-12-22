// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Transaction {

/// Unique transaction identifier (UUID).
 String get id;/// Owning ledger identifier (UUID).
 String get ledgerId;/// Financial direction of this entry (`expense`, `income`, or `transfer`).
 TransactionType get type;/// Cash-basis timestamp when money moved into or out of the wallet.
 DateTime get transactedAt;/// Accrual-basis timestamp when the underlying activity occurred.
 DateTime get incurredAt;/// Source wallet identifier (UUID).
 String get walletId;/// Positive transaction amount in minor units of [currencyCode].
 int get amountMinor;/// Three-letter ISO 4217 currency code matching the source wallet.
 String get currencyCode;/// Snapshot exchange rate from [currencyCode] to the ledger's base currency.
 double get exchangeRate;/// Positive transaction amount converted to minor units of the ledger's base currency.
 int get baseAmountMinor;/// Firebase Auth UID of the user who created this transaction.
 String get createdBy;/// Timestamp when the record was inserted.
 DateTime get createdAt;/// Timestamp when the record was last updated.
 DateTime get updatedAt;/// Category identifier for `expense` and `income` transactions (`null` for `transfer`).
 String? get categoryId;/// Destination wallet identifier for `transfer` transactions (`null` for `expense` and `income`).
 String? get destinationWalletId;/// Positive received amount in minor units of [destinationCurrencyCode] for `transfer` transactions.
 int? get destinationAmountMinor;/// Three-letter ISO 4217 currency code of the destination wallet for `transfer` transactions.
 String? get destinationCurrencyCode;/// Optional short human-readable description of the transaction.
 String? get description;/// Optional free-form user note.
 String? get note;/// Optional grouping identifier linking related entries (such as principal and interest repayments).
 String? get groupId;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupId, groupId) || other.groupId == groupId));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,createdBy,createdAt,updatedAt,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,groupId]);

@override
String toString() {
  return 'Transaction(id: $id, ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, groupId: $groupId)';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id, String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String createdBy, DateTime createdAt, DateTime updatedAt, String? categoryId, String? destinationWalletId, int? destinationAmountMinor, String? destinationCurrencyCode, String? description, String? note, String? groupId
});




}
/// @nodoc
class _$TransactionCopyWithImpl<$Res>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._self, this._then);

  final Transaction _self;
  final $Res Function(Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? createdBy = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? groupId = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Transaction].
extension TransactionPatterns on Transaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Transaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Transaction value)  $default,){
final _that = this;
switch (_that) {
case _Transaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Transaction value)?  $default,){
final _that = this;
switch (_that) {
case _Transaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String createdBy,  DateTime createdAt,  DateTime updatedAt,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  String? groupId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String createdBy,  DateTime createdAt,  DateTime updatedAt,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  String? groupId)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String createdBy,  DateTime createdAt,  DateTime updatedAt,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  String? groupId)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId);case _:
  return null;

}
}

}

/// @nodoc


class _Transaction implements Transaction {
  const _Transaction({required this.id, required this.ledgerId, required this.type, required this.transactedAt, required this.incurredAt, required this.walletId, required this.amountMinor, required this.currencyCode, required this.exchangeRate, required this.baseAmountMinor, required this.createdBy, required this.createdAt, required this.updatedAt, this.categoryId, this.destinationWalletId, this.destinationAmountMinor, this.destinationCurrencyCode, this.description, this.note, this.groupId});
  

/// Unique transaction identifier (UUID).
@override final  String id;
/// Owning ledger identifier (UUID).
@override final  String ledgerId;
/// Financial direction of this entry (`expense`, `income`, or `transfer`).
@override final  TransactionType type;
/// Cash-basis timestamp when money moved into or out of the wallet.
@override final  DateTime transactedAt;
/// Accrual-basis timestamp when the underlying activity occurred.
@override final  DateTime incurredAt;
/// Source wallet identifier (UUID).
@override final  String walletId;
/// Positive transaction amount in minor units of [currencyCode].
@override final  int amountMinor;
/// Three-letter ISO 4217 currency code matching the source wallet.
@override final  String currencyCode;
/// Snapshot exchange rate from [currencyCode] to the ledger's base currency.
@override final  double exchangeRate;
/// Positive transaction amount converted to minor units of the ledger's base currency.
@override final  int baseAmountMinor;
/// Firebase Auth UID of the user who created this transaction.
@override final  String createdBy;
/// Timestamp when the record was inserted.
@override final  DateTime createdAt;
/// Timestamp when the record was last updated.
@override final  DateTime updatedAt;
/// Category identifier for `expense` and `income` transactions (`null` for `transfer`).
@override final  String? categoryId;
/// Destination wallet identifier for `transfer` transactions (`null` for `expense` and `income`).
@override final  String? destinationWalletId;
/// Positive received amount in minor units of [destinationCurrencyCode] for `transfer` transactions.
@override final  int? destinationAmountMinor;
/// Three-letter ISO 4217 currency code of the destination wallet for `transfer` transactions.
@override final  String? destinationCurrencyCode;
/// Optional short human-readable description of the transaction.
@override final  String? description;
/// Optional free-form user note.
@override final  String? note;
/// Optional grouping identifier linking related entries (such as principal and interest repayments).
@override final  String? groupId;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupId, groupId) || other.groupId == groupId));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,createdBy,createdAt,updatedAt,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,groupId]);

@override
String toString() {
  return 'Transaction(id: $id, ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, groupId: $groupId)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String createdBy, DateTime createdAt, DateTime updatedAt, String? categoryId, String? destinationWalletId, int? destinationAmountMinor, String? destinationCurrencyCode, String? description, String? note, String? groupId
});




}
/// @nodoc
class __$TransactionCopyWithImpl<$Res>
    implements _$TransactionCopyWith<$Res> {
  __$TransactionCopyWithImpl(this._self, this._then);

  final _Transaction _self;
  final $Res Function(_Transaction) _then;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? createdBy = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? groupId = freezed,}) {
  return _then(_Transaction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
