// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DebtSettlement {

/// Unique settlement identifier (UUID).
 String get id;/// Owning debt identifier (UUID).
 String get debtId;/// Positive principal amount settled in minor units of the debt's currency.
 int get principalMinor;/// Non-negative optional interest amount paid or received in minor units.
 int get interestMinor;/// Timestamp when the settlement occurred.
 DateTime get settledAt;/// Creation timestamp.
 DateTime get createdAt;/// Linked principal cash-flow transaction (`repay_in` / `repay_out`), if wallet-tracked.
 String? get transactionId;/// Linked interest transaction (`income` / `expense`), if recorded.
 String? get interestTransactionId;/// Optional free-form note.
 String? get note;
/// Create a copy of DebtSettlement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtSettlementCopyWith<DebtSettlement> get copyWith => _$DebtSettlementCopyWithImpl<DebtSettlement>(this as DebtSettlement, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtSettlement&&(identical(other.id, id) || other.id == id)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.interestMinor, interestMinor) || other.interestMinor == interestMinor)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.interestTransactionId, interestTransactionId) || other.interestTransactionId == interestTransactionId)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,debtId,principalMinor,interestMinor,settledAt,createdAt,transactionId,interestTransactionId,note);

@override
String toString() {
  return 'DebtSettlement(id: $id, debtId: $debtId, principalMinor: $principalMinor, interestMinor: $interestMinor, settledAt: $settledAt, createdAt: $createdAt, transactionId: $transactionId, interestTransactionId: $interestTransactionId, note: $note)';
}


}

/// @nodoc
abstract mixin class $DebtSettlementCopyWith<$Res>  {
  factory $DebtSettlementCopyWith(DebtSettlement value, $Res Function(DebtSettlement) _then) = _$DebtSettlementCopyWithImpl;
@useResult
$Res call({
 String id, String debtId, int principalMinor, int interestMinor, DateTime settledAt, DateTime createdAt, String? transactionId, String? interestTransactionId, String? note
});




}
/// @nodoc
class _$DebtSettlementCopyWithImpl<$Res>
    implements $DebtSettlementCopyWith<$Res> {
  _$DebtSettlementCopyWithImpl(this._self, this._then);

  final DebtSettlement _self;
  final $Res Function(DebtSettlement) _then;

/// Create a copy of DebtSettlement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? debtId = null,Object? principalMinor = null,Object? interestMinor = null,Object? settledAt = null,Object? createdAt = null,Object? transactionId = freezed,Object? interestTransactionId = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,interestMinor: null == interestMinor ? _self.interestMinor : interestMinor // ignore: cast_nullable_to_non_nullable
as int,settledAt: null == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,interestTransactionId: freezed == interestTransactionId ? _self.interestTransactionId : interestTransactionId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DebtSettlement].
extension DebtSettlementPatterns on DebtSettlement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtSettlement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtSettlement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtSettlement value)  $default,){
final _that = this;
switch (_that) {
case _DebtSettlement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtSettlement value)?  $default,){
final _that = this;
switch (_that) {
case _DebtSettlement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String debtId,  int principalMinor,  int interestMinor,  DateTime settledAt,  DateTime createdAt,  String? transactionId,  String? interestTransactionId,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtSettlement() when $default != null:
return $default(_that.id,_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.createdAt,_that.transactionId,_that.interestTransactionId,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String debtId,  int principalMinor,  int interestMinor,  DateTime settledAt,  DateTime createdAt,  String? transactionId,  String? interestTransactionId,  String? note)  $default,) {final _that = this;
switch (_that) {
case _DebtSettlement():
return $default(_that.id,_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.createdAt,_that.transactionId,_that.interestTransactionId,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String debtId,  int principalMinor,  int interestMinor,  DateTime settledAt,  DateTime createdAt,  String? transactionId,  String? interestTransactionId,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _DebtSettlement() when $default != null:
return $default(_that.id,_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.createdAt,_that.transactionId,_that.interestTransactionId,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _DebtSettlement implements DebtSettlement {
  const _DebtSettlement({required this.id, required this.debtId, required this.principalMinor, required this.interestMinor, required this.settledAt, required this.createdAt, this.transactionId, this.interestTransactionId, this.note});
  

/// Unique settlement identifier (UUID).
@override final  String id;
/// Owning debt identifier (UUID).
@override final  String debtId;
/// Positive principal amount settled in minor units of the debt's currency.
@override final  int principalMinor;
/// Non-negative optional interest amount paid or received in minor units.
@override final  int interestMinor;
/// Timestamp when the settlement occurred.
@override final  DateTime settledAt;
/// Creation timestamp.
@override final  DateTime createdAt;
/// Linked principal cash-flow transaction (`repay_in` / `repay_out`), if wallet-tracked.
@override final  String? transactionId;
/// Linked interest transaction (`income` / `expense`), if recorded.
@override final  String? interestTransactionId;
/// Optional free-form note.
@override final  String? note;

/// Create a copy of DebtSettlement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtSettlementCopyWith<_DebtSettlement> get copyWith => __$DebtSettlementCopyWithImpl<_DebtSettlement>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtSettlement&&(identical(other.id, id) || other.id == id)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.interestMinor, interestMinor) || other.interestMinor == interestMinor)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.interestTransactionId, interestTransactionId) || other.interestTransactionId == interestTransactionId)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,debtId,principalMinor,interestMinor,settledAt,createdAt,transactionId,interestTransactionId,note);

@override
String toString() {
  return 'DebtSettlement(id: $id, debtId: $debtId, principalMinor: $principalMinor, interestMinor: $interestMinor, settledAt: $settledAt, createdAt: $createdAt, transactionId: $transactionId, interestTransactionId: $interestTransactionId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$DebtSettlementCopyWith<$Res> implements $DebtSettlementCopyWith<$Res> {
  factory _$DebtSettlementCopyWith(_DebtSettlement value, $Res Function(_DebtSettlement) _then) = __$DebtSettlementCopyWithImpl;
@override @useResult
$Res call({
 String id, String debtId, int principalMinor, int interestMinor, DateTime settledAt, DateTime createdAt, String? transactionId, String? interestTransactionId, String? note
});




}
/// @nodoc
class __$DebtSettlementCopyWithImpl<$Res>
    implements _$DebtSettlementCopyWith<$Res> {
  __$DebtSettlementCopyWithImpl(this._self, this._then);

  final _DebtSettlement _self;
  final $Res Function(_DebtSettlement) _then;

/// Create a copy of DebtSettlement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? debtId = null,Object? principalMinor = null,Object? interestMinor = null,Object? settledAt = null,Object? createdAt = null,Object? transactionId = freezed,Object? interestTransactionId = freezed,Object? note = freezed,}) {
  return _then(_DebtSettlement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,interestMinor: null == interestMinor ? _self.interestMinor : interestMinor // ignore: cast_nullable_to_non_nullable
as int,settledAt: null == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,interestTransactionId: freezed == interestTransactionId ? _self.interestTransactionId : interestTransactionId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Debt {

/// Unique debt identifier (UUID).
 String get id;/// Firebase Auth UID of the owning user.
 String get ownerId;/// Linked counterparty contact identifier (UUID).
 String get contactId;/// Whether this debt is receivable (lent) or payable (borrowed).
 DebtDirection get direction;/// Human-readable short title describing the debt.
 String get title;/// Three-letter ISO 4217 currency code.
 String get currencyCode;/// Original positive principal amount in minor units.
 int get principalMinor;/// Remaining unpaid principal amount in minor units (`0 <= remainingMinor <= principalMinor`).
 int get remainingMinor;/// Timestamp when the debt originated.
 DateTime get issuedAt;/// Lifecycle status derived from [remainingMinor] and [principalMinor].
 DebtStatus get status;/// Creation timestamp.
 DateTime get createdAt;/// Last update timestamp.
 DateTime get updatedAt;/// Optional expected due date.
 DateTime? get dueAt;/// Optional linked origination transaction (`lend` / `borrow`), `null` for legacy debts.
 String? get originTransactionId;/// Ledger identifier of the linked origination transaction, when available.
 String? get originLedgerId;/// Wallet identifier of the linked origination transaction, when available.
 String? get originWalletId;/// Optional free-form note.
 String? get note;/// Recorded settlements ordered newest first.
 List<DebtSettlement> get settlements;
/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtCopyWith<Debt> get copyWith => _$DebtCopyWithImpl<Debt>(this as Debt, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Debt&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.title, title) || other.title == title)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.originTransactionId, originTransactionId) || other.originTransactionId == originTransactionId)&&(identical(other.originLedgerId, originLedgerId) || other.originLedgerId == originLedgerId)&&(identical(other.originWalletId, originWalletId) || other.originWalletId == originWalletId)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.settlements, settlements));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,contactId,direction,title,currencyCode,principalMinor,remainingMinor,issuedAt,status,createdAt,updatedAt,dueAt,originTransactionId,originLedgerId,originWalletId,note,const DeepCollectionEquality().hash(settlements));

@override
String toString() {
  return 'Debt(id: $id, ownerId: $ownerId, contactId: $contactId, direction: $direction, title: $title, currencyCode: $currencyCode, principalMinor: $principalMinor, remainingMinor: $remainingMinor, issuedAt: $issuedAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, dueAt: $dueAt, originTransactionId: $originTransactionId, originLedgerId: $originLedgerId, originWalletId: $originWalletId, note: $note, settlements: $settlements)';
}


}

/// @nodoc
abstract mixin class $DebtCopyWith<$Res>  {
  factory $DebtCopyWith(Debt value, $Res Function(Debt) _then) = _$DebtCopyWithImpl;
@useResult
$Res call({
 String id, String ownerId, String contactId, DebtDirection direction, String title, String currencyCode, int principalMinor, int remainingMinor, DateTime issuedAt, DebtStatus status, DateTime createdAt, DateTime updatedAt, DateTime? dueAt, String? originTransactionId, String? originLedgerId, String? originWalletId, String? note, List<DebtSettlement> settlements
});




}
/// @nodoc
class _$DebtCopyWithImpl<$Res>
    implements $DebtCopyWith<$Res> {
  _$DebtCopyWithImpl(this._self, this._then);

  final Debt _self;
  final $Res Function(Debt) _then;

/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? contactId = null,Object? direction = null,Object? title = null,Object? currencyCode = null,Object? principalMinor = null,Object? remainingMinor = null,Object? issuedAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? dueAt = freezed,Object? originTransactionId = freezed,Object? originLedgerId = freezed,Object? originWalletId = freezed,Object? note = freezed,Object? settlements = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as DebtDirection,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,remainingMinor: null == remainingMinor ? _self.remainingMinor : remainingMinor // ignore: cast_nullable_to_non_nullable
as int,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DebtStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,originTransactionId: freezed == originTransactionId ? _self.originTransactionId : originTransactionId // ignore: cast_nullable_to_non_nullable
as String?,originLedgerId: freezed == originLedgerId ? _self.originLedgerId : originLedgerId // ignore: cast_nullable_to_non_nullable
as String?,originWalletId: freezed == originWalletId ? _self.originWalletId : originWalletId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,settlements: null == settlements ? _self.settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<DebtSettlement>,
  ));
}

}


/// Adds pattern-matching-related methods to [Debt].
extension DebtPatterns on Debt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Debt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Debt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Debt value)  $default,){
final _that = this;
switch (_that) {
case _Debt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Debt value)?  $default,){
final _that = this;
switch (_that) {
case _Debt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerId,  String contactId,  DebtDirection direction,  String title,  String currencyCode,  int principalMinor,  int remainingMinor,  DateTime issuedAt,  DebtStatus status,  DateTime createdAt,  DateTime updatedAt,  DateTime? dueAt,  String? originTransactionId,  String? originLedgerId,  String? originWalletId,  String? note,  List<DebtSettlement> settlements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Debt() when $default != null:
return $default(_that.id,_that.ownerId,_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.remainingMinor,_that.issuedAt,_that.status,_that.createdAt,_that.updatedAt,_that.dueAt,_that.originTransactionId,_that.originLedgerId,_that.originWalletId,_that.note,_that.settlements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerId,  String contactId,  DebtDirection direction,  String title,  String currencyCode,  int principalMinor,  int remainingMinor,  DateTime issuedAt,  DebtStatus status,  DateTime createdAt,  DateTime updatedAt,  DateTime? dueAt,  String? originTransactionId,  String? originLedgerId,  String? originWalletId,  String? note,  List<DebtSettlement> settlements)  $default,) {final _that = this;
switch (_that) {
case _Debt():
return $default(_that.id,_that.ownerId,_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.remainingMinor,_that.issuedAt,_that.status,_that.createdAt,_that.updatedAt,_that.dueAt,_that.originTransactionId,_that.originLedgerId,_that.originWalletId,_that.note,_that.settlements);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerId,  String contactId,  DebtDirection direction,  String title,  String currencyCode,  int principalMinor,  int remainingMinor,  DateTime issuedAt,  DebtStatus status,  DateTime createdAt,  DateTime updatedAt,  DateTime? dueAt,  String? originTransactionId,  String? originLedgerId,  String? originWalletId,  String? note,  List<DebtSettlement> settlements)?  $default,) {final _that = this;
switch (_that) {
case _Debt() when $default != null:
return $default(_that.id,_that.ownerId,_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.remainingMinor,_that.issuedAt,_that.status,_that.createdAt,_that.updatedAt,_that.dueAt,_that.originTransactionId,_that.originLedgerId,_that.originWalletId,_that.note,_that.settlements);case _:
  return null;

}
}

}

/// @nodoc


class _Debt implements Debt {
  const _Debt({required this.id, required this.ownerId, required this.contactId, required this.direction, required this.title, required this.currencyCode, required this.principalMinor, required this.remainingMinor, required this.issuedAt, required this.status, required this.createdAt, required this.updatedAt, this.dueAt, this.originTransactionId, this.originLedgerId, this.originWalletId, this.note, final  List<DebtSettlement> settlements = const <DebtSettlement>[]}): _settlements = settlements;
  

/// Unique debt identifier (UUID).
@override final  String id;
/// Firebase Auth UID of the owning user.
@override final  String ownerId;
/// Linked counterparty contact identifier (UUID).
@override final  String contactId;
/// Whether this debt is receivable (lent) or payable (borrowed).
@override final  DebtDirection direction;
/// Human-readable short title describing the debt.
@override final  String title;
/// Three-letter ISO 4217 currency code.
@override final  String currencyCode;
/// Original positive principal amount in minor units.
@override final  int principalMinor;
/// Remaining unpaid principal amount in minor units (`0 <= remainingMinor <= principalMinor`).
@override final  int remainingMinor;
/// Timestamp when the debt originated.
@override final  DateTime issuedAt;
/// Lifecycle status derived from [remainingMinor] and [principalMinor].
@override final  DebtStatus status;
/// Creation timestamp.
@override final  DateTime createdAt;
/// Last update timestamp.
@override final  DateTime updatedAt;
/// Optional expected due date.
@override final  DateTime? dueAt;
/// Optional linked origination transaction (`lend` / `borrow`), `null` for legacy debts.
@override final  String? originTransactionId;
/// Ledger identifier of the linked origination transaction, when available.
@override final  String? originLedgerId;
/// Wallet identifier of the linked origination transaction, when available.
@override final  String? originWalletId;
/// Optional free-form note.
@override final  String? note;
/// Recorded settlements ordered newest first.
 final  List<DebtSettlement> _settlements;
/// Recorded settlements ordered newest first.
@override@JsonKey() List<DebtSettlement> get settlements {
  if (_settlements is EqualUnmodifiableListView) return _settlements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_settlements);
}


/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtCopyWith<_Debt> get copyWith => __$DebtCopyWithImpl<_Debt>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Debt&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.title, title) || other.title == title)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.originTransactionId, originTransactionId) || other.originTransactionId == originTransactionId)&&(identical(other.originLedgerId, originLedgerId) || other.originLedgerId == originLedgerId)&&(identical(other.originWalletId, originWalletId) || other.originWalletId == originWalletId)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._settlements, _settlements));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,contactId,direction,title,currencyCode,principalMinor,remainingMinor,issuedAt,status,createdAt,updatedAt,dueAt,originTransactionId,originLedgerId,originWalletId,note,const DeepCollectionEquality().hash(_settlements));

@override
String toString() {
  return 'Debt(id: $id, ownerId: $ownerId, contactId: $contactId, direction: $direction, title: $title, currencyCode: $currencyCode, principalMinor: $principalMinor, remainingMinor: $remainingMinor, issuedAt: $issuedAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, dueAt: $dueAt, originTransactionId: $originTransactionId, originLedgerId: $originLedgerId, originWalletId: $originWalletId, note: $note, settlements: $settlements)';
}


}

/// @nodoc
abstract mixin class _$DebtCopyWith<$Res> implements $DebtCopyWith<$Res> {
  factory _$DebtCopyWith(_Debt value, $Res Function(_Debt) _then) = __$DebtCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerId, String contactId, DebtDirection direction, String title, String currencyCode, int principalMinor, int remainingMinor, DateTime issuedAt, DebtStatus status, DateTime createdAt, DateTime updatedAt, DateTime? dueAt, String? originTransactionId, String? originLedgerId, String? originWalletId, String? note, List<DebtSettlement> settlements
});




}
/// @nodoc
class __$DebtCopyWithImpl<$Res>
    implements _$DebtCopyWith<$Res> {
  __$DebtCopyWithImpl(this._self, this._then);

  final _Debt _self;
  final $Res Function(_Debt) _then;

/// Create a copy of Debt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? contactId = null,Object? direction = null,Object? title = null,Object? currencyCode = null,Object? principalMinor = null,Object? remainingMinor = null,Object? issuedAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? dueAt = freezed,Object? originTransactionId = freezed,Object? originLedgerId = freezed,Object? originWalletId = freezed,Object? note = freezed,Object? settlements = null,}) {
  return _then(_Debt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as DebtDirection,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,remainingMinor: null == remainingMinor ? _self.remainingMinor : remainingMinor // ignore: cast_nullable_to_non_nullable
as int,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DebtStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,originTransactionId: freezed == originTransactionId ? _self.originTransactionId : originTransactionId // ignore: cast_nullable_to_non_nullable
as String?,originLedgerId: freezed == originLedgerId ? _self.originLedgerId : originLedgerId // ignore: cast_nullable_to_non_nullable
as String?,originWalletId: freezed == originWalletId ? _self.originWalletId : originWalletId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,settlements: null == settlements ? _self._settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<DebtSettlement>,
  ));
}


}

// dart format on
