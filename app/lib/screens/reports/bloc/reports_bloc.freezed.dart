// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reports_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReportsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReportsEvent()';
}


}

/// @nodoc
class $ReportsEventCopyWith<$Res>  {
$ReportsEventCopyWith(ReportsEvent _, $Res Function(ReportsEvent) __);
}


/// Adds pattern-matching-related methods to [ReportsEvent].
extension ReportsEventPatterns on ReportsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _ReportsStarted value)?  started,TResult Function( _ReportsRefreshed value)?  refreshed,TResult Function( _ReportsRetryRequested value)?  retryRequested,TResult Function( _ReportsMonthChanged value)?  monthChanged,TResult Function( _ReportsWalletInclusionToggled value)?  walletInclusionToggled,TResult Function( _ReportsWalletInclusionReset value)?  walletInclusionReset,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportsStarted() when started != null:
return started(_that);case _ReportsRefreshed() when refreshed != null:
return refreshed(_that);case _ReportsRetryRequested() when retryRequested != null:
return retryRequested(_that);case _ReportsMonthChanged() when monthChanged != null:
return monthChanged(_that);case _ReportsWalletInclusionToggled() when walletInclusionToggled != null:
return walletInclusionToggled(_that);case _ReportsWalletInclusionReset() when walletInclusionReset != null:
return walletInclusionReset(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _ReportsStarted value)  started,required TResult Function( _ReportsRefreshed value)  refreshed,required TResult Function( _ReportsRetryRequested value)  retryRequested,required TResult Function( _ReportsMonthChanged value)  monthChanged,required TResult Function( _ReportsWalletInclusionToggled value)  walletInclusionToggled,required TResult Function( _ReportsWalletInclusionReset value)  walletInclusionReset,}){
final _that = this;
switch (_that) {
case _ReportsStarted():
return started(_that);case _ReportsRefreshed():
return refreshed(_that);case _ReportsRetryRequested():
return retryRequested(_that);case _ReportsMonthChanged():
return monthChanged(_that);case _ReportsWalletInclusionToggled():
return walletInclusionToggled(_that);case _ReportsWalletInclusionReset():
return walletInclusionReset(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _ReportsStarted value)?  started,TResult? Function( _ReportsRefreshed value)?  refreshed,TResult? Function( _ReportsRetryRequested value)?  retryRequested,TResult? Function( _ReportsMonthChanged value)?  monthChanged,TResult? Function( _ReportsWalletInclusionToggled value)?  walletInclusionToggled,TResult? Function( _ReportsWalletInclusionReset value)?  walletInclusionReset,}){
final _that = this;
switch (_that) {
case _ReportsStarted() when started != null:
return started(_that);case _ReportsRefreshed() when refreshed != null:
return refreshed(_that);case _ReportsRetryRequested() when retryRequested != null:
return retryRequested(_that);case _ReportsMonthChanged() when monthChanged != null:
return monthChanged(_that);case _ReportsWalletInclusionToggled() when walletInclusionToggled != null:
return walletInclusionToggled(_that);case _ReportsWalletInclusionReset() when walletInclusionReset != null:
return walletInclusionReset(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function()?  retryRequested,TResult Function( LedgerMonth month)?  monthChanged,TResult Function( String walletId)?  walletInclusionToggled,TResult Function()?  walletInclusionReset,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportsStarted() when started != null:
return started();case _ReportsRefreshed() when refreshed != null:
return refreshed();case _ReportsRetryRequested() when retryRequested != null:
return retryRequested();case _ReportsMonthChanged() when monthChanged != null:
return monthChanged(_that.month);case _ReportsWalletInclusionToggled() when walletInclusionToggled != null:
return walletInclusionToggled(_that.walletId);case _ReportsWalletInclusionReset() when walletInclusionReset != null:
return walletInclusionReset();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function()  retryRequested,required TResult Function( LedgerMonth month)  monthChanged,required TResult Function( String walletId)  walletInclusionToggled,required TResult Function()  walletInclusionReset,}) {final _that = this;
switch (_that) {
case _ReportsStarted():
return started();case _ReportsRefreshed():
return refreshed();case _ReportsRetryRequested():
return retryRequested();case _ReportsMonthChanged():
return monthChanged(_that.month);case _ReportsWalletInclusionToggled():
return walletInclusionToggled(_that.walletId);case _ReportsWalletInclusionReset():
return walletInclusionReset();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function()?  retryRequested,TResult? Function( LedgerMonth month)?  monthChanged,TResult? Function( String walletId)?  walletInclusionToggled,TResult? Function()?  walletInclusionReset,}) {final _that = this;
switch (_that) {
case _ReportsStarted() when started != null:
return started();case _ReportsRefreshed() when refreshed != null:
return refreshed();case _ReportsRetryRequested() when retryRequested != null:
return retryRequested();case _ReportsMonthChanged() when monthChanged != null:
return monthChanged(_that.month);case _ReportsWalletInclusionToggled() when walletInclusionToggled != null:
return walletInclusionToggled(_that.walletId);case _ReportsWalletInclusionReset() when walletInclusionReset != null:
return walletInclusionReset();case _:
  return null;

}
}

}

/// @nodoc


class _ReportsStarted implements ReportsEvent {
  const _ReportsStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReportsEvent.started()';
}


}




/// @nodoc


class _ReportsRefreshed implements ReportsEvent {
  const _ReportsRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReportsEvent.refreshed()';
}


}




/// @nodoc


class _ReportsRetryRequested implements ReportsEvent {
  const _ReportsRetryRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsRetryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReportsEvent.retryRequested()';
}


}




/// @nodoc


class _ReportsMonthChanged implements ReportsEvent {
  const _ReportsMonthChanged(this.month);
  

 final  LedgerMonth month;

/// Create a copy of ReportsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportsMonthChangedCopyWith<_ReportsMonthChanged> get copyWith => __$ReportsMonthChangedCopyWithImpl<_ReportsMonthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsMonthChanged&&(identical(other.month, month) || other.month == month));
}


@override
int get hashCode => Object.hash(runtimeType,month);

@override
String toString() {
  return 'ReportsEvent.monthChanged(month: $month)';
}


}

/// @nodoc
abstract mixin class _$ReportsMonthChangedCopyWith<$Res> implements $ReportsEventCopyWith<$Res> {
  factory _$ReportsMonthChangedCopyWith(_ReportsMonthChanged value, $Res Function(_ReportsMonthChanged) _then) = __$ReportsMonthChangedCopyWithImpl;
@useResult
$Res call({
 LedgerMonth month
});




}
/// @nodoc
class __$ReportsMonthChangedCopyWithImpl<$Res>
    implements _$ReportsMonthChangedCopyWith<$Res> {
  __$ReportsMonthChangedCopyWithImpl(this._self, this._then);

  final _ReportsMonthChanged _self;
  final $Res Function(_ReportsMonthChanged) _then;

/// Create a copy of ReportsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,}) {
  return _then(_ReportsMonthChanged(
null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as LedgerMonth,
  ));
}


}

/// @nodoc


class _ReportsWalletInclusionToggled implements ReportsEvent {
  const _ReportsWalletInclusionToggled(this.walletId);
  

 final  String walletId;

/// Create a copy of ReportsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportsWalletInclusionToggledCopyWith<_ReportsWalletInclusionToggled> get copyWith => __$ReportsWalletInclusionToggledCopyWithImpl<_ReportsWalletInclusionToggled>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsWalletInclusionToggled&&(identical(other.walletId, walletId) || other.walletId == walletId));
}


@override
int get hashCode => Object.hash(runtimeType,walletId);

@override
String toString() {
  return 'ReportsEvent.walletInclusionToggled(walletId: $walletId)';
}


}

/// @nodoc
abstract mixin class _$ReportsWalletInclusionToggledCopyWith<$Res> implements $ReportsEventCopyWith<$Res> {
  factory _$ReportsWalletInclusionToggledCopyWith(_ReportsWalletInclusionToggled value, $Res Function(_ReportsWalletInclusionToggled) _then) = __$ReportsWalletInclusionToggledCopyWithImpl;
@useResult
$Res call({
 String walletId
});




}
/// @nodoc
class __$ReportsWalletInclusionToggledCopyWithImpl<$Res>
    implements _$ReportsWalletInclusionToggledCopyWith<$Res> {
  __$ReportsWalletInclusionToggledCopyWithImpl(this._self, this._then);

  final _ReportsWalletInclusionToggled _self;
  final $Res Function(_ReportsWalletInclusionToggled) _then;

/// Create a copy of ReportsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? walletId = null,}) {
  return _then(_ReportsWalletInclusionToggled(
null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _ReportsWalletInclusionReset implements ReportsEvent {
  const _ReportsWalletInclusionReset();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsWalletInclusionReset);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ReportsEvent.walletInclusionReset()';
}


}




/// @nodoc
mixin _$ReportsState {

/// Status of the most recent asynchronous operation.
 AppStatus get status;/// Presentation error emitted by the most recent failed operation.
 AppError? get error;/// Operation associated with the current loading/error/success transition.
 ReportsOperation? get activeOperation;/// Calendar month currently reported.
 LedgerMonth get selectedMonth;/// Active user-owned wallets loaded for the report.
 List<Wallet> get wallets;/// Cash-basis transactions from `selectedMonth.startAt` onward used to derive opening and closing balances.
 List<Transaction> get transactionsFromStart;/// Temporary report-local overrides for wallet inclusion in total assets, keyed by wallet ID.
 Map<String, bool> get walletInclusionOverrides;
/// Create a copy of ReportsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReportsStateCopyWith<ReportsState> get copyWith => _$ReportsStateCopyWithImpl<ReportsState>(this as ReportsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReportsState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.selectedMonth, selectedMonth) || other.selectedMonth == selectedMonth)&&const DeepCollectionEquality().equals(other.wallets, wallets)&&const DeepCollectionEquality().equals(other.transactionsFromStart, transactionsFromStart)&&const DeepCollectionEquality().equals(other.walletInclusionOverrides, walletInclusionOverrides));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,activeOperation,selectedMonth,const DeepCollectionEquality().hash(wallets),const DeepCollectionEquality().hash(transactionsFromStart),const DeepCollectionEquality().hash(walletInclusionOverrides));

@override
String toString() {
  return 'ReportsState(status: $status, error: $error, activeOperation: $activeOperation, selectedMonth: $selectedMonth, wallets: $wallets, transactionsFromStart: $transactionsFromStart, walletInclusionOverrides: $walletInclusionOverrides)';
}


}

/// @nodoc
abstract mixin class $ReportsStateCopyWith<$Res>  {
  factory $ReportsStateCopyWith(ReportsState value, $Res Function(ReportsState) _then) = _$ReportsStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, AppError? error, ReportsOperation? activeOperation, LedgerMonth selectedMonth, List<Wallet> wallets, List<Transaction> transactionsFromStart, Map<String, bool> walletInclusionOverrides
});




}
/// @nodoc
class _$ReportsStateCopyWithImpl<$Res>
    implements $ReportsStateCopyWith<$Res> {
  _$ReportsStateCopyWithImpl(this._self, this._then);

  final ReportsState _self;
  final $Res Function(ReportsState) _then;

/// Create a copy of ReportsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? activeOperation = freezed,Object? selectedMonth = null,Object? wallets = null,Object? transactionsFromStart = null,Object? walletInclusionOverrides = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as ReportsOperation?,selectedMonth: null == selectedMonth ? _self.selectedMonth : selectedMonth // ignore: cast_nullable_to_non_nullable
as LedgerMonth,wallets: null == wallets ? _self.wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,transactionsFromStart: null == transactionsFromStart ? _self.transactionsFromStart : transactionsFromStart // ignore: cast_nullable_to_non_nullable
as List<Transaction>,walletInclusionOverrides: null == walletInclusionOverrides ? _self.walletInclusionOverrides : walletInclusionOverrides // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReportsState].
extension ReportsStatePatterns on ReportsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReportsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReportsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReportsState value)  $default,){
final _that = this;
switch (_that) {
case _ReportsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReportsState value)?  $default,){
final _that = this;
switch (_that) {
case _ReportsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  ReportsOperation? activeOperation,  LedgerMonth selectedMonth,  List<Wallet> wallets,  List<Transaction> transactionsFromStart,  Map<String, bool> walletInclusionOverrides)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReportsState() when $default != null:
return $default(_that.status,_that.error,_that.activeOperation,_that.selectedMonth,_that.wallets,_that.transactionsFromStart,_that.walletInclusionOverrides);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  ReportsOperation? activeOperation,  LedgerMonth selectedMonth,  List<Wallet> wallets,  List<Transaction> transactionsFromStart,  Map<String, bool> walletInclusionOverrides)  $default,) {final _that = this;
switch (_that) {
case _ReportsState():
return $default(_that.status,_that.error,_that.activeOperation,_that.selectedMonth,_that.wallets,_that.transactionsFromStart,_that.walletInclusionOverrides);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  AppError? error,  ReportsOperation? activeOperation,  LedgerMonth selectedMonth,  List<Wallet> wallets,  List<Transaction> transactionsFromStart,  Map<String, bool> walletInclusionOverrides)?  $default,) {final _that = this;
switch (_that) {
case _ReportsState() when $default != null:
return $default(_that.status,_that.error,_that.activeOperation,_that.selectedMonth,_that.wallets,_that.transactionsFromStart,_that.walletInclusionOverrides);case _:
  return null;

}
}

}

/// @nodoc


class _ReportsState extends ReportsState {
  const _ReportsState({this.status = AppStatus.initial, this.error, this.activeOperation, required this.selectedMonth, final  List<Wallet> wallets = const <Wallet>[], final  List<Transaction> transactionsFromStart = const <Transaction>[], final  Map<String, bool> walletInclusionOverrides = const <String, bool>{}}): _wallets = wallets,_transactionsFromStart = transactionsFromStart,_walletInclusionOverrides = walletInclusionOverrides,super._();
  

/// Status of the most recent asynchronous operation.
@override@JsonKey() final  AppStatus status;
/// Presentation error emitted by the most recent failed operation.
@override final  AppError? error;
/// Operation associated with the current loading/error/success transition.
@override final  ReportsOperation? activeOperation;
/// Calendar month currently reported.
@override final  LedgerMonth selectedMonth;
/// Active user-owned wallets loaded for the report.
 final  List<Wallet> _wallets;
/// Active user-owned wallets loaded for the report.
@override@JsonKey() List<Wallet> get wallets {
  if (_wallets is EqualUnmodifiableListView) return _wallets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wallets);
}

/// Cash-basis transactions from `selectedMonth.startAt` onward used to derive opening and closing balances.
 final  List<Transaction> _transactionsFromStart;
/// Cash-basis transactions from `selectedMonth.startAt` onward used to derive opening and closing balances.
@override@JsonKey() List<Transaction> get transactionsFromStart {
  if (_transactionsFromStart is EqualUnmodifiableListView) return _transactionsFromStart;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transactionsFromStart);
}

/// Temporary report-local overrides for wallet inclusion in total assets, keyed by wallet ID.
 final  Map<String, bool> _walletInclusionOverrides;
/// Temporary report-local overrides for wallet inclusion in total assets, keyed by wallet ID.
@override@JsonKey() Map<String, bool> get walletInclusionOverrides {
  if (_walletInclusionOverrides is EqualUnmodifiableMapView) return _walletInclusionOverrides;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_walletInclusionOverrides);
}


/// Create a copy of ReportsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReportsStateCopyWith<_ReportsState> get copyWith => __$ReportsStateCopyWithImpl<_ReportsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReportsState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.selectedMonth, selectedMonth) || other.selectedMonth == selectedMonth)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&const DeepCollectionEquality().equals(other._transactionsFromStart, _transactionsFromStart)&&const DeepCollectionEquality().equals(other._walletInclusionOverrides, _walletInclusionOverrides));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,activeOperation,selectedMonth,const DeepCollectionEquality().hash(_wallets),const DeepCollectionEquality().hash(_transactionsFromStart),const DeepCollectionEquality().hash(_walletInclusionOverrides));

@override
String toString() {
  return 'ReportsState(status: $status, error: $error, activeOperation: $activeOperation, selectedMonth: $selectedMonth, wallets: $wallets, transactionsFromStart: $transactionsFromStart, walletInclusionOverrides: $walletInclusionOverrides)';
}


}

/// @nodoc
abstract mixin class _$ReportsStateCopyWith<$Res> implements $ReportsStateCopyWith<$Res> {
  factory _$ReportsStateCopyWith(_ReportsState value, $Res Function(_ReportsState) _then) = __$ReportsStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, AppError? error, ReportsOperation? activeOperation, LedgerMonth selectedMonth, List<Wallet> wallets, List<Transaction> transactionsFromStart, Map<String, bool> walletInclusionOverrides
});




}
/// @nodoc
class __$ReportsStateCopyWithImpl<$Res>
    implements _$ReportsStateCopyWith<$Res> {
  __$ReportsStateCopyWithImpl(this._self, this._then);

  final _ReportsState _self;
  final $Res Function(_ReportsState) _then;

/// Create a copy of ReportsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? activeOperation = freezed,Object? selectedMonth = null,Object? wallets = null,Object? transactionsFromStart = null,Object? walletInclusionOverrides = null,}) {
  return _then(_ReportsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as ReportsOperation?,selectedMonth: null == selectedMonth ? _self.selectedMonth : selectedMonth // ignore: cast_nullable_to_non_nullable
as LedgerMonth,wallets: null == wallets ? _self._wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,transactionsFromStart: null == transactionsFromStart ? _self._transactionsFromStart : transactionsFromStart // ignore: cast_nullable_to_non_nullable
as List<Transaction>,walletInclusionOverrides: null == walletInclusionOverrides ? _self._walletInclusionOverrides : walletInclusionOverrides // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,
  ));
}


}

// dart format on
