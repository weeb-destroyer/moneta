// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'debt_api_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DebtSettlementDto {

/// Unique settlement UUID.
 String get id;/// Owning debt UUID.
@JsonKey(name: 'debt_id') String get debtId;/// Positive principal amount settled in minor units.
@JsonKey(name: 'principal_minor') int get principalMinor;/// Non-negative optional interest amount in minor units.
@JsonKey(name: 'interest_minor') int get interestMinor;/// Settlement timestamp.
@JsonKey(name: 'settled_at') DateTime get settledAt;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Linked principal cash-flow transaction UUID, if wallet-tracked.
@JsonKey(name: 'transaction_id') String? get transactionId;/// Linked interest transaction UUID, if recorded.
@JsonKey(name: 'interest_transaction_id') String? get interestTransactionId;/// Optional free-form note.
 String? get note;
/// Create a copy of DebtSettlementDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtSettlementDtoCopyWith<DebtSettlementDto> get copyWith => _$DebtSettlementDtoCopyWithImpl<DebtSettlementDto>(this as DebtSettlementDto, _$identity);

  /// Serializes this DebtSettlementDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtSettlementDto&&(identical(other.id, id) || other.id == id)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.interestMinor, interestMinor) || other.interestMinor == interestMinor)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.interestTransactionId, interestTransactionId) || other.interestTransactionId == interestTransactionId)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,debtId,principalMinor,interestMinor,settledAt,createdAt,transactionId,interestTransactionId,note);

@override
String toString() {
  return 'DebtSettlementDto(id: $id, debtId: $debtId, principalMinor: $principalMinor, interestMinor: $interestMinor, settledAt: $settledAt, createdAt: $createdAt, transactionId: $transactionId, interestTransactionId: $interestTransactionId, note: $note)';
}


}

/// @nodoc
abstract mixin class $DebtSettlementDtoCopyWith<$Res>  {
  factory $DebtSettlementDtoCopyWith(DebtSettlementDto value, $Res Function(DebtSettlementDto) _then) = _$DebtSettlementDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'debt_id') String debtId,@JsonKey(name: 'principal_minor') int principalMinor,@JsonKey(name: 'interest_minor') int interestMinor,@JsonKey(name: 'settled_at') DateTime settledAt,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'transaction_id') String? transactionId,@JsonKey(name: 'interest_transaction_id') String? interestTransactionId, String? note
});




}
/// @nodoc
class _$DebtSettlementDtoCopyWithImpl<$Res>
    implements $DebtSettlementDtoCopyWith<$Res> {
  _$DebtSettlementDtoCopyWithImpl(this._self, this._then);

  final DebtSettlementDto _self;
  final $Res Function(DebtSettlementDto) _then;

/// Create a copy of DebtSettlementDto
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


/// Adds pattern-matching-related methods to [DebtSettlementDto].
extension DebtSettlementDtoPatterns on DebtSettlementDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtSettlementDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtSettlementDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtSettlementDto value)  $default,){
final _that = this;
switch (_that) {
case _DebtSettlementDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtSettlementDto value)?  $default,){
final _that = this;
switch (_that) {
case _DebtSettlementDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'debt_id')  String debtId, @JsonKey(name: 'principal_minor')  int principalMinor, @JsonKey(name: 'interest_minor')  int interestMinor, @JsonKey(name: 'settled_at')  DateTime settledAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'interest_transaction_id')  String? interestTransactionId,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtSettlementDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'debt_id')  String debtId, @JsonKey(name: 'principal_minor')  int principalMinor, @JsonKey(name: 'interest_minor')  int interestMinor, @JsonKey(name: 'settled_at')  DateTime settledAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'interest_transaction_id')  String? interestTransactionId,  String? note)  $default,) {final _that = this;
switch (_that) {
case _DebtSettlementDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'debt_id')  String debtId, @JsonKey(name: 'principal_minor')  int principalMinor, @JsonKey(name: 'interest_minor')  int interestMinor, @JsonKey(name: 'settled_at')  DateTime settledAt, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'transaction_id')  String? transactionId, @JsonKey(name: 'interest_transaction_id')  String? interestTransactionId,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _DebtSettlementDto() when $default != null:
return $default(_that.id,_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.createdAt,_that.transactionId,_that.interestTransactionId,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DebtSettlementDto implements DebtSettlementDto {
  const _DebtSettlementDto({required this.id, @JsonKey(name: 'debt_id') required this.debtId, @JsonKey(name: 'principal_minor') required this.principalMinor, @JsonKey(name: 'interest_minor') this.interestMinor = 0, @JsonKey(name: 'settled_at') required this.settledAt, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'transaction_id') this.transactionId, @JsonKey(name: 'interest_transaction_id') this.interestTransactionId, this.note});
  factory _DebtSettlementDto.fromJson(Map<String, dynamic> json) => _$DebtSettlementDtoFromJson(json);

/// Unique settlement UUID.
@override final  String id;
/// Owning debt UUID.
@override@JsonKey(name: 'debt_id') final  String debtId;
/// Positive principal amount settled in minor units.
@override@JsonKey(name: 'principal_minor') final  int principalMinor;
/// Non-negative optional interest amount in minor units.
@override@JsonKey(name: 'interest_minor') final  int interestMinor;
/// Settlement timestamp.
@override@JsonKey(name: 'settled_at') final  DateTime settledAt;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Linked principal cash-flow transaction UUID, if wallet-tracked.
@override@JsonKey(name: 'transaction_id') final  String? transactionId;
/// Linked interest transaction UUID, if recorded.
@override@JsonKey(name: 'interest_transaction_id') final  String? interestTransactionId;
/// Optional free-form note.
@override final  String? note;

/// Create a copy of DebtSettlementDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtSettlementDtoCopyWith<_DebtSettlementDto> get copyWith => __$DebtSettlementDtoCopyWithImpl<_DebtSettlementDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DebtSettlementDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtSettlementDto&&(identical(other.id, id) || other.id == id)&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.interestMinor, interestMinor) || other.interestMinor == interestMinor)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.interestTransactionId, interestTransactionId) || other.interestTransactionId == interestTransactionId)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,debtId,principalMinor,interestMinor,settledAt,createdAt,transactionId,interestTransactionId,note);

@override
String toString() {
  return 'DebtSettlementDto(id: $id, debtId: $debtId, principalMinor: $principalMinor, interestMinor: $interestMinor, settledAt: $settledAt, createdAt: $createdAt, transactionId: $transactionId, interestTransactionId: $interestTransactionId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$DebtSettlementDtoCopyWith<$Res> implements $DebtSettlementDtoCopyWith<$Res> {
  factory _$DebtSettlementDtoCopyWith(_DebtSettlementDto value, $Res Function(_DebtSettlementDto) _then) = __$DebtSettlementDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'debt_id') String debtId,@JsonKey(name: 'principal_minor') int principalMinor,@JsonKey(name: 'interest_minor') int interestMinor,@JsonKey(name: 'settled_at') DateTime settledAt,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'transaction_id') String? transactionId,@JsonKey(name: 'interest_transaction_id') String? interestTransactionId, String? note
});




}
/// @nodoc
class __$DebtSettlementDtoCopyWithImpl<$Res>
    implements _$DebtSettlementDtoCopyWith<$Res> {
  __$DebtSettlementDtoCopyWithImpl(this._self, this._then);

  final _DebtSettlementDto _self;
  final $Res Function(_DebtSettlementDto) _then;

/// Create a copy of DebtSettlementDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? debtId = null,Object? principalMinor = null,Object? interestMinor = null,Object? settledAt = null,Object? createdAt = null,Object? transactionId = freezed,Object? interestTransactionId = freezed,Object? note = freezed,}) {
  return _then(_DebtSettlementDto(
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
mixin _$DebtOriginTransactionDto {

/// Owning ledger UUID.
@JsonKey(name: 'ledger_id') String get ledgerId;/// Source or destination wallet UUID.
@JsonKey(name: 'wallet_id') String get walletId;
/// Create a copy of DebtOriginTransactionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtOriginTransactionDtoCopyWith<DebtOriginTransactionDto> get copyWith => _$DebtOriginTransactionDtoCopyWithImpl<DebtOriginTransactionDto>(this as DebtOriginTransactionDto, _$identity);

  /// Serializes this DebtOriginTransactionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtOriginTransactionDto&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.walletId, walletId) || other.walletId == walletId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ledgerId,walletId);

@override
String toString() {
  return 'DebtOriginTransactionDto(ledgerId: $ledgerId, walletId: $walletId)';
}


}

/// @nodoc
abstract mixin class $DebtOriginTransactionDtoCopyWith<$Res>  {
  factory $DebtOriginTransactionDtoCopyWith(DebtOriginTransactionDto value, $Res Function(DebtOriginTransactionDto) _then) = _$DebtOriginTransactionDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ledger_id') String ledgerId,@JsonKey(name: 'wallet_id') String walletId
});




}
/// @nodoc
class _$DebtOriginTransactionDtoCopyWithImpl<$Res>
    implements $DebtOriginTransactionDtoCopyWith<$Res> {
  _$DebtOriginTransactionDtoCopyWithImpl(this._self, this._then);

  final DebtOriginTransactionDto _self;
  final $Res Function(DebtOriginTransactionDto) _then;

/// Create a copy of DebtOriginTransactionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ledgerId = null,Object? walletId = null,}) {
  return _then(_self.copyWith(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [DebtOriginTransactionDto].
extension DebtOriginTransactionDtoPatterns on DebtOriginTransactionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtOriginTransactionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtOriginTransactionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtOriginTransactionDto value)  $default,){
final _that = this;
switch (_that) {
case _DebtOriginTransactionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtOriginTransactionDto value)?  $default,){
final _that = this;
switch (_that) {
case _DebtOriginTransactionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ledger_id')  String ledgerId, @JsonKey(name: 'wallet_id')  String walletId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtOriginTransactionDto() when $default != null:
return $default(_that.ledgerId,_that.walletId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ledger_id')  String ledgerId, @JsonKey(name: 'wallet_id')  String walletId)  $default,) {final _that = this;
switch (_that) {
case _DebtOriginTransactionDto():
return $default(_that.ledgerId,_that.walletId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ledger_id')  String ledgerId, @JsonKey(name: 'wallet_id')  String walletId)?  $default,) {final _that = this;
switch (_that) {
case _DebtOriginTransactionDto() when $default != null:
return $default(_that.ledgerId,_that.walletId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DebtOriginTransactionDto implements DebtOriginTransactionDto {
  const _DebtOriginTransactionDto({@JsonKey(name: 'ledger_id') required this.ledgerId, @JsonKey(name: 'wallet_id') required this.walletId});
  factory _DebtOriginTransactionDto.fromJson(Map<String, dynamic> json) => _$DebtOriginTransactionDtoFromJson(json);

/// Owning ledger UUID.
@override@JsonKey(name: 'ledger_id') final  String ledgerId;
/// Source or destination wallet UUID.
@override@JsonKey(name: 'wallet_id') final  String walletId;

/// Create a copy of DebtOriginTransactionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtOriginTransactionDtoCopyWith<_DebtOriginTransactionDto> get copyWith => __$DebtOriginTransactionDtoCopyWithImpl<_DebtOriginTransactionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DebtOriginTransactionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtOriginTransactionDto&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.walletId, walletId) || other.walletId == walletId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ledgerId,walletId);

@override
String toString() {
  return 'DebtOriginTransactionDto(ledgerId: $ledgerId, walletId: $walletId)';
}


}

/// @nodoc
abstract mixin class _$DebtOriginTransactionDtoCopyWith<$Res> implements $DebtOriginTransactionDtoCopyWith<$Res> {
  factory _$DebtOriginTransactionDtoCopyWith(_DebtOriginTransactionDto value, $Res Function(_DebtOriginTransactionDto) _then) = __$DebtOriginTransactionDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ledger_id') String ledgerId,@JsonKey(name: 'wallet_id') String walletId
});




}
/// @nodoc
class __$DebtOriginTransactionDtoCopyWithImpl<$Res>
    implements _$DebtOriginTransactionDtoCopyWith<$Res> {
  __$DebtOriginTransactionDtoCopyWithImpl(this._self, this._then);

  final _DebtOriginTransactionDto _self;
  final $Res Function(_DebtOriginTransactionDto) _then;

/// Create a copy of DebtOriginTransactionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? walletId = null,}) {
  return _then(_DebtOriginTransactionDto(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$DebtDto {

/// Unique debt UUID.
 String get id;/// Firebase Auth UID of the owning user.
@JsonKey(name: 'owner_id') String get ownerId;/// Linked counterparty contact UUID.
@JsonKey(name: 'contact_id') String get contactId;/// Backend debt direction code (`receivable` or `payable`).
 String get direction;/// Human-readable short title describing the debt.
 String get title;/// Three-letter ISO 4217 currency code.
@JsonKey(name: 'currency_code') String get currencyCode;/// Original positive principal amount in minor units.
@JsonKey(name: 'principal_minor') int get principalMinor;/// Remaining unpaid principal amount in minor units.
@JsonKey(name: 'remaining_minor') int get remainingMinor;/// Timestamp when the debt originated.
@JsonKey(name: 'issued_at') DateTime get issuedAt;/// Derived status code (`open`, `partial`, or `settled`).
 String get status;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Last update timestamp.
@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Optional expected due date.
@JsonKey(name: 'due_at') DateTime? get dueAt;/// Optional linked origination transaction UUID.
@JsonKey(name: 'origin_transaction_id') String? get originTransactionId;/// Embedded origin transaction ledger/wallet projection returned by PostgREST.
@JsonKey(name: 'origin_transaction') DebtOriginTransactionDto? get originTransaction;/// Optional free-form note.
 String? get note;/// Embedded settlement records returned by PostgREST.
@JsonKey(name: 'debt_settlements') List<DebtSettlementDto> get settlements;
/// Create a copy of DebtDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DebtDtoCopyWith<DebtDto> get copyWith => _$DebtDtoCopyWithImpl<DebtDto>(this as DebtDto, _$identity);

  /// Serializes this DebtDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DebtDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.title, title) || other.title == title)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.originTransactionId, originTransactionId) || other.originTransactionId == originTransactionId)&&(identical(other.originTransaction, originTransaction) || other.originTransaction == originTransaction)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.settlements, settlements));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ownerId,contactId,direction,title,currencyCode,principalMinor,remainingMinor,issuedAt,status,createdAt,updatedAt,dueAt,originTransactionId,originTransaction,note,const DeepCollectionEquality().hash(settlements));

@override
String toString() {
  return 'DebtDto(id: $id, ownerId: $ownerId, contactId: $contactId, direction: $direction, title: $title, currencyCode: $currencyCode, principalMinor: $principalMinor, remainingMinor: $remainingMinor, issuedAt: $issuedAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, dueAt: $dueAt, originTransactionId: $originTransactionId, originTransaction: $originTransaction, note: $note, settlements: $settlements)';
}


}

/// @nodoc
abstract mixin class $DebtDtoCopyWith<$Res>  {
  factory $DebtDtoCopyWith(DebtDto value, $Res Function(DebtDto) _then) = _$DebtDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'owner_id') String ownerId,@JsonKey(name: 'contact_id') String contactId, String direction, String title,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'principal_minor') int principalMinor,@JsonKey(name: 'remaining_minor') int remainingMinor,@JsonKey(name: 'issued_at') DateTime issuedAt, String status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'due_at') DateTime? dueAt,@JsonKey(name: 'origin_transaction_id') String? originTransactionId,@JsonKey(name: 'origin_transaction') DebtOriginTransactionDto? originTransaction, String? note,@JsonKey(name: 'debt_settlements') List<DebtSettlementDto> settlements
});


$DebtOriginTransactionDtoCopyWith<$Res>? get originTransaction;

}
/// @nodoc
class _$DebtDtoCopyWithImpl<$Res>
    implements $DebtDtoCopyWith<$Res> {
  _$DebtDtoCopyWithImpl(this._self, this._then);

  final DebtDto _self;
  final $Res Function(DebtDto) _then;

/// Create a copy of DebtDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? contactId = null,Object? direction = null,Object? title = null,Object? currencyCode = null,Object? principalMinor = null,Object? remainingMinor = null,Object? issuedAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? dueAt = freezed,Object? originTransactionId = freezed,Object? originTransaction = freezed,Object? note = freezed,Object? settlements = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,remainingMinor: null == remainingMinor ? _self.remainingMinor : remainingMinor // ignore: cast_nullable_to_non_nullable
as int,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,originTransactionId: freezed == originTransactionId ? _self.originTransactionId : originTransactionId // ignore: cast_nullable_to_non_nullable
as String?,originTransaction: freezed == originTransaction ? _self.originTransaction : originTransaction // ignore: cast_nullable_to_non_nullable
as DebtOriginTransactionDto?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,settlements: null == settlements ? _self.settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<DebtSettlementDto>,
  ));
}
/// Create a copy of DebtDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DebtOriginTransactionDtoCopyWith<$Res>? get originTransaction {
    if (_self.originTransaction == null) {
    return null;
  }

  return $DebtOriginTransactionDtoCopyWith<$Res>(_self.originTransaction!, (value) {
    return _then(_self.copyWith(originTransaction: value));
  });
}
}


/// Adds pattern-matching-related methods to [DebtDto].
extension DebtDtoPatterns on DebtDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DebtDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DebtDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DebtDto value)  $default,){
final _that = this;
switch (_that) {
case _DebtDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DebtDto value)?  $default,){
final _that = this;
switch (_that) {
case _DebtDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'contact_id')  String contactId,  String direction,  String title, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'principal_minor')  int principalMinor, @JsonKey(name: 'remaining_minor')  int remainingMinor, @JsonKey(name: 'issued_at')  DateTime issuedAt,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'origin_transaction_id')  String? originTransactionId, @JsonKey(name: 'origin_transaction')  DebtOriginTransactionDto? originTransaction,  String? note, @JsonKey(name: 'debt_settlements')  List<DebtSettlementDto> settlements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DebtDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.remainingMinor,_that.issuedAt,_that.status,_that.createdAt,_that.updatedAt,_that.dueAt,_that.originTransactionId,_that.originTransaction,_that.note,_that.settlements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'contact_id')  String contactId,  String direction,  String title, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'principal_minor')  int principalMinor, @JsonKey(name: 'remaining_minor')  int remainingMinor, @JsonKey(name: 'issued_at')  DateTime issuedAt,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'origin_transaction_id')  String? originTransactionId, @JsonKey(name: 'origin_transaction')  DebtOriginTransactionDto? originTransaction,  String? note, @JsonKey(name: 'debt_settlements')  List<DebtSettlementDto> settlements)  $default,) {final _that = this;
switch (_that) {
case _DebtDto():
return $default(_that.id,_that.ownerId,_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.remainingMinor,_that.issuedAt,_that.status,_that.createdAt,_that.updatedAt,_that.dueAt,_that.originTransactionId,_that.originTransaction,_that.note,_that.settlements);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'owner_id')  String ownerId, @JsonKey(name: 'contact_id')  String contactId,  String direction,  String title, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'principal_minor')  int principalMinor, @JsonKey(name: 'remaining_minor')  int remainingMinor, @JsonKey(name: 'issued_at')  DateTime issuedAt,  String status, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'due_at')  DateTime? dueAt, @JsonKey(name: 'origin_transaction_id')  String? originTransactionId, @JsonKey(name: 'origin_transaction')  DebtOriginTransactionDto? originTransaction,  String? note, @JsonKey(name: 'debt_settlements')  List<DebtSettlementDto> settlements)?  $default,) {final _that = this;
switch (_that) {
case _DebtDto() when $default != null:
return $default(_that.id,_that.ownerId,_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.remainingMinor,_that.issuedAt,_that.status,_that.createdAt,_that.updatedAt,_that.dueAt,_that.originTransactionId,_that.originTransaction,_that.note,_that.settlements);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DebtDto implements DebtDto {
  const _DebtDto({required this.id, @JsonKey(name: 'owner_id') required this.ownerId, @JsonKey(name: 'contact_id') required this.contactId, required this.direction, required this.title, @JsonKey(name: 'currency_code') required this.currencyCode, @JsonKey(name: 'principal_minor') required this.principalMinor, @JsonKey(name: 'remaining_minor') required this.remainingMinor, @JsonKey(name: 'issued_at') required this.issuedAt, required this.status, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'due_at') this.dueAt, @JsonKey(name: 'origin_transaction_id') this.originTransactionId, @JsonKey(name: 'origin_transaction') this.originTransaction, this.note, @JsonKey(name: 'debt_settlements') final  List<DebtSettlementDto> settlements = const <DebtSettlementDto>[]}): _settlements = settlements;
  factory _DebtDto.fromJson(Map<String, dynamic> json) => _$DebtDtoFromJson(json);

/// Unique debt UUID.
@override final  String id;
/// Firebase Auth UID of the owning user.
@override@JsonKey(name: 'owner_id') final  String ownerId;
/// Linked counterparty contact UUID.
@override@JsonKey(name: 'contact_id') final  String contactId;
/// Backend debt direction code (`receivable` or `payable`).
@override final  String direction;
/// Human-readable short title describing the debt.
@override final  String title;
/// Three-letter ISO 4217 currency code.
@override@JsonKey(name: 'currency_code') final  String currencyCode;
/// Original positive principal amount in minor units.
@override@JsonKey(name: 'principal_minor') final  int principalMinor;
/// Remaining unpaid principal amount in minor units.
@override@JsonKey(name: 'remaining_minor') final  int remainingMinor;
/// Timestamp when the debt originated.
@override@JsonKey(name: 'issued_at') final  DateTime issuedAt;
/// Derived status code (`open`, `partial`, or `settled`).
@override final  String status;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Last update timestamp.
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Optional expected due date.
@override@JsonKey(name: 'due_at') final  DateTime? dueAt;
/// Optional linked origination transaction UUID.
@override@JsonKey(name: 'origin_transaction_id') final  String? originTransactionId;
/// Embedded origin transaction ledger/wallet projection returned by PostgREST.
@override@JsonKey(name: 'origin_transaction') final  DebtOriginTransactionDto? originTransaction;
/// Optional free-form note.
@override final  String? note;
/// Embedded settlement records returned by PostgREST.
 final  List<DebtSettlementDto> _settlements;
/// Embedded settlement records returned by PostgREST.
@override@JsonKey(name: 'debt_settlements') List<DebtSettlementDto> get settlements {
  if (_settlements is EqualUnmodifiableListView) return _settlements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_settlements);
}


/// Create a copy of DebtDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DebtDtoCopyWith<_DebtDto> get copyWith => __$DebtDtoCopyWithImpl<_DebtDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DebtDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DebtDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.title, title) || other.title == title)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.originTransactionId, originTransactionId) || other.originTransactionId == originTransactionId)&&(identical(other.originTransaction, originTransaction) || other.originTransaction == originTransaction)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._settlements, _settlements));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ownerId,contactId,direction,title,currencyCode,principalMinor,remainingMinor,issuedAt,status,createdAt,updatedAt,dueAt,originTransactionId,originTransaction,note,const DeepCollectionEquality().hash(_settlements));

@override
String toString() {
  return 'DebtDto(id: $id, ownerId: $ownerId, contactId: $contactId, direction: $direction, title: $title, currencyCode: $currencyCode, principalMinor: $principalMinor, remainingMinor: $remainingMinor, issuedAt: $issuedAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, dueAt: $dueAt, originTransactionId: $originTransactionId, originTransaction: $originTransaction, note: $note, settlements: $settlements)';
}


}

/// @nodoc
abstract mixin class _$DebtDtoCopyWith<$Res> implements $DebtDtoCopyWith<$Res> {
  factory _$DebtDtoCopyWith(_DebtDto value, $Res Function(_DebtDto) _then) = __$DebtDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'owner_id') String ownerId,@JsonKey(name: 'contact_id') String contactId, String direction, String title,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'principal_minor') int principalMinor,@JsonKey(name: 'remaining_minor') int remainingMinor,@JsonKey(name: 'issued_at') DateTime issuedAt, String status,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'due_at') DateTime? dueAt,@JsonKey(name: 'origin_transaction_id') String? originTransactionId,@JsonKey(name: 'origin_transaction') DebtOriginTransactionDto? originTransaction, String? note,@JsonKey(name: 'debt_settlements') List<DebtSettlementDto> settlements
});


@override $DebtOriginTransactionDtoCopyWith<$Res>? get originTransaction;

}
/// @nodoc
class __$DebtDtoCopyWithImpl<$Res>
    implements _$DebtDtoCopyWith<$Res> {
  __$DebtDtoCopyWithImpl(this._self, this._then);

  final _DebtDto _self;
  final $Res Function(_DebtDto) _then;

/// Create a copy of DebtDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? contactId = null,Object? direction = null,Object? title = null,Object? currencyCode = null,Object? principalMinor = null,Object? remainingMinor = null,Object? issuedAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? dueAt = freezed,Object? originTransactionId = freezed,Object? originTransaction = freezed,Object? note = freezed,Object? settlements = null,}) {
  return _then(_DebtDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,remainingMinor: null == remainingMinor ? _self.remainingMinor : remainingMinor // ignore: cast_nullable_to_non_nullable
as int,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,originTransactionId: freezed == originTransactionId ? _self.originTransactionId : originTransactionId // ignore: cast_nullable_to_non_nullable
as String?,originTransaction: freezed == originTransaction ? _self.originTransaction : originTransaction // ignore: cast_nullable_to_non_nullable
as DebtOriginTransactionDto?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,settlements: null == settlements ? _self._settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<DebtSettlementDto>,
  ));
}

/// Create a copy of DebtDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DebtOriginTransactionDtoCopyWith<$Res>? get originTransaction {
    if (_self.originTransaction == null) {
    return null;
  }

  return $DebtOriginTransactionDtoCopyWith<$Res>(_self.originTransaction!, (value) {
    return _then(_self.copyWith(originTransaction: value));
  });
}
}

// dart format on
