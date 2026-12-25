// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder_api_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReminderTransactionSummaryDto {

/// Positive transaction amount in minor units.
@JsonKey(name: 'amount_minor') int get amountMinor;/// Three-letter ISO 4217 currency code.
@JsonKey(name: 'currency_code') String get currencyCode;/// Owning ledger UUID.
@JsonKey(name: 'ledger_id') String get ledgerId;/// Optional category UUID.
@JsonKey(name: 'category_id') String? get categoryId;
/// Create a copy of ReminderTransactionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderTransactionSummaryDtoCopyWith<ReminderTransactionSummaryDto> get copyWith => _$ReminderTransactionSummaryDtoCopyWithImpl<ReminderTransactionSummaryDto>(this as ReminderTransactionSummaryDto, _$identity);

  /// Serializes this ReminderTransactionSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderTransactionSummaryDto&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,amountMinor,currencyCode,ledgerId,categoryId);

@override
String toString() {
  return 'ReminderTransactionSummaryDto(amountMinor: $amountMinor, currencyCode: $currencyCode, ledgerId: $ledgerId, categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class $ReminderTransactionSummaryDtoCopyWith<$Res>  {
  factory $ReminderTransactionSummaryDtoCopyWith(ReminderTransactionSummaryDto value, $Res Function(ReminderTransactionSummaryDto) _then) = _$ReminderTransactionSummaryDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'ledger_id') String ledgerId,@JsonKey(name: 'category_id') String? categoryId
});




}
/// @nodoc
class _$ReminderTransactionSummaryDtoCopyWithImpl<$Res>
    implements $ReminderTransactionSummaryDtoCopyWith<$Res> {
  _$ReminderTransactionSummaryDtoCopyWithImpl(this._self, this._then);

  final ReminderTransactionSummaryDto _self;
  final $Res Function(ReminderTransactionSummaryDto) _then;

/// Create a copy of ReminderTransactionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amountMinor = null,Object? currencyCode = null,Object? ledgerId = null,Object? categoryId = freezed,}) {
  return _then(_self.copyWith(
amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReminderTransactionSummaryDto].
extension ReminderTransactionSummaryDtoPatterns on ReminderTransactionSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderTransactionSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderTransactionSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderTransactionSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ReminderTransactionSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderTransactionSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderTransactionSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'ledger_id')  String ledgerId, @JsonKey(name: 'category_id')  String? categoryId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderTransactionSummaryDto() when $default != null:
return $default(_that.amountMinor,_that.currencyCode,_that.ledgerId,_that.categoryId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'ledger_id')  String ledgerId, @JsonKey(name: 'category_id')  String? categoryId)  $default,) {final _that = this;
switch (_that) {
case _ReminderTransactionSummaryDto():
return $default(_that.amountMinor,_that.currencyCode,_that.ledgerId,_that.categoryId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'ledger_id')  String ledgerId, @JsonKey(name: 'category_id')  String? categoryId)?  $default,) {final _that = this;
switch (_that) {
case _ReminderTransactionSummaryDto() when $default != null:
return $default(_that.amountMinor,_that.currencyCode,_that.ledgerId,_that.categoryId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReminderTransactionSummaryDto implements ReminderTransactionSummaryDto {
  const _ReminderTransactionSummaryDto({@JsonKey(name: 'amount_minor') required this.amountMinor, @JsonKey(name: 'currency_code') required this.currencyCode, @JsonKey(name: 'ledger_id') required this.ledgerId, @JsonKey(name: 'category_id') this.categoryId});
  factory _ReminderTransactionSummaryDto.fromJson(Map<String, dynamic> json) => _$ReminderTransactionSummaryDtoFromJson(json);

/// Positive transaction amount in minor units.
@override@JsonKey(name: 'amount_minor') final  int amountMinor;
/// Three-letter ISO 4217 currency code.
@override@JsonKey(name: 'currency_code') final  String currencyCode;
/// Owning ledger UUID.
@override@JsonKey(name: 'ledger_id') final  String ledgerId;
/// Optional category UUID.
@override@JsonKey(name: 'category_id') final  String? categoryId;

/// Create a copy of ReminderTransactionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderTransactionSummaryDtoCopyWith<_ReminderTransactionSummaryDto> get copyWith => __$ReminderTransactionSummaryDtoCopyWithImpl<_ReminderTransactionSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReminderTransactionSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderTransactionSummaryDto&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,amountMinor,currencyCode,ledgerId,categoryId);

@override
String toString() {
  return 'ReminderTransactionSummaryDto(amountMinor: $amountMinor, currencyCode: $currencyCode, ledgerId: $ledgerId, categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class _$ReminderTransactionSummaryDtoCopyWith<$Res> implements $ReminderTransactionSummaryDtoCopyWith<$Res> {
  factory _$ReminderTransactionSummaryDtoCopyWith(_ReminderTransactionSummaryDto value, $Res Function(_ReminderTransactionSummaryDto) _then) = __$ReminderTransactionSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'ledger_id') String ledgerId,@JsonKey(name: 'category_id') String? categoryId
});




}
/// @nodoc
class __$ReminderTransactionSummaryDtoCopyWithImpl<$Res>
    implements _$ReminderTransactionSummaryDtoCopyWith<$Res> {
  __$ReminderTransactionSummaryDtoCopyWithImpl(this._self, this._then);

  final _ReminderTransactionSummaryDto _self;
  final $Res Function(_ReminderTransactionSummaryDto) _then;

/// Create a copy of ReminderTransactionSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amountMinor = null,Object? currencyCode = null,Object? ledgerId = null,Object? categoryId = freezed,}) {
  return _then(_ReminderTransactionSummaryDto(
amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ReminderDto {

/// Unique reminder UUID.
 String get id;/// Firebase Auth UID of the owner.
@JsonKey(name: 'owner_id') String get ownerId;/// Short human-readable event title.
 String get title;/// Scheduled event reminder timestamp.
@JsonKey(name: 'remind_at') DateTime get remindAt;/// Backend reminder status code (`pending` or `completed`).
 String get status;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Last update timestamp.
@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Optional linked expense transaction UUID.
@JsonKey(name: 'transaction_id') String? get transactionId;/// Optional completion timestamp.
@JsonKey(name: 'completed_at') DateTime? get completedAt;/// Optional free-form user note.
 String? get note;/// Optional embedded summary of the linked transaction.
@JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction) ReminderTransactionSummaryDto? get transaction;
/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderDtoCopyWith<ReminderDto> get copyWith => _$ReminderDtoCopyWithImpl<ReminderDto>(this as ReminderDto, _$identity);

  /// Serializes this ReminderDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.remindAt, remindAt) || other.remindAt == remindAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.transaction, transaction) || other.transaction == transaction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ownerId,title,remindAt,status,createdAt,updatedAt,transactionId,completedAt,note,transaction);

@override
String toString() {
  return 'ReminderDto(id: $id, ownerId: $ownerId, title: $title, remindAt: $remindAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, transactionId: $transactionId, completedAt: $completedAt, note: $note, transaction: $transaction)';
}


}

/// @nodoc
abstract mixin class $ReminderDtoCopyWith<$Res>  {
  factory $ReminderDtoCopyWith(ReminderDto value, $Res Function(ReminderDto) _then) = _$ReminderDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'owner_id') String ownerId, String title,@JsonKey(name: 'remind_at') DateTime remindAt, String status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'transaction_id') String? transactionId,@JsonKey(name: 'completed_at') DateTime? completedAt, String? note,@JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction) ReminderTransactionSummaryDto? transaction
});


$ReminderTransactionSummaryDtoCopyWith<$Res>? get transaction;

}
/// @nodoc
class _$ReminderDtoCopyWithImpl<$Res>
    implements $ReminderDtoCopyWith<$Res> {
  _$ReminderDtoCopyWithImpl(this._self, this._then);

  final ReminderDto _self;
  final $Res Function(ReminderDto) _then;

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? title = null,Object? remindAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? transactionId = freezed,Object? completedAt = freezed,Object? note = freezed,Object? transaction = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,remindAt: null == remindAt ? _self.remindAt : remindAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,transaction: freezed == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as ReminderTransactionSummaryDto?,
  ));
}
/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReminderTransactionSummaryDtoCopyWith<$Res>? get transaction {
    if (_self.transaction == null) {
    return null;
  }

  return $ReminderTransactionSummaryDtoCopyWith<$Res>(_self.transaction!, (value) {
    return _then(_self.copyWith(transaction: value));
  });
}
}


/// Adds pattern-matching-related methods to [ReminderDto].
extension ReminderDtoPatterns on ReminderDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderDto value)  $default,){
final _that = this;
switch (_that) {
case _ReminderDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderDto value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'owner_id')  String ownerId,  String title, @JsonKey(name: 'remind_at')  DateTime remindAt,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'completed_at')  DateTime? completedAt,  String? note, @JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction)  ReminderTransactionSummaryDto? transaction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.title,_that.remindAt,_that.status,_that.createdAt,_that.updatedAt,_that.transactionId,_that.completedAt,_that.note,_that.transaction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'owner_id')  String ownerId,  String title, @JsonKey(name: 'remind_at')  DateTime remindAt,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'completed_at')  DateTime? completedAt,  String? note, @JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction)  ReminderTransactionSummaryDto? transaction)  $default,) {final _that = this;
switch (_that) {
case _ReminderDto():
return $default(_that.id,_that.ownerId,_that.title,_that.remindAt,_that.status,_that.createdAt,_that.updatedAt,_that.transactionId,_that.completedAt,_that.note,_that.transaction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'owner_id')  String ownerId,  String title, @JsonKey(name: 'remind_at')  DateTime remindAt,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'completed_at')  DateTime? completedAt,  String? note, @JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction)  ReminderTransactionSummaryDto? transaction)?  $default,) {final _that = this;
switch (_that) {
case _ReminderDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.title,_that.remindAt,_that.status,_that.createdAt,_that.updatedAt,_that.transactionId,_that.completedAt,_that.note,_that.transaction);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReminderDto implements ReminderDto {
  const _ReminderDto({required this.id, @JsonKey(name: 'owner_id') required this.ownerId, required this.title, @JsonKey(name: 'remind_at') required this.remindAt, required this.status, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'transaction_id') this.transactionId, @JsonKey(name: 'completed_at') this.completedAt, this.note, @JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction) this.transaction});
  factory _ReminderDto.fromJson(Map<String, dynamic> json) => _$ReminderDtoFromJson(json);

/// Unique reminder UUID.
@override final  String id;
/// Firebase Auth UID of the owner.
@override@JsonKey(name: 'owner_id') final  String ownerId;
/// Short human-readable event title.
@override final  String title;
/// Scheduled event reminder timestamp.
@override@JsonKey(name: 'remind_at') final  DateTime remindAt;
/// Backend reminder status code (`pending` or `completed`).
@override final  String status;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Last update timestamp.
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Optional linked expense transaction UUID.
@override@JsonKey(name: 'transaction_id') final  String? transactionId;
/// Optional completion timestamp.
@override@JsonKey(name: 'completed_at') final  DateTime? completedAt;
/// Optional free-form user note.
@override final  String? note;
/// Optional embedded summary of the linked transaction.
@override@JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction) final  ReminderTransactionSummaryDto? transaction;

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderDtoCopyWith<_ReminderDto> get copyWith => __$ReminderDtoCopyWithImpl<_ReminderDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReminderDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.remindAt, remindAt) || other.remindAt == remindAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.transaction, transaction) || other.transaction == transaction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ownerId,title,remindAt,status,createdAt,updatedAt,transactionId,completedAt,note,transaction);

@override
String toString() {
  return 'ReminderDto(id: $id, ownerId: $ownerId, title: $title, remindAt: $remindAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, transactionId: $transactionId, completedAt: $completedAt, note: $note, transaction: $transaction)';
}


}

/// @nodoc
abstract mixin class _$ReminderDtoCopyWith<$Res> implements $ReminderDtoCopyWith<$Res> {
  factory _$ReminderDtoCopyWith(_ReminderDto value, $Res Function(_ReminderDto) _then) = __$ReminderDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'owner_id') String ownerId, String title,@JsonKey(name: 'remind_at') DateTime remindAt, String status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'transaction_id') String? transactionId,@JsonKey(name: 'completed_at') DateTime? completedAt, String? note,@JsonKey(name: 'transactions', fromJson: _parseEmbeddedTransaction) ReminderTransactionSummaryDto? transaction
});


@override $ReminderTransactionSummaryDtoCopyWith<$Res>? get transaction;

}
/// @nodoc
class __$ReminderDtoCopyWithImpl<$Res>
    implements _$ReminderDtoCopyWith<$Res> {
  __$ReminderDtoCopyWithImpl(this._self, this._then);

  final _ReminderDto _self;
  final $Res Function(_ReminderDto) _then;

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? title = null,Object? remindAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? transactionId = freezed,Object? completedAt = freezed,Object? note = freezed,Object? transaction = freezed,}) {
  return _then(_ReminderDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,remindAt: null == remindAt ? _self.remindAt : remindAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,transaction: freezed == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as ReminderTransactionSummaryDto?,
  ));
}

/// Create a copy of ReminderDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReminderTransactionSummaryDtoCopyWith<$Res>? get transaction {
    if (_self.transaction == null) {
    return null;
  }

  return $ReminderTransactionSummaryDtoCopyWith<$Res>(_self.transaction!, (value) {
    return _then(_self.copyWith(transaction: value));
  });
}
}

// dart format on
