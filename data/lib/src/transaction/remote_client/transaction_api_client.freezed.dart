// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction_api_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransactionCreateRequestDto {

/// Owning ledger UUID.
@JsonKey(name: 'ledger_id') String get ledgerId;/// Backend transaction type code (`expense`, `income`, or `transfer`).
 String get type;/// Cash-basis timestamp serialized as UTC ISO 8601.
@JsonKey(name: 'transacted_at') String get transactedAt;/// Accrual-basis timestamp serialized as UTC ISO 8601.
@JsonKey(name: 'incurred_at') String get incurredAt;/// Source wallet UUID.
@JsonKey(name: 'wallet_id') String get walletId;/// Positive transaction amount in minor units of [currencyCode].
@JsonKey(name: 'amount_minor') int get amountMinor;/// Three-letter ISO 4217 currency code of the source wallet.
@JsonKey(name: 'currency_code') String get currencyCode;/// Snapshot exchange rate to the ledger base currency.
@JsonKey(name: 'exchange_rate') double get exchangeRate;/// Positive transaction amount in minor units of the ledger base currency.
@JsonKey(name: 'base_amount_minor') int get baseAmountMinor;/// Category UUID for `expense` and `income` entries (`null` for `transfer`).
@JsonKey(name: 'category_id') String? get categoryId;/// Destination wallet UUID for `transfer` entries (`null` for `expense` and `income`).
@JsonKey(name: 'destination_wallet_id') String? get destinationWalletId;/// Positive received amount in minor units for `transfer` entries.
@JsonKey(name: 'destination_amount_minor') int? get destinationAmountMinor;/// Three-letter ISO 4217 currency code of the destination wallet for `transfer` entries.
@JsonKey(name: 'destination_currency_code') String? get destinationCurrencyCode;/// Optional trimmed human-readable description.
 String? get description;/// Optional trimmed free-form note.
 String? get note;
/// Create a copy of TransactionCreateRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionCreateRequestDtoCopyWith<TransactionCreateRequestDto> get copyWith => _$TransactionCreateRequestDtoCopyWithImpl<TransactionCreateRequestDto>(this as TransactionCreateRequestDto, _$identity);

  /// Serializes this TransactionCreateRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionCreateRequestDto&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note);

@override
String toString() {
  return 'TransactionCreateRequestDto(ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note)';
}


}

/// @nodoc
abstract mixin class $TransactionCreateRequestDtoCopyWith<$Res>  {
  factory $TransactionCreateRequestDtoCopyWith(TransactionCreateRequestDto value, $Res Function(TransactionCreateRequestDto) _then) = _$TransactionCreateRequestDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'ledger_id') String ledgerId, String type,@JsonKey(name: 'transacted_at') String transactedAt,@JsonKey(name: 'incurred_at') String incurredAt,@JsonKey(name: 'wallet_id') String walletId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'exchange_rate') double exchangeRate,@JsonKey(name: 'base_amount_minor') int baseAmountMinor,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'destination_wallet_id') String? destinationWalletId,@JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,@JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode, String? description, String? note
});




}
/// @nodoc
class _$TransactionCreateRequestDtoCopyWithImpl<$Res>
    implements $TransactionCreateRequestDtoCopyWith<$Res> {
  _$TransactionCreateRequestDtoCopyWithImpl(this._self, this._then);

  final TransactionCreateRequestDto _self;
  final $Res Function(TransactionCreateRequestDto) _then;

/// Create a copy of TransactionCreateRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as String,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionCreateRequestDto].
extension TransactionCreateRequestDtoPatterns on TransactionCreateRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionCreateRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionCreateRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionCreateRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _TransactionCreateRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionCreateRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionCreateRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'ledger_id')  String ledgerId,  String type, @JsonKey(name: 'transacted_at')  String transactedAt, @JsonKey(name: 'incurred_at')  String incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate')  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionCreateRequestDto() when $default != null:
return $default(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'ledger_id')  String ledgerId,  String type, @JsonKey(name: 'transacted_at')  String transactedAt, @JsonKey(name: 'incurred_at')  String incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate')  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note)  $default,) {final _that = this;
switch (_that) {
case _TransactionCreateRequestDto():
return $default(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'ledger_id')  String ledgerId,  String type, @JsonKey(name: 'transacted_at')  String transactedAt, @JsonKey(name: 'incurred_at')  String incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate')  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _TransactionCreateRequestDto() when $default != null:
return $default(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionCreateRequestDto implements TransactionCreateRequestDto {
  const _TransactionCreateRequestDto({@JsonKey(name: 'ledger_id') required this.ledgerId, required this.type, @JsonKey(name: 'transacted_at') required this.transactedAt, @JsonKey(name: 'incurred_at') required this.incurredAt, @JsonKey(name: 'wallet_id') required this.walletId, @JsonKey(name: 'amount_minor') required this.amountMinor, @JsonKey(name: 'currency_code') required this.currencyCode, @JsonKey(name: 'exchange_rate') required this.exchangeRate, @JsonKey(name: 'base_amount_minor') required this.baseAmountMinor, @JsonKey(name: 'category_id') this.categoryId, @JsonKey(name: 'destination_wallet_id') this.destinationWalletId, @JsonKey(name: 'destination_amount_minor') this.destinationAmountMinor, @JsonKey(name: 'destination_currency_code') this.destinationCurrencyCode, this.description, this.note});
  factory _TransactionCreateRequestDto.fromJson(Map<String, dynamic> json) => _$TransactionCreateRequestDtoFromJson(json);

/// Owning ledger UUID.
@override@JsonKey(name: 'ledger_id') final  String ledgerId;
/// Backend transaction type code (`expense`, `income`, or `transfer`).
@override final  String type;
/// Cash-basis timestamp serialized as UTC ISO 8601.
@override@JsonKey(name: 'transacted_at') final  String transactedAt;
/// Accrual-basis timestamp serialized as UTC ISO 8601.
@override@JsonKey(name: 'incurred_at') final  String incurredAt;
/// Source wallet UUID.
@override@JsonKey(name: 'wallet_id') final  String walletId;
/// Positive transaction amount in minor units of [currencyCode].
@override@JsonKey(name: 'amount_minor') final  int amountMinor;
/// Three-letter ISO 4217 currency code of the source wallet.
@override@JsonKey(name: 'currency_code') final  String currencyCode;
/// Snapshot exchange rate to the ledger base currency.
@override@JsonKey(name: 'exchange_rate') final  double exchangeRate;
/// Positive transaction amount in minor units of the ledger base currency.
@override@JsonKey(name: 'base_amount_minor') final  int baseAmountMinor;
/// Category UUID for `expense` and `income` entries (`null` for `transfer`).
@override@JsonKey(name: 'category_id') final  String? categoryId;
/// Destination wallet UUID for `transfer` entries (`null` for `expense` and `income`).
@override@JsonKey(name: 'destination_wallet_id') final  String? destinationWalletId;
/// Positive received amount in minor units for `transfer` entries.
@override@JsonKey(name: 'destination_amount_minor') final  int? destinationAmountMinor;
/// Three-letter ISO 4217 currency code of the destination wallet for `transfer` entries.
@override@JsonKey(name: 'destination_currency_code') final  String? destinationCurrencyCode;
/// Optional trimmed human-readable description.
@override final  String? description;
/// Optional trimmed free-form note.
@override final  String? note;

/// Create a copy of TransactionCreateRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionCreateRequestDtoCopyWith<_TransactionCreateRequestDto> get copyWith => __$TransactionCreateRequestDtoCopyWithImpl<_TransactionCreateRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionCreateRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionCreateRequestDto&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note);

@override
String toString() {
  return 'TransactionCreateRequestDto(ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note)';
}


}

/// @nodoc
abstract mixin class _$TransactionCreateRequestDtoCopyWith<$Res> implements $TransactionCreateRequestDtoCopyWith<$Res> {
  factory _$TransactionCreateRequestDtoCopyWith(_TransactionCreateRequestDto value, $Res Function(_TransactionCreateRequestDto) _then) = __$TransactionCreateRequestDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'ledger_id') String ledgerId, String type,@JsonKey(name: 'transacted_at') String transactedAt,@JsonKey(name: 'incurred_at') String incurredAt,@JsonKey(name: 'wallet_id') String walletId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'exchange_rate') double exchangeRate,@JsonKey(name: 'base_amount_minor') int baseAmountMinor,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'destination_wallet_id') String? destinationWalletId,@JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,@JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode, String? description, String? note
});




}
/// @nodoc
class __$TransactionCreateRequestDtoCopyWithImpl<$Res>
    implements _$TransactionCreateRequestDtoCopyWith<$Res> {
  __$TransactionCreateRequestDtoCopyWithImpl(this._self, this._then);

  final _TransactionCreateRequestDto _self;
  final $Res Function(_TransactionCreateRequestDto) _then;

/// Create a copy of TransactionCreateRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,}) {
  return _then(_TransactionCreateRequestDto(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as String,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TransactionUpdateRequestDto {

/// Backend transaction type code (`expense`, `income`, or `transfer`).
 String get type;/// Cash-basis timestamp serialized as UTC ISO 8601.
@JsonKey(name: 'transacted_at') String get transactedAt;/// Accrual-basis timestamp serialized as UTC ISO 8601.
@JsonKey(name: 'incurred_at') String get incurredAt;/// Source wallet UUID.
@JsonKey(name: 'wallet_id') String get walletId;/// Positive transaction amount in minor units of [currencyCode].
@JsonKey(name: 'amount_minor') int get amountMinor;/// Three-letter ISO 4217 currency code of the source wallet.
@JsonKey(name: 'currency_code') String get currencyCode;/// Snapshot exchange rate to the ledger base currency.
@JsonKey(name: 'exchange_rate') double get exchangeRate;/// Positive transaction amount in minor units of the ledger base currency.
@JsonKey(name: 'base_amount_minor') int get baseAmountMinor;/// Category UUID for `expense` and `income` entries (`null` for `transfer`).
@JsonKey(name: 'category_id') String? get categoryId;/// Destination wallet UUID for `transfer` entries (`null` for `expense` and `income`).
@JsonKey(name: 'destination_wallet_id') String? get destinationWalletId;/// Positive received amount in minor units for `transfer` entries.
@JsonKey(name: 'destination_amount_minor') int? get destinationAmountMinor;/// Three-letter ISO 4217 currency code of the destination wallet for `transfer` entries.
@JsonKey(name: 'destination_currency_code') String? get destinationCurrencyCode;/// Optional trimmed human-readable description.
 String? get description;/// Optional trimmed free-form note.
 String? get note;
/// Create a copy of TransactionUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionUpdateRequestDtoCopyWith<TransactionUpdateRequestDto> get copyWith => _$TransactionUpdateRequestDtoCopyWithImpl<TransactionUpdateRequestDto>(this as TransactionUpdateRequestDto, _$identity);

  /// Serializes this TransactionUpdateRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionUpdateRequestDto&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note);

@override
String toString() {
  return 'TransactionUpdateRequestDto(type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note)';
}


}

/// @nodoc
abstract mixin class $TransactionUpdateRequestDtoCopyWith<$Res>  {
  factory $TransactionUpdateRequestDtoCopyWith(TransactionUpdateRequestDto value, $Res Function(TransactionUpdateRequestDto) _then) = _$TransactionUpdateRequestDtoCopyWithImpl;
@useResult
$Res call({
 String type,@JsonKey(name: 'transacted_at') String transactedAt,@JsonKey(name: 'incurred_at') String incurredAt,@JsonKey(name: 'wallet_id') String walletId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'exchange_rate') double exchangeRate,@JsonKey(name: 'base_amount_minor') int baseAmountMinor,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'destination_wallet_id') String? destinationWalletId,@JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,@JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode, String? description, String? note
});




}
/// @nodoc
class _$TransactionUpdateRequestDtoCopyWithImpl<$Res>
    implements $TransactionUpdateRequestDtoCopyWith<$Res> {
  _$TransactionUpdateRequestDtoCopyWithImpl(this._self, this._then);

  final TransactionUpdateRequestDto _self;
  final $Res Function(TransactionUpdateRequestDto) _then;

/// Create a copy of TransactionUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as String,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionUpdateRequestDto].
extension TransactionUpdateRequestDtoPatterns on TransactionUpdateRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionUpdateRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionUpdateRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionUpdateRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _TransactionUpdateRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionUpdateRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionUpdateRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type, @JsonKey(name: 'transacted_at')  String transactedAt, @JsonKey(name: 'incurred_at')  String incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate')  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionUpdateRequestDto() when $default != null:
return $default(_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type, @JsonKey(name: 'transacted_at')  String transactedAt, @JsonKey(name: 'incurred_at')  String incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate')  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note)  $default,) {final _that = this;
switch (_that) {
case _TransactionUpdateRequestDto():
return $default(_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type, @JsonKey(name: 'transacted_at')  String transactedAt, @JsonKey(name: 'incurred_at')  String incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate')  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _TransactionUpdateRequestDto() when $default != null:
return $default(_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionUpdateRequestDto implements TransactionUpdateRequestDto {
  const _TransactionUpdateRequestDto({required this.type, @JsonKey(name: 'transacted_at') required this.transactedAt, @JsonKey(name: 'incurred_at') required this.incurredAt, @JsonKey(name: 'wallet_id') required this.walletId, @JsonKey(name: 'amount_minor') required this.amountMinor, @JsonKey(name: 'currency_code') required this.currencyCode, @JsonKey(name: 'exchange_rate') required this.exchangeRate, @JsonKey(name: 'base_amount_minor') required this.baseAmountMinor, @JsonKey(name: 'category_id') this.categoryId, @JsonKey(name: 'destination_wallet_id') this.destinationWalletId, @JsonKey(name: 'destination_amount_minor') this.destinationAmountMinor, @JsonKey(name: 'destination_currency_code') this.destinationCurrencyCode, this.description, this.note});
  factory _TransactionUpdateRequestDto.fromJson(Map<String, dynamic> json) => _$TransactionUpdateRequestDtoFromJson(json);

/// Backend transaction type code (`expense`, `income`, or `transfer`).
@override final  String type;
/// Cash-basis timestamp serialized as UTC ISO 8601.
@override@JsonKey(name: 'transacted_at') final  String transactedAt;
/// Accrual-basis timestamp serialized as UTC ISO 8601.
@override@JsonKey(name: 'incurred_at') final  String incurredAt;
/// Source wallet UUID.
@override@JsonKey(name: 'wallet_id') final  String walletId;
/// Positive transaction amount in minor units of [currencyCode].
@override@JsonKey(name: 'amount_minor') final  int amountMinor;
/// Three-letter ISO 4217 currency code of the source wallet.
@override@JsonKey(name: 'currency_code') final  String currencyCode;
/// Snapshot exchange rate to the ledger base currency.
@override@JsonKey(name: 'exchange_rate') final  double exchangeRate;
/// Positive transaction amount in minor units of the ledger base currency.
@override@JsonKey(name: 'base_amount_minor') final  int baseAmountMinor;
/// Category UUID for `expense` and `income` entries (`null` for `transfer`).
@override@JsonKey(name: 'category_id') final  String? categoryId;
/// Destination wallet UUID for `transfer` entries (`null` for `expense` and `income`).
@override@JsonKey(name: 'destination_wallet_id') final  String? destinationWalletId;
/// Positive received amount in minor units for `transfer` entries.
@override@JsonKey(name: 'destination_amount_minor') final  int? destinationAmountMinor;
/// Three-letter ISO 4217 currency code of the destination wallet for `transfer` entries.
@override@JsonKey(name: 'destination_currency_code') final  String? destinationCurrencyCode;
/// Optional trimmed human-readable description.
@override final  String? description;
/// Optional trimmed free-form note.
@override final  String? note;

/// Create a copy of TransactionUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionUpdateRequestDtoCopyWith<_TransactionUpdateRequestDto> get copyWith => __$TransactionUpdateRequestDtoCopyWithImpl<_TransactionUpdateRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionUpdateRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionUpdateRequestDto&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note);

@override
String toString() {
  return 'TransactionUpdateRequestDto(type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note)';
}


}

/// @nodoc
abstract mixin class _$TransactionUpdateRequestDtoCopyWith<$Res> implements $TransactionUpdateRequestDtoCopyWith<$Res> {
  factory _$TransactionUpdateRequestDtoCopyWith(_TransactionUpdateRequestDto value, $Res Function(_TransactionUpdateRequestDto) _then) = __$TransactionUpdateRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String type,@JsonKey(name: 'transacted_at') String transactedAt,@JsonKey(name: 'incurred_at') String incurredAt,@JsonKey(name: 'wallet_id') String walletId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'exchange_rate') double exchangeRate,@JsonKey(name: 'base_amount_minor') int baseAmountMinor,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'destination_wallet_id') String? destinationWalletId,@JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,@JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode, String? description, String? note
});




}
/// @nodoc
class __$TransactionUpdateRequestDtoCopyWithImpl<$Res>
    implements _$TransactionUpdateRequestDtoCopyWith<$Res> {
  __$TransactionUpdateRequestDtoCopyWithImpl(this._self, this._then);

  final _TransactionUpdateRequestDto _self;
  final $Res Function(_TransactionUpdateRequestDto) _then;

/// Create a copy of TransactionUpdateRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,}) {
  return _then(_TransactionUpdateRequestDto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as String,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TransactionDto {

/// Unique transaction UUID.
 String get id;/// Owning ledger UUID.
@JsonKey(name: 'ledger_id') String get ledgerId;/// Backend transaction type code (`expense`, `income`, or `transfer`).
 String get type;/// Cash-basis transaction timestamp.
@JsonKey(name: 'transacted_at') DateTime get transactedAt;/// Accrual-basis transaction timestamp.
@JsonKey(name: 'incurred_at') DateTime get incurredAt;/// Source wallet UUID.
@JsonKey(name: 'wallet_id') String get walletId;/// Positive amount in minor units of [currencyCode].
@JsonKey(name: 'amount_minor') int get amountMinor;/// Three-letter ISO 4217 currency code of the source wallet.
@JsonKey(name: 'currency_code') String get currencyCode;/// Snapshot exchange rate from [currencyCode] to ledger base currency.
@JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble) double get exchangeRate;/// Positive amount in minor units of the ledger's base currency.
@JsonKey(name: 'base_amount_minor') int get baseAmountMinor;/// Firebase Auth UID of the creator.
@JsonKey(name: 'created_by') String get createdBy;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Last update timestamp.
@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Optional category UUID for `expense` and `income` entries.
@JsonKey(name: 'category_id') String? get categoryId;/// Optional destination wallet UUID for `transfer` entries.
@JsonKey(name: 'destination_wallet_id') String? get destinationWalletId;/// Optional received minor-unit amount for `transfer` entries.
@JsonKey(name: 'destination_amount_minor') int? get destinationAmountMinor;/// Optional destination currency code for `transfer` entries.
@JsonKey(name: 'destination_currency_code') String? get destinationCurrencyCode;/// Optional human-readable description.
 String? get description;/// Optional user note.
 String? get note;/// Optional grouping identifier linking related entries (such as principal and interest repayments).
@JsonKey(name: 'group_id') String? get groupId;/// Identifiers of contacts tagged on this transaction via `public.transaction_contacts`.
@JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds) List<String> get contactIds;/// Optional embedded event reminder attached to this `expense` transaction via `public.reminders`.
@JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false) TransactionReminderDto? get reminder;/// Optional embedded counterparty from `public.debts!origin_transaction_id` for `lend`/`borrow` entries.
@JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false) TransactionDebtContactDto? get originDebtContact;/// Optional embedded counterparty from `public.debt_settlements!transaction_id` for `repay_in`/`repay_out` entries.
@JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) TransactionDebtContactDto? get settlementDebtContact;/// Optional embedded counterparty from `public.debt_settlements!interest_transaction_id` for interest entries.
@JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) TransactionDebtContactDto? get settlementInterestDebtContact;
/// Create a copy of TransactionDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransactionDtoCopyWith<TransactionDto> get copyWith => _$TransactionDtoCopyWithImpl<TransactionDto>(this as TransactionDto, _$identity);

  /// Serializes this TransactionDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransactionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&const DeepCollectionEquality().equals(other.contactIds, contactIds)&&(identical(other.reminder, reminder) || other.reminder == reminder)&&(identical(other.originDebtContact, originDebtContact) || other.originDebtContact == originDebtContact)&&(identical(other.settlementDebtContact, settlementDebtContact) || other.settlementDebtContact == settlementDebtContact)&&(identical(other.settlementInterestDebtContact, settlementInterestDebtContact) || other.settlementInterestDebtContact == settlementInterestDebtContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,createdBy,createdAt,updatedAt,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,groupId,const DeepCollectionEquality().hash(contactIds),reminder,originDebtContact,settlementDebtContact,settlementInterestDebtContact]);

@override
String toString() {
  return 'TransactionDto(id: $id, ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, groupId: $groupId, contactIds: $contactIds, reminder: $reminder, originDebtContact: $originDebtContact, settlementDebtContact: $settlementDebtContact, settlementInterestDebtContact: $settlementInterestDebtContact)';
}


}

/// @nodoc
abstract mixin class $TransactionDtoCopyWith<$Res>  {
  factory $TransactionDtoCopyWith(TransactionDto value, $Res Function(TransactionDto) _then) = _$TransactionDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'ledger_id') String ledgerId, String type,@JsonKey(name: 'transacted_at') DateTime transactedAt,@JsonKey(name: 'incurred_at') DateTime incurredAt,@JsonKey(name: 'wallet_id') String walletId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble) double exchangeRate,@JsonKey(name: 'base_amount_minor') int baseAmountMinor,@JsonKey(name: 'created_by') String createdBy,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'destination_wallet_id') String? destinationWalletId,@JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,@JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode, String? description, String? note,@JsonKey(name: 'group_id') String? groupId,@JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds) List<String> contactIds,@JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false) TransactionReminderDto? reminder,@JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false) TransactionDebtContactDto? originDebtContact,@JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) TransactionDebtContactDto? settlementDebtContact,@JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) TransactionDebtContactDto? settlementInterestDebtContact
});




}
/// @nodoc
class _$TransactionDtoCopyWithImpl<$Res>
    implements $TransactionDtoCopyWith<$Res> {
  _$TransactionDtoCopyWithImpl(this._self, this._then);

  final TransactionDto _self;
  final $Res Function(TransactionDto) _then;

/// Create a copy of TransactionDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? createdBy = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? groupId = freezed,Object? contactIds = null,Object? reminder = freezed,Object? originDebtContact = freezed,Object? settlementDebtContact = freezed,Object? settlementInterestDebtContact = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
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
as List<String>,reminder: freezed == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as TransactionReminderDto?,originDebtContact: freezed == originDebtContact ? _self.originDebtContact : originDebtContact // ignore: cast_nullable_to_non_nullable
as TransactionDebtContactDto?,settlementDebtContact: freezed == settlementDebtContact ? _self.settlementDebtContact : settlementDebtContact // ignore: cast_nullable_to_non_nullable
as TransactionDebtContactDto?,settlementInterestDebtContact: freezed == settlementInterestDebtContact ? _self.settlementInterestDebtContact : settlementInterestDebtContact // ignore: cast_nullable_to_non_nullable
as TransactionDebtContactDto?,
  ));
}

}


/// Adds pattern-matching-related methods to [TransactionDto].
extension TransactionDtoPatterns on TransactionDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransactionDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransactionDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransactionDto value)  $default,){
final _that = this;
switch (_that) {
case _TransactionDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransactionDto value)?  $default,){
final _that = this;
switch (_that) {
case _TransactionDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String type, @JsonKey(name: 'transacted_at')  DateTime transactedAt, @JsonKey(name: 'incurred_at')  DateTime incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble)  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'created_by')  String createdBy, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note, @JsonKey(name: 'group_id')  String? groupId, @JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds)  List<String> contactIds, @JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false)  TransactionReminderDto? reminder, @JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false)  TransactionDebtContactDto? originDebtContact, @JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)  TransactionDebtContactDto? settlementDebtContact, @JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)  TransactionDebtContactDto? settlementInterestDebtContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransactionDto() when $default != null:
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId,_that.contactIds,_that.reminder,_that.originDebtContact,_that.settlementDebtContact,_that.settlementInterestDebtContact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String type, @JsonKey(name: 'transacted_at')  DateTime transactedAt, @JsonKey(name: 'incurred_at')  DateTime incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble)  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'created_by')  String createdBy, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note, @JsonKey(name: 'group_id')  String? groupId, @JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds)  List<String> contactIds, @JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false)  TransactionReminderDto? reminder, @JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false)  TransactionDebtContactDto? originDebtContact, @JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)  TransactionDebtContactDto? settlementDebtContact, @JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)  TransactionDebtContactDto? settlementInterestDebtContact)  $default,) {final _that = this;
switch (_that) {
case _TransactionDto():
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId,_that.contactIds,_that.reminder,_that.originDebtContact,_that.settlementDebtContact,_that.settlementInterestDebtContact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String type, @JsonKey(name: 'transacted_at')  DateTime transactedAt, @JsonKey(name: 'incurred_at')  DateTime incurredAt, @JsonKey(name: 'wallet_id')  String walletId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'currency_code')  String currencyCode, @JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble)  double exchangeRate, @JsonKey(name: 'base_amount_minor')  int baseAmountMinor, @JsonKey(name: 'created_by')  String createdBy, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'category_id')  String? categoryId, @JsonKey(name: 'destination_wallet_id')  String? destinationWalletId, @JsonKey(name: 'destination_amount_minor')  int? destinationAmountMinor, @JsonKey(name: 'destination_currency_code')  String? destinationCurrencyCode,  String? description,  String? note, @JsonKey(name: 'group_id')  String? groupId, @JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds)  List<String> contactIds, @JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false)  TransactionReminderDto? reminder, @JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false)  TransactionDebtContactDto? originDebtContact, @JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)  TransactionDebtContactDto? settlementDebtContact, @JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false)  TransactionDebtContactDto? settlementInterestDebtContact)?  $default,) {final _that = this;
switch (_that) {
case _TransactionDto() when $default != null:
return $default(_that.id,_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.createdBy,_that.createdAt,_that.updatedAt,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.groupId,_that.contactIds,_that.reminder,_that.originDebtContact,_that.settlementDebtContact,_that.settlementInterestDebtContact);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransactionDto implements TransactionDto {
  const _TransactionDto({required this.id, @JsonKey(name: 'ledger_id') required this.ledgerId, required this.type, @JsonKey(name: 'transacted_at') required this.transactedAt, @JsonKey(name: 'incurred_at') required this.incurredAt, @JsonKey(name: 'wallet_id') required this.walletId, @JsonKey(name: 'amount_minor') required this.amountMinor, @JsonKey(name: 'currency_code') required this.currencyCode, @JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble) required this.exchangeRate, @JsonKey(name: 'base_amount_minor') required this.baseAmountMinor, @JsonKey(name: 'created_by') required this.createdBy, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'category_id') this.categoryId, @JsonKey(name: 'destination_wallet_id') this.destinationWalletId, @JsonKey(name: 'destination_amount_minor') this.destinationAmountMinor, @JsonKey(name: 'destination_currency_code') this.destinationCurrencyCode, this.description, this.note, @JsonKey(name: 'group_id') this.groupId, @JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds) final  List<String> contactIds = const <String>[], @JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false) this.reminder, @JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false) this.originDebtContact, @JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) this.settlementDebtContact, @JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) this.settlementInterestDebtContact}): _contactIds = contactIds;
  factory _TransactionDto.fromJson(Map<String, dynamic> json) => _$TransactionDtoFromJson(json);

/// Unique transaction UUID.
@override final  String id;
/// Owning ledger UUID.
@override@JsonKey(name: 'ledger_id') final  String ledgerId;
/// Backend transaction type code (`expense`, `income`, or `transfer`).
@override final  String type;
/// Cash-basis transaction timestamp.
@override@JsonKey(name: 'transacted_at') final  DateTime transactedAt;
/// Accrual-basis transaction timestamp.
@override@JsonKey(name: 'incurred_at') final  DateTime incurredAt;
/// Source wallet UUID.
@override@JsonKey(name: 'wallet_id') final  String walletId;
/// Positive amount in minor units of [currencyCode].
@override@JsonKey(name: 'amount_minor') final  int amountMinor;
/// Three-letter ISO 4217 currency code of the source wallet.
@override@JsonKey(name: 'currency_code') final  String currencyCode;
/// Snapshot exchange rate from [currencyCode] to ledger base currency.
@override@JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble) final  double exchangeRate;
/// Positive amount in minor units of the ledger's base currency.
@override@JsonKey(name: 'base_amount_minor') final  int baseAmountMinor;
/// Firebase Auth UID of the creator.
@override@JsonKey(name: 'created_by') final  String createdBy;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Last update timestamp.
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Optional category UUID for `expense` and `income` entries.
@override@JsonKey(name: 'category_id') final  String? categoryId;
/// Optional destination wallet UUID for `transfer` entries.
@override@JsonKey(name: 'destination_wallet_id') final  String? destinationWalletId;
/// Optional received minor-unit amount for `transfer` entries.
@override@JsonKey(name: 'destination_amount_minor') final  int? destinationAmountMinor;
/// Optional destination currency code for `transfer` entries.
@override@JsonKey(name: 'destination_currency_code') final  String? destinationCurrencyCode;
/// Optional human-readable description.
@override final  String? description;
/// Optional user note.
@override final  String? note;
/// Optional grouping identifier linking related entries (such as principal and interest repayments).
@override@JsonKey(name: 'group_id') final  String? groupId;
/// Identifiers of contacts tagged on this transaction via `public.transaction_contacts`.
 final  List<String> _contactIds;
/// Identifiers of contacts tagged on this transaction via `public.transaction_contacts`.
@override@JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds) List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

/// Optional embedded event reminder attached to this `expense` transaction via `public.reminders`.
@override@JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false) final  TransactionReminderDto? reminder;
/// Optional embedded counterparty from `public.debts!origin_transaction_id` for `lend`/`borrow` entries.
@override@JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false) final  TransactionDebtContactDto? originDebtContact;
/// Optional embedded counterparty from `public.debt_settlements!transaction_id` for `repay_in`/`repay_out` entries.
@override@JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) final  TransactionDebtContactDto? settlementDebtContact;
/// Optional embedded counterparty from `public.debt_settlements!interest_transaction_id` for interest entries.
@override@JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) final  TransactionDebtContactDto? settlementInterestDebtContact;

/// Create a copy of TransactionDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransactionDtoCopyWith<_TransactionDto> get copyWith => __$TransactionDtoCopyWithImpl<_TransactionDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransactionDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransactionDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds)&&(identical(other.reminder, reminder) || other.reminder == reminder)&&(identical(other.originDebtContact, originDebtContact) || other.originDebtContact == originDebtContact)&&(identical(other.settlementDebtContact, settlementDebtContact) || other.settlementDebtContact == settlementDebtContact)&&(identical(other.settlementInterestDebtContact, settlementInterestDebtContact) || other.settlementInterestDebtContact == settlementInterestDebtContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,createdBy,createdAt,updatedAt,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,groupId,const DeepCollectionEquality().hash(_contactIds),reminder,originDebtContact,settlementDebtContact,settlementInterestDebtContact]);

@override
String toString() {
  return 'TransactionDto(id: $id, ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, createdBy: $createdBy, createdAt: $createdAt, updatedAt: $updatedAt, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, groupId: $groupId, contactIds: $contactIds, reminder: $reminder, originDebtContact: $originDebtContact, settlementDebtContact: $settlementDebtContact, settlementInterestDebtContact: $settlementInterestDebtContact)';
}


}

/// @nodoc
abstract mixin class _$TransactionDtoCopyWith<$Res> implements $TransactionDtoCopyWith<$Res> {
  factory _$TransactionDtoCopyWith(_TransactionDto value, $Res Function(_TransactionDto) _then) = __$TransactionDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'ledger_id') String ledgerId, String type,@JsonKey(name: 'transacted_at') DateTime transactedAt,@JsonKey(name: 'incurred_at') DateTime incurredAt,@JsonKey(name: 'wallet_id') String walletId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'currency_code') String currencyCode,@JsonKey(name: 'exchange_rate', fromJson: _parseNumericDouble) double exchangeRate,@JsonKey(name: 'base_amount_minor') int baseAmountMinor,@JsonKey(name: 'created_by') String createdBy,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'category_id') String? categoryId,@JsonKey(name: 'destination_wallet_id') String? destinationWalletId,@JsonKey(name: 'destination_amount_minor') int? destinationAmountMinor,@JsonKey(name: 'destination_currency_code') String? destinationCurrencyCode, String? description, String? note,@JsonKey(name: 'group_id') String? groupId,@JsonKey(name: 'transaction_contacts', fromJson: _parseContactIds) List<String> contactIds,@JsonKey(name: 'reminders', fromJson: _parseEmbeddedReminder, includeToJson: false) TransactionReminderDto? reminder,@JsonKey(name: 'origin_debts', fromJson: _parseOriginDebtContact, includeToJson: false) TransactionDebtContactDto? originDebtContact,@JsonKey(name: 'settlement_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) TransactionDebtContactDto? settlementDebtContact,@JsonKey(name: 'settlement_interest_debts', fromJson: _parseSettlementDebtContact, includeToJson: false) TransactionDebtContactDto? settlementInterestDebtContact
});




}
/// @nodoc
class __$TransactionDtoCopyWithImpl<$Res>
    implements _$TransactionDtoCopyWith<$Res> {
  __$TransactionDtoCopyWithImpl(this._self, this._then);

  final _TransactionDto _self;
  final $Res Function(_TransactionDto) _then;

/// Create a copy of TransactionDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? createdBy = null,Object? createdAt = null,Object? updatedAt = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? groupId = freezed,Object? contactIds = null,Object? reminder = freezed,Object? originDebtContact = freezed,Object? settlementDebtContact = freezed,Object? settlementInterestDebtContact = freezed,}) {
  return _then(_TransactionDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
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
as List<String>,reminder: freezed == reminder ? _self.reminder : reminder // ignore: cast_nullable_to_non_nullable
as TransactionReminderDto?,originDebtContact: freezed == originDebtContact ? _self.originDebtContact : originDebtContact // ignore: cast_nullable_to_non_nullable
as TransactionDebtContactDto?,settlementDebtContact: freezed == settlementDebtContact ? _self.settlementDebtContact : settlementDebtContact // ignore: cast_nullable_to_non_nullable
as TransactionDebtContactDto?,settlementInterestDebtContact: freezed == settlementInterestDebtContact ? _self.settlementInterestDebtContact : settlementInterestDebtContact // ignore: cast_nullable_to_non_nullable
as TransactionDebtContactDto?,
  ));
}


}


/// @nodoc
mixin _$SplitExpenseParticipantDto {

/// Linked receivable debt UUID.
@JsonKey(name: 'debt_id') String get debtId;/// Counterparty contact UUID.
@JsonKey(name: 'contact_id') String get contactId;/// Display name of the counterparty contact.
@JsonKey(name: 'contact_name') String get contactName;/// Linked `lend` transaction UUID.
@JsonKey(name: 'transaction_id') String get transactionId;/// Positive principal share amount in minor units.
@JsonKey(name: 'amount_minor') int get amountMinor;/// Remaining unpaid principal in minor units.
@JsonKey(name: 'remaining_minor') int get remainingMinor;/// Whether the linked receivable debt already has recorded settlements.
@JsonKey(name: 'has_settlements') bool get hasSettlements;
/// Create a copy of SplitExpenseParticipantDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SplitExpenseParticipantDtoCopyWith<SplitExpenseParticipantDto> get copyWith => _$SplitExpenseParticipantDtoCopyWithImpl<SplitExpenseParticipantDto>(this as SplitExpenseParticipantDto, _$identity);

  /// Serializes this SplitExpenseParticipantDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SplitExpenseParticipantDto&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.hasSettlements, hasSettlements) || other.hasSettlements == hasSettlements));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,debtId,contactId,contactName,transactionId,amountMinor,remainingMinor,hasSettlements);

@override
String toString() {
  return 'SplitExpenseParticipantDto(debtId: $debtId, contactId: $contactId, contactName: $contactName, transactionId: $transactionId, amountMinor: $amountMinor, remainingMinor: $remainingMinor, hasSettlements: $hasSettlements)';
}


}

/// @nodoc
abstract mixin class $SplitExpenseParticipantDtoCopyWith<$Res>  {
  factory $SplitExpenseParticipantDtoCopyWith(SplitExpenseParticipantDto value, $Res Function(SplitExpenseParticipantDto) _then) = _$SplitExpenseParticipantDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'debt_id') String debtId,@JsonKey(name: 'contact_id') String contactId,@JsonKey(name: 'contact_name') String contactName,@JsonKey(name: 'transaction_id') String transactionId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'remaining_minor') int remainingMinor,@JsonKey(name: 'has_settlements') bool hasSettlements
});




}
/// @nodoc
class _$SplitExpenseParticipantDtoCopyWithImpl<$Res>
    implements $SplitExpenseParticipantDtoCopyWith<$Res> {
  _$SplitExpenseParticipantDtoCopyWithImpl(this._self, this._then);

  final SplitExpenseParticipantDto _self;
  final $Res Function(SplitExpenseParticipantDto) _then;

/// Create a copy of SplitExpenseParticipantDto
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


/// Adds pattern-matching-related methods to [SplitExpenseParticipantDto].
extension SplitExpenseParticipantDtoPatterns on SplitExpenseParticipantDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SplitExpenseParticipantDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SplitExpenseParticipantDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SplitExpenseParticipantDto value)  $default,){
final _that = this;
switch (_that) {
case _SplitExpenseParticipantDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SplitExpenseParticipantDto value)?  $default,){
final _that = this;
switch (_that) {
case _SplitExpenseParticipantDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'debt_id')  String debtId, @JsonKey(name: 'contact_id')  String contactId, @JsonKey(name: 'contact_name')  String contactName, @JsonKey(name: 'transaction_id')  String transactionId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'remaining_minor')  int remainingMinor, @JsonKey(name: 'has_settlements')  bool hasSettlements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SplitExpenseParticipantDto() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'debt_id')  String debtId, @JsonKey(name: 'contact_id')  String contactId, @JsonKey(name: 'contact_name')  String contactName, @JsonKey(name: 'transaction_id')  String transactionId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'remaining_minor')  int remainingMinor, @JsonKey(name: 'has_settlements')  bool hasSettlements)  $default,) {final _that = this;
switch (_that) {
case _SplitExpenseParticipantDto():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'debt_id')  String debtId, @JsonKey(name: 'contact_id')  String contactId, @JsonKey(name: 'contact_name')  String contactName, @JsonKey(name: 'transaction_id')  String transactionId, @JsonKey(name: 'amount_minor')  int amountMinor, @JsonKey(name: 'remaining_minor')  int remainingMinor, @JsonKey(name: 'has_settlements')  bool hasSettlements)?  $default,) {final _that = this;
switch (_that) {
case _SplitExpenseParticipantDto() when $default != null:
return $default(_that.debtId,_that.contactId,_that.contactName,_that.transactionId,_that.amountMinor,_that.remainingMinor,_that.hasSettlements);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SplitExpenseParticipantDto implements SplitExpenseParticipantDto {
  const _SplitExpenseParticipantDto({@JsonKey(name: 'debt_id') required this.debtId, @JsonKey(name: 'contact_id') required this.contactId, @JsonKey(name: 'contact_name') required this.contactName, @JsonKey(name: 'transaction_id') required this.transactionId, @JsonKey(name: 'amount_minor') required this.amountMinor, @JsonKey(name: 'remaining_minor') required this.remainingMinor, @JsonKey(name: 'has_settlements') required this.hasSettlements});
  factory _SplitExpenseParticipantDto.fromJson(Map<String, dynamic> json) => _$SplitExpenseParticipantDtoFromJson(json);

/// Linked receivable debt UUID.
@override@JsonKey(name: 'debt_id') final  String debtId;
/// Counterparty contact UUID.
@override@JsonKey(name: 'contact_id') final  String contactId;
/// Display name of the counterparty contact.
@override@JsonKey(name: 'contact_name') final  String contactName;
/// Linked `lend` transaction UUID.
@override@JsonKey(name: 'transaction_id') final  String transactionId;
/// Positive principal share amount in minor units.
@override@JsonKey(name: 'amount_minor') final  int amountMinor;
/// Remaining unpaid principal in minor units.
@override@JsonKey(name: 'remaining_minor') final  int remainingMinor;
/// Whether the linked receivable debt already has recorded settlements.
@override@JsonKey(name: 'has_settlements') final  bool hasSettlements;

/// Create a copy of SplitExpenseParticipantDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SplitExpenseParticipantDtoCopyWith<_SplitExpenseParticipantDto> get copyWith => __$SplitExpenseParticipantDtoCopyWithImpl<_SplitExpenseParticipantDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SplitExpenseParticipantDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SplitExpenseParticipantDto&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.contactName, contactName) || other.contactName == contactName)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.remainingMinor, remainingMinor) || other.remainingMinor == remainingMinor)&&(identical(other.hasSettlements, hasSettlements) || other.hasSettlements == hasSettlements));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,debtId,contactId,contactName,transactionId,amountMinor,remainingMinor,hasSettlements);

@override
String toString() {
  return 'SplitExpenseParticipantDto(debtId: $debtId, contactId: $contactId, contactName: $contactName, transactionId: $transactionId, amountMinor: $amountMinor, remainingMinor: $remainingMinor, hasSettlements: $hasSettlements)';
}


}

/// @nodoc
abstract mixin class _$SplitExpenseParticipantDtoCopyWith<$Res> implements $SplitExpenseParticipantDtoCopyWith<$Res> {
  factory _$SplitExpenseParticipantDtoCopyWith(_SplitExpenseParticipantDto value, $Res Function(_SplitExpenseParticipantDto) _then) = __$SplitExpenseParticipantDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'debt_id') String debtId,@JsonKey(name: 'contact_id') String contactId,@JsonKey(name: 'contact_name') String contactName,@JsonKey(name: 'transaction_id') String transactionId,@JsonKey(name: 'amount_minor') int amountMinor,@JsonKey(name: 'remaining_minor') int remainingMinor,@JsonKey(name: 'has_settlements') bool hasSettlements
});




}
/// @nodoc
class __$SplitExpenseParticipantDtoCopyWithImpl<$Res>
    implements _$SplitExpenseParticipantDtoCopyWith<$Res> {
  __$SplitExpenseParticipantDtoCopyWithImpl(this._self, this._then);

  final _SplitExpenseParticipantDto _self;
  final $Res Function(_SplitExpenseParticipantDto) _then;

/// Create a copy of SplitExpenseParticipantDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? debtId = null,Object? contactId = null,Object? contactName = null,Object? transactionId = null,Object? amountMinor = null,Object? remainingMinor = null,Object? hasSettlements = null,}) {
  return _then(_SplitExpenseParticipantDto(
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

// dart format on
