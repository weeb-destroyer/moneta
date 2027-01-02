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
 String? get groupId;/// Optional identifiers of contacts tagged on this `expense` or `income` transaction.
 List<String> get contactIds;/// Optional counterparty contact identifier when this transaction originates or settles a debt.
 String? get debtContactId;/// Optional counterparty contact display name when this transaction originates or settles a debt.
 String? get debtContactName;/// Optional scheduled reminder date attached to this `expense` transaction.
 DateTime? get reminderAt;/// Optional title of the scheduled reminder attached to this `expense` transaction.
 String? get reminderTitle;/// Optional status of the scheduled reminder attached to this `expense` transaction.
 ReminderStatus? get reminderStatus;
/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCopyWith<Transaction> get copyWith => _$TransactionCopyWithImpl<Transaction>(this as Transaction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&const DeepCollectionEquality().equals(other.contactIds, contactIds)&&(identical(other.debtContactId, debtContactId) || other.debtContactId == debtContactId)&&(identical(other.debtContactName, debtContactName) || other.debtContactName == debtContactName)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderTitle, reminderTitle) || other.reminderTitle == reminderTitle)&&(identical(other.reminderStatus, reminderStatus) || other.reminderStatus == reminderStatus));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,createdBy,createdAt,updatedAt,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,groupId,const DeepCollectionEquality().hash(contactIds),debtContactId,debtContactName,reminderAt,reminderTitle,reminderStatus]);

@override
String toString() {
  return 'Transaction(id: $id, ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, groupId: $groupId, contactIds: $contactIds, debtContactId: $debtContactId, debtContactName: $debtContactName, reminderAt: $reminderAt, reminderTitle: $reminderTitle, reminderStatus: $reminderStatus)';
}


}

/// @nodoc
abstract mixin class $TransactionCopyWith<$Res>  {
  factory $TransactionCopyWith(Transaction value, $Res Function(Transaction) _then) = _$TransactionCopyWithImpl;
@useResult
$Res call({
 String id, String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String createdBy, DateTime createdAt, DateTime updatedAt, String? categoryId, String? destinationWalletId, int? destinationAmountMinor, String? destinationCurrencyCode, String? description, String? note, String? groupId, List<String> contactIds, String? debtContactId, String? debtContactName, DateTime? reminderAt, String? reminderTitle, ReminderStatus? reminderStatus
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? createdBy = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? groupId = freezed,Object? contactIds = null,Object? debtContactId = freezed,Object? debtContactName = freezed,Object? reminderAt = freezed,Object? reminderTitle = freezed,Object? reminderStatus = freezed,}) {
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
as String?,contactIds: null == contactIds ? _self.contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,debtContactId: freezed == debtContactId ? _self.debtContactId : debtContactId // ignore: cast_nullable_to_non_nullable
as String?,debtContactName: freezed == debtContactName ? _self.debtContactName : debtContactName // ignore: cast_nullable_to_non_nullable
as String?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTitle: freezed == reminderTitle ? _self.reminderTitle : reminderTitle // ignore: cast_nullable_to_non_nullable
as String?,reminderStatus: freezed == reminderStatus ? _self.reminderStatus : reminderStatus // ignore: cast_nullable_to_non_nullable
as ReminderStatus?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String createdBy,  DateTime createdAt,  DateTime updatedAt,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  String? groupId,  List<String> contactIds,  String? debtContactId,  String? debtContactName,  DateTime? reminderAt,  String? reminderTitle,  ReminderStatus? reminderStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId,_that.contactIds,_that.debtContactId,_that.debtContactName,_that.reminderAt,_that.reminderTitle,_that.reminderStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String createdBy,  DateTime createdAt,  DateTime updatedAt,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  String? groupId,  List<String> contactIds,  String? debtContactId,  String? debtContactName,  DateTime? reminderAt,  String? reminderTitle,  ReminderStatus? reminderStatus)  $default,) {final _that = this;
switch (_that) {
case _Transaction():
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId,_that.contactIds,_that.debtContactId,_that.debtContactName,_that.reminderAt,_that.reminderTitle,_that.reminderStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String createdBy,  DateTime createdAt,  DateTime updatedAt,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  String? groupId,  List<String> contactIds,  String? debtContactId,  String? debtContactName,  DateTime? reminderAt,  String? reminderTitle,  ReminderStatus? reminderStatus)?  $default,) {final _that = this;
switch (_that) {
case _Transaction() when $default != null:
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId,_that.contactIds,_that.debtContactId,_that.debtContactName,_that.reminderAt,_that.reminderTitle,_that.reminderStatus);case _:
  return null;

}
}

}

/// @nodoc


class _Transaction implements Transaction {
  const _Transaction({required this.id, required this.ledgerId, required this.type, required this.transactedAt, required this.incurredAt, required this.walletId, required this.amountMinor, required this.currencyCode, required this.exchangeRate, required this.baseAmountMinor, required this.createdBy, required this.createdAt, required this.updatedAt, this.categoryId, this.destinationWalletId, this.destinationAmountMinor, this.destinationCurrencyCode, this.description, this.note, this.groupId, final  List<String> contactIds = const <String>[], this.debtContactId, this.debtContactName, this.reminderAt, this.reminderTitle, this.reminderStatus}): _contactIds = contactIds;
  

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
/// Optional identifiers of contacts tagged on this `expense` or `income` transaction.
 final  List<String> _contactIds;
/// Optional identifiers of contacts tagged on this `expense` or `income` transaction.
@override@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

/// Optional counterparty contact identifier when this transaction originates or settles a debt.
@override final  String? debtContactId;
/// Optional counterparty contact display name when this transaction originates or settles a debt.
@override final  String? debtContactName;
/// Optional scheduled reminder date attached to this `expense` transaction.
@override final  DateTime? reminderAt;
/// Optional title of the scheduled reminder attached to this `expense` transaction.
@override final  String? reminderTitle;
/// Optional status of the scheduled reminder attached to this `expense` transaction.
@override final  ReminderStatus? reminderStatus;

/// Create a copy of Transaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCopyWith<_Transaction> get copyWith => __$TransactionCopyWithImpl<_Transaction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Transaction&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds)&&(identical(other.debtContactId, debtContactId) || other.debtContactId == debtContactId)&&(identical(other.debtContactName, debtContactName) || other.debtContactName == debtContactName)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderTitle, reminderTitle) || other.reminderTitle == reminderTitle)&&(identical(other.reminderStatus, reminderStatus) || other.reminderStatus == reminderStatus));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,createdBy,createdAt,updatedAt,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,groupId,const DeepCollectionEquality().hash(_contactIds),debtContactId,debtContactName,reminderAt,reminderTitle,reminderStatus]);

@override
String toString() {
  return 'Transaction(id: $id, ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, groupId: $groupId, contactIds: $contactIds, debtContactId: $debtContactId, debtContactName: $debtContactName, reminderAt: $reminderAt, reminderTitle: $reminderTitle, reminderStatus: $reminderStatus)';
}


}

/// @nodoc
abstract mixin class _$TransactionCopyWith<$Res> implements $TransactionCopyWith<$Res> {
  factory _$TransactionCopyWith(_Transaction value, $Res Function(_Transaction) _then) = __$TransactionCopyWithImpl;
@override @useResult
$Res call({
 String id, String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String createdBy, DateTime createdAt, DateTime updatedAt, String? categoryId, String? destinationWalletId, int? destinationAmountMinor, String? destinationCurrencyCode, String? description, String? note, String? groupId, List<String> contactIds, String? debtContactId, String? debtContactName, DateTime? reminderAt, String? reminderTitle, ReminderStatus? reminderStatus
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? createdBy = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? groupId = freezed,Object? contactIds = null,Object? debtContactId = freezed,Object? debtContactName = freezed,Object? reminderAt = freezed,Object? reminderTitle = freezed,Object? reminderStatus = freezed,}) {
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
as String?,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,debtContactId: freezed == debtContactId ? _self.debtContactId : debtContactId // ignore: cast_nullable_to_non_nullable
as String?,debtContactName: freezed == debtContactName ? _self.debtContactName : debtContactName // ignore: cast_nullable_to_non_nullable
as String?,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTitle: freezed == reminderTitle ? _self.reminderTitle : reminderTitle // ignore: cast_nullable_to_non_nullable
as String?,reminderStatus: freezed == reminderStatus ? _self.reminderStatus : reminderStatus // ignore: cast_nullable_to_non_nullable
as ReminderStatus?,
  ));
}


}

/// @nodoc
mixin _$TransactionImportItem {

/// Owning ledger identifier (UUID).
 String get ledgerId;/// Financial direction of this entry (`expense` or `income`).
 TransactionType get type;/// Cash-basis timestamp when money moved into or out of the wallet.
 DateTime get transactedAt;/// Accrual-basis timestamp when the underlying activity occurred.
 DateTime get incurredAt;/// Source wallet identifier (UUID).
 String get walletId;/// Positive transaction amount in minor units of [currencyCode].
 int get amountMinor;/// Three-letter ISO 4217 currency code matching the source wallet.
 String get currencyCode;/// Positive transaction amount in minor units of the ledger's base currency.
 int get baseAmountMinor;/// Category identifier (UUID) belonging to [ledgerId] and matching [type].
 String get categoryId;/// Optional short human-readable description of the transaction.
 String? get description;/// Optional free-form user note.
 String? get note;/// Optional identifiers of contacts tagged on this transaction.
 List<String> get contactIds;
/// Create a copy of TransactionImportItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionImportItemCopyWith<TransactionImportItem> get copyWith => _$TransactionImportItemCopyWithImpl<TransactionImportItem>(this as TransactionImportItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionImportItem&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.contactIds, contactIds));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,baseAmountMinor,categoryId,description,note,const DeepCollectionEquality().hash(contactIds));

@override
String toString() {
  return 'TransactionImportItem(ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, description: $description, note: $note, contactIds: $contactIds)';
}


}

/// @nodoc
abstract mixin class $TransactionImportItemCopyWith<$Res>  {
  factory $TransactionImportItemCopyWith(TransactionImportItem value, $Res Function(TransactionImportItem) _then) = _$TransactionImportItemCopyWithImpl;
@useResult
$Res call({
 String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, int baseAmountMinor, String categoryId, String? description, String? note, List<String> contactIds
});




}
/// @nodoc
class _$TransactionImportItemCopyWithImpl<$Res>
    implements $TransactionImportItemCopyWith<$Res> {
  _$TransactionImportItemCopyWithImpl(this._self, this._then);

  final TransactionImportItem _self;
  final $Res Function(TransactionImportItem) _then;

/// Create a copy of TransactionImportItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? baseAmountMinor = null,Object? categoryId = null,Object? description = freezed,Object? note = freezed,Object? contactIds = null,}) {
  return _then(_self.copyWith(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,contactIds: null == contactIds ? _self.contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionImportItem].
extension TransactionImportItemPatterns on TransactionImportItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionImportItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionImportItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionImportItem value)  $default,){
final _that = this;
switch (_that) {
case _TransactionImportItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionImportItem value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionImportItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  int baseAmountMinor,  String categoryId,  String? description,  String? note,  List<String> contactIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionImportItem() when $default != null:
return $default(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.baseAmountMinor,_that.categoryId,_that.description,_that.note,_that.contactIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  int baseAmountMinor,  String categoryId,  String? description,  String? note,  List<String> contactIds)  $default,) {final _that = this;
switch (_that) {
case _TransactionImportItem():
return $default(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.baseAmountMinor,_that.categoryId,_that.description,_that.note,_that.contactIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  int baseAmountMinor,  String categoryId,  String? description,  String? note,  List<String> contactIds)?  $default,) {final _that = this;
switch (_that) {
case _TransactionImportItem() when $default != null:
return $default(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.baseAmountMinor,_that.categoryId,_that.description,_that.note,_that.contactIds);case _:
  return null;

}
}

}

/// @nodoc


class _TransactionImportItem implements TransactionImportItem {
  const _TransactionImportItem({required this.ledgerId, required this.type, required this.transactedAt, required this.incurredAt, required this.walletId, required this.amountMinor, required this.currencyCode, required this.baseAmountMinor, required this.categoryId, this.description, this.note, final  List<String> contactIds = const <String>[]}): _contactIds = contactIds;
  

/// Owning ledger identifier (UUID).
@override final  String ledgerId;
/// Financial direction of this entry (`expense` or `income`).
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
/// Positive transaction amount in minor units of the ledger's base currency.
@override final  int baseAmountMinor;
/// Category identifier (UUID) belonging to [ledgerId] and matching [type].
@override final  String categoryId;
/// Optional short human-readable description of the transaction.
@override final  String? description;
/// Optional free-form user note.
@override final  String? note;
/// Optional identifiers of contacts tagged on this transaction.
 final  List<String> _contactIds;
/// Optional identifiers of contacts tagged on this transaction.
@override@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}


/// Create a copy of TransactionImportItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionImportItemCopyWith<_TransactionImportItem> get copyWith => __$TransactionImportItemCopyWithImpl<_TransactionImportItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionImportItem&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,baseAmountMinor,categoryId,description,note,const DeepCollectionEquality().hash(_contactIds));

@override
String toString() {
  return 'TransactionImportItem(ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, description: $description, note: $note, contactIds: $contactIds)';
}


}

/// @nodoc
abstract mixin class _$TransactionImportItemCopyWith<$Res> implements $TransactionImportItemCopyWith<$Res> {
  factory _$TransactionImportItemCopyWith(_TransactionImportItem value, $Res Function(_TransactionImportItem) _then) = __$TransactionImportItemCopyWithImpl;
@override @useResult
$Res call({
 String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, int baseAmountMinor, String categoryId, String? description, String? note, List<String> contactIds
});




}
/// @nodoc
class __$TransactionImportItemCopyWithImpl<$Res>
    implements _$TransactionImportItemCopyWith<$Res> {
  __$TransactionImportItemCopyWithImpl(this._self, this._then);

  final _TransactionImportItem _self;
  final $Res Function(_TransactionImportItem) _then;

/// Create a copy of TransactionImportItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? baseAmountMinor = null,Object? categoryId = null,Object? description = freezed,Object? note = freezed,Object? contactIds = null,}) {
  return _then(_TransactionImportItem(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$SplitExpenseParticipant {

/// Identifier of the linked receivable [Debt].
 String get debtId;/// Counterparty contact identifier (UUID).
 String get contactId;/// Current display name of the counterparty contact.
 String get contactName;/// Identifier of the linked `lend` [Transaction].
 String get transactionId;/// Positive principal share amount in minor units.
 int get amountMinor;/// Remaining unpaid principal in minor units.
 int get remainingMinor;/// Whether the linked receivable debt already has one or more recorded settlements.
 bool get hasSettlements;
/// Create a copy of SplitExpenseParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SplitExpenseParticipantCopyWith<SplitExpenseParticipant> get copyWith => _$SplitExpenseParticipantCopyWithImpl<SplitExpenseParticipant>(this as SplitExpenseParticipant, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SplitExpenseParticipant&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.hasSettlements, hasSettlements) || other.hasSettlements == hasSettlements));
}


@override
int get hashCode => Object.hash(runtimeType,debtId,contactId,contactName,transactionId,amountMinor,remainingMinor,hasSettlements);

@override
String toString() {
  return 'SplitExpenseParticipant(debtId: $debtId, contactId: $contactId, contactName: $contactName, transactionId: $transactionId, amountMinor: $amountMinor, remainingMinor: $remainingMinor, hasSettlements: $hasSettlements)';
}


}

/// @nodoc
abstract mixin class $SplitExpenseParticipantCopyWith<$Res>  {
  factory $SplitExpenseParticipantCopyWith(SplitExpenseParticipant value, $Res Function(SplitExpenseParticipant) _then) = _$SplitExpenseParticipantCopyWithImpl;
@useResult
$Res call({
 String debtId, String contactId, String contactName, String transactionId, int amountMinor, int remainingMinor, bool hasSettlements
});




}
/// @nodoc
class _$SplitExpenseParticipantCopyWithImpl<$Res>
    implements $SplitExpenseParticipantCopyWith<$Res> {
  _$SplitExpenseParticipantCopyWithImpl(this._self, this._then);

  final SplitExpenseParticipant _self;
  final $Res Function(SplitExpenseParticipant) _then;

/// Create a copy of SplitExpenseParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? debtId = null,Object? contactId = null,Object? contactName = null,Object? transactionId = null,Object? amountMinor = null,Object? remainingMinor = null,Object? hasSettlements = null,}) {
  return _then(_self.copyWith(
debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,contactName: null == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String,transactionId: null == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,remainingMinor: null == remainingMinor ? _self.remainingMinor : remainingMinor // ignore: cast_nullable_to_non_nullable
as int,hasSettlements: null == hasSettlements ? _self.hasSettlements : hasSettlements // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SplitExpenseParticipant].
extension SplitExpenseParticipantPatterns on SplitExpenseParticipant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SplitExpenseParticipant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SplitExpenseParticipant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SplitExpenseParticipant value)  $default,){
final _that = this;
switch (_that) {
case _SplitExpenseParticipant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SplitExpenseParticipant value)?  $default,){
final _that = this;
switch (_that) {
case _SplitExpenseParticipant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String debtId,  String contactId,  String contactName,  String transactionId,  int amountMinor,  int remainingMinor,  bool hasSettlements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SplitExpenseParticipant() when $default != null:
return $default(_that.debtId,_that.contactId,_that.contactName,_that.transactionId,_that.amountMinor,_that.remainingMinor,_that.hasSettlements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String debtId,  String contactId,  String contactName,  String transactionId,  int amountMinor,  int remainingMinor,  bool hasSettlements)  $default,) {final _that = this;
switch (_that) {
case _SplitExpenseParticipant():
return $default(_that.debtId,_that.contactId,_that.contactName,_that.transactionId,_that.amountMinor,_that.remainingMinor,_that.hasSettlements);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String debtId,  String contactId,  String contactName,  String transactionId,  int amountMinor,  int remainingMinor,  bool hasSettlements)?  $default,) {final _that = this;
switch (_that) {
case _SplitExpenseParticipant() when $default != null:
return $default(_that.debtId,_that.contactId,_that.contactName,_that.transactionId,_that.amountMinor,_that.remainingMinor,_that.hasSettlements);case _:
  return null;

}
}

}

/// @nodoc


class _SplitExpenseParticipant implements SplitExpenseParticipant {
  const _SplitExpenseParticipant({required this.debtId, required this.contactId, required this.contactName, required this.transactionId, required this.amountMinor, required this.remainingMinor, required this.hasSettlements});
  

/// Identifier of the linked receivable [Debt].
@override final  String debtId;
/// Counterparty contact identifier (UUID).
@override final  String contactId;
/// Current display name of the counterparty contact.
@override final  String contactName;
/// Identifier of the linked `lend` [Transaction].
@override final  String transactionId;
/// Positive principal share amount in minor units.
@override final  int amountMinor;
/// Remaining unpaid principal in minor units.
@override final  int remainingMinor;
/// Whether the linked receivable debt already has one or more recorded settlements.
@override final  bool hasSettlements;

/// Create a copy of SplitExpenseParticipant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SplitExpenseParticipantCopyWith<_SplitExpenseParticipant> get copyWith => __$SplitExpenseParticipantCopyWithImpl<_SplitExpenseParticipant>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SplitExpenseParticipant&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.hasSettlements, hasSettlements) || other.hasSettlements == hasSettlements));
}


@override
int get hashCode => Object.hash(runtimeType,debtId,contactId,contactName,transactionId,amountMinor,remainingMinor,hasSettlements);

@override
String toString() {
  return 'SplitExpenseParticipant(debtId: $debtId, contactId: $contactId, contactName: $contactName, transactionId: $transactionId, amountMinor: $amountMinor, remainingMinor: $remainingMinor, hasSettlements: $hasSettlements)';
}


}

/// @nodoc
abstract mixin class _$SplitExpenseParticipantCopyWith<$Res> implements $SplitExpenseParticipantCopyWith<$Res> {
  factory _$SplitExpenseParticipantCopyWith(_SplitExpenseParticipant value, $Res Function(_SplitExpenseParticipant) _then) = __$SplitExpenseParticipantCopyWithImpl;
@override @useResult
$Res call({
 String debtId, String contactId, String contactName, String transactionId, int amountMinor, int remainingMinor, bool hasSettlements
});




}
/// @nodoc
class __$SplitExpenseParticipantCopyWithImpl<$Res>
    implements _$SplitExpenseParticipantCopyWith<$Res> {
  __$SplitExpenseParticipantCopyWithImpl(this._self, this._then);

  final _SplitExpenseParticipant _self;
  final $Res Function(_SplitExpenseParticipant) _then;

/// Create a copy of SplitExpenseParticipant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debtId = null,Object? contactId = null,Object? contactName = null,Object? transactionId = null,Object? amountMinor = null,Object? remainingMinor = null,Object? hasSettlements = null,}) {
  return _then(_SplitExpenseParticipant(
debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,contactName: null == contactName ? _self.contactName : contactName // ignore: cast_nullable_to_non_nullable
as String,transactionId: null == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,remainingMinor: null == remainingMinor ? _self.remainingMinor : remainingMinor // ignore: cast_nullable_to_non_nullable
as int,hasSettlements: null == hasSettlements ? _self.hasSettlements : hasSettlements // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SplitExpenseShareInput {

/// Counterparty contact identifier (UUID).
 String get contactId;/// Positive share amount in minor units of the source wallet's currency.
 int get amountMinor;/// Positive share amount converted to minor units of the ledger's base currency.
 int get baseAmountMinor;
/// Create a copy of SplitExpenseShareInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SplitExpenseShareInputCopyWith<SplitExpenseShareInput> get copyWith => _$SplitExpenseShareInputCopyWithImpl<SplitExpenseShareInput>(this as SplitExpenseShareInput, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SplitExpenseShareInput&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor));
}


@override
int get hashCode => Object.hash(runtimeType,contactId,amountMinor,baseAmountMinor);

@override
String toString() {
  return 'SplitExpenseShareInput(contactId: $contactId, amountMinor: $amountMinor, baseAmountMinor: $baseAmountMinor)';
}


}

/// @nodoc
abstract mixin class $SplitExpenseShareInputCopyWith<$Res>  {
  factory $SplitExpenseShareInputCopyWith(SplitExpenseShareInput value, $Res Function(SplitExpenseShareInput) _then) = _$SplitExpenseShareInputCopyWithImpl;
@useResult
$Res call({
 String contactId, int amountMinor, int baseAmountMinor
});




}
/// @nodoc
class _$SplitExpenseShareInputCopyWithImpl<$Res>
    implements $SplitExpenseShareInputCopyWith<$Res> {
  _$SplitExpenseShareInputCopyWithImpl(this._self, this._then);

  final SplitExpenseShareInput _self;
  final $Res Function(SplitExpenseShareInput) _then;

/// Create a copy of SplitExpenseShareInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? contactId = null,Object? amountMinor = null,Object? baseAmountMinor = null,}) {
  return _then(_self.copyWith(
contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SplitExpenseShareInput].
extension SplitExpenseShareInputPatterns on SplitExpenseShareInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SplitExpenseShareInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SplitExpenseShareInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SplitExpenseShareInput value)  $default,){
final _that = this;
switch (_that) {
case _SplitExpenseShareInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SplitExpenseShareInput value)?  $default,){
final _that = this;
switch (_that) {
case _SplitExpenseShareInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String contactId,  int amountMinor,  int baseAmountMinor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SplitExpenseShareInput() when $default != null:
return $default(_that.contactId,_that.amountMinor,_that.baseAmountMinor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String contactId,  int amountMinor,  int baseAmountMinor)  $default,) {final _that = this;
switch (_that) {
case _SplitExpenseShareInput():
return $default(_that.contactId,_that.amountMinor,_that.baseAmountMinor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String contactId,  int amountMinor,  int baseAmountMinor)?  $default,) {final _that = this;
switch (_that) {
case _SplitExpenseShareInput() when $default != null:
return $default(_that.contactId,_that.amountMinor,_that.baseAmountMinor);case _:
  return null;

}
}

}

/// @nodoc


class _SplitExpenseShareInput implements SplitExpenseShareInput {
  const _SplitExpenseShareInput({required this.contactId, required this.amountMinor, required this.baseAmountMinor});
  

/// Counterparty contact identifier (UUID).
@override final  String contactId;
/// Positive share amount in minor units of the source wallet's currency.
@override final  int amountMinor;
/// Positive share amount converted to minor units of the ledger's base currency.
@override final  int baseAmountMinor;

/// Create a copy of SplitExpenseShareInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SplitExpenseShareInputCopyWith<_SplitExpenseShareInput> get copyWith => __$SplitExpenseShareInputCopyWithImpl<_SplitExpenseShareInput>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SplitExpenseShareInput&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor));
}


@override
int get hashCode => Object.hash(runtimeType,contactId,amountMinor,baseAmountMinor);

@override
String toString() {
  return 'SplitExpenseShareInput(contactId: $contactId, amountMinor: $amountMinor, baseAmountMinor: $baseAmountMinor)';
}


}

/// @nodoc
abstract mixin class _$SplitExpenseShareInputCopyWith<$Res> implements $SplitExpenseShareInputCopyWith<$Res> {
  factory _$SplitExpenseShareInputCopyWith(_SplitExpenseShareInput value, $Res Function(_SplitExpenseShareInput) _then) = __$SplitExpenseShareInputCopyWithImpl;
@override @useResult
$Res call({
 String contactId, int amountMinor, int baseAmountMinor
});




}
/// @nodoc
class __$SplitExpenseShareInputCopyWithImpl<$Res>
    implements _$SplitExpenseShareInputCopyWith<$Res> {
  __$SplitExpenseShareInputCopyWithImpl(this._self, this._then);

  final _SplitExpenseShareInput _self;
  final $Res Function(_SplitExpenseShareInput) _then;

/// Create a copy of SplitExpenseShareInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? contactId = null,Object? amountMinor = null,Object? baseAmountMinor = null,}) {
  return _then(_SplitExpenseShareInput(
contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
