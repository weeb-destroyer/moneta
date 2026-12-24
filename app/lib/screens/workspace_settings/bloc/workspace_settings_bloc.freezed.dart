// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'workspace_settings_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WorkspaceSettingsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceSettingsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkspaceSettingsEvent()';
}


}

/// @nodoc
class $WorkspaceSettingsEventCopyWith<$Res>  {
$WorkspaceSettingsEventCopyWith(WorkspaceSettingsEvent _, $Res Function(WorkspaceSettingsEvent) __);
}


/// Adds pattern-matching-related methods to [WorkspaceSettingsEvent].
extension WorkspaceSettingsEventPatterns on WorkspaceSettingsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _WorkspaceSettingsStarted value)?  started,TResult Function( _WorkspaceSettingsRetryRequested value)?  retryRequested,TResult Function( _WorkspaceSettingsCategoryFilterChanged value)?  categoryFilterChanged,TResult Function( _WorkspaceSettingsLedgerCreated value)?  ledgerCreated,TResult Function( _WorkspaceSettingsLedgerUpdated value)?  ledgerUpdated,TResult Function( _WorkspaceSettingsLedgerDuplicated value)?  ledgerDuplicated,TResult Function( _WorkspaceSettingsLedgerDeleted value)?  ledgerDeleted,TResult Function( _WorkspaceSettingsLedgerSelected value)?  ledgerSelected,TResult Function( _WorkspaceSettingsCategoryCreated value)?  categoryCreated,TResult Function( _WorkspaceSettingsCategoryUpdated value)?  categoryUpdated,TResult Function( _WorkspaceSettingsCategoryDeleted value)?  categoryDeleted,TResult Function( _WorkspaceSettingsWalletCreated value)?  walletCreated,TResult Function( _WorkspaceSettingsWalletUpdated value)?  walletUpdated,TResult Function( _WorkspaceSettingsWalletDeleted value)?  walletDeleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started(_that);case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested(_that);case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that);case _WorkspaceSettingsLedgerCreated() when ledgerCreated != null:
return ledgerCreated(_that);case _WorkspaceSettingsLedgerUpdated() when ledgerUpdated != null:
return ledgerUpdated(_that);case _WorkspaceSettingsLedgerDuplicated() when ledgerDuplicated != null:
return ledgerDuplicated(_that);case _WorkspaceSettingsLedgerDeleted() when ledgerDeleted != null:
return ledgerDeleted(_that);case _WorkspaceSettingsLedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that);case _WorkspaceSettingsCategoryCreated() when categoryCreated != null:
return categoryCreated(_that);case _WorkspaceSettingsCategoryUpdated() when categoryUpdated != null:
return categoryUpdated(_that);case _WorkspaceSettingsCategoryDeleted() when categoryDeleted != null:
return categoryDeleted(_that);case _WorkspaceSettingsWalletCreated() when walletCreated != null:
return walletCreated(_that);case _WorkspaceSettingsWalletUpdated() when walletUpdated != null:
return walletUpdated(_that);case _WorkspaceSettingsWalletDeleted() when walletDeleted != null:
return walletDeleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _WorkspaceSettingsStarted value)  started,required TResult Function( _WorkspaceSettingsRetryRequested value)  retryRequested,required TResult Function( _WorkspaceSettingsCategoryFilterChanged value)  categoryFilterChanged,required TResult Function( _WorkspaceSettingsLedgerCreated value)  ledgerCreated,required TResult Function( _WorkspaceSettingsLedgerUpdated value)  ledgerUpdated,required TResult Function( _WorkspaceSettingsLedgerDuplicated value)  ledgerDuplicated,required TResult Function( _WorkspaceSettingsLedgerDeleted value)  ledgerDeleted,required TResult Function( _WorkspaceSettingsLedgerSelected value)  ledgerSelected,required TResult Function( _WorkspaceSettingsCategoryCreated value)  categoryCreated,required TResult Function( _WorkspaceSettingsCategoryUpdated value)  categoryUpdated,required TResult Function( _WorkspaceSettingsCategoryDeleted value)  categoryDeleted,required TResult Function( _WorkspaceSettingsWalletCreated value)  walletCreated,required TResult Function( _WorkspaceSettingsWalletUpdated value)  walletUpdated,required TResult Function( _WorkspaceSettingsWalletDeleted value)  walletDeleted,}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted():
return started(_that);case _WorkspaceSettingsRetryRequested():
return retryRequested(_that);case _WorkspaceSettingsCategoryFilterChanged():
return categoryFilterChanged(_that);case _WorkspaceSettingsLedgerCreated():
return ledgerCreated(_that);case _WorkspaceSettingsLedgerUpdated():
return ledgerUpdated(_that);case _WorkspaceSettingsLedgerDuplicated():
return ledgerDuplicated(_that);case _WorkspaceSettingsLedgerDeleted():
return ledgerDeleted(_that);case _WorkspaceSettingsLedgerSelected():
return ledgerSelected(_that);case _WorkspaceSettingsCategoryCreated():
return categoryCreated(_that);case _WorkspaceSettingsCategoryUpdated():
return categoryUpdated(_that);case _WorkspaceSettingsCategoryDeleted():
return categoryDeleted(_that);case _WorkspaceSettingsWalletCreated():
return walletCreated(_that);case _WorkspaceSettingsWalletUpdated():
return walletUpdated(_that);case _WorkspaceSettingsWalletDeleted():
return walletDeleted(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _WorkspaceSettingsStarted value)?  started,TResult? Function( _WorkspaceSettingsRetryRequested value)?  retryRequested,TResult? Function( _WorkspaceSettingsCategoryFilterChanged value)?  categoryFilterChanged,TResult? Function( _WorkspaceSettingsLedgerCreated value)?  ledgerCreated,TResult? Function( _WorkspaceSettingsLedgerUpdated value)?  ledgerUpdated,TResult? Function( _WorkspaceSettingsLedgerDuplicated value)?  ledgerDuplicated,TResult? Function( _WorkspaceSettingsLedgerDeleted value)?  ledgerDeleted,TResult? Function( _WorkspaceSettingsLedgerSelected value)?  ledgerSelected,TResult? Function( _WorkspaceSettingsCategoryCreated value)?  categoryCreated,TResult? Function( _WorkspaceSettingsCategoryUpdated value)?  categoryUpdated,TResult? Function( _WorkspaceSettingsCategoryDeleted value)?  categoryDeleted,TResult? Function( _WorkspaceSettingsWalletCreated value)?  walletCreated,TResult? Function( _WorkspaceSettingsWalletUpdated value)?  walletUpdated,TResult? Function( _WorkspaceSettingsWalletDeleted value)?  walletDeleted,}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started(_that);case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested(_that);case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that);case _WorkspaceSettingsLedgerCreated() when ledgerCreated != null:
return ledgerCreated(_that);case _WorkspaceSettingsLedgerUpdated() when ledgerUpdated != null:
return ledgerUpdated(_that);case _WorkspaceSettingsLedgerDuplicated() when ledgerDuplicated != null:
return ledgerDuplicated(_that);case _WorkspaceSettingsLedgerDeleted() when ledgerDeleted != null:
return ledgerDeleted(_that);case _WorkspaceSettingsLedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that);case _WorkspaceSettingsCategoryCreated() when categoryCreated != null:
return categoryCreated(_that);case _WorkspaceSettingsCategoryUpdated() when categoryUpdated != null:
return categoryUpdated(_that);case _WorkspaceSettingsCategoryDeleted() when categoryDeleted != null:
return categoryDeleted(_that);case _WorkspaceSettingsWalletCreated() when walletCreated != null:
return walletCreated(_that);case _WorkspaceSettingsWalletUpdated() when walletUpdated != null:
return walletUpdated(_that);case _WorkspaceSettingsWalletDeleted() when walletDeleted != null:
return walletDeleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  retryRequested,TResult Function( CategoryFilter filter)?  categoryFilterChanged,TResult Function( String name,  String baseCurrencyCode)?  ledgerCreated,TResult Function( String id,  String name,  String baseCurrencyCode)?  ledgerUpdated,TResult Function( String sourceLedgerId,  String name,  String baseCurrencyCode)?  ledgerDuplicated,TResult Function( String id)?  ledgerDeleted,TResult Function( String ledgerId)?  ledgerSelected,TResult Function( String ledgerId,  String name,  CategoryType type,  String? parentId,  String? color)?  categoryCreated,TResult Function( String id,  String name,  CategoryType type,  String? parentId,  String? color)?  categoryUpdated,TResult Function( String id)?  categoryDeleted,TResult Function( String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  bool includeInTotal,  String? icon,  String? color)?  walletCreated,TResult Function( String id,  String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  bool includeInTotal,  String? icon,  String? color)?  walletUpdated,TResult Function( String id)?  walletDeleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started();case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested();case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that.filter);case _WorkspaceSettingsLedgerCreated() when ledgerCreated != null:
return ledgerCreated(_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerUpdated() when ledgerUpdated != null:
return ledgerUpdated(_that.id,_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerDuplicated() when ledgerDuplicated != null:
return ledgerDuplicated(_that.sourceLedgerId,_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerDeleted() when ledgerDeleted != null:
return ledgerDeleted(_that.id);case _WorkspaceSettingsLedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that.ledgerId);case _WorkspaceSettingsCategoryCreated() when categoryCreated != null:
return categoryCreated(_that.ledgerId,_that.name,_that.type,_that.parentId,_that.color);case _WorkspaceSettingsCategoryUpdated() when categoryUpdated != null:
return categoryUpdated(_that.id,_that.name,_that.type,_that.parentId,_that.color);case _WorkspaceSettingsCategoryDeleted() when categoryDeleted != null:
return categoryDeleted(_that.id);case _WorkspaceSettingsWalletCreated() when walletCreated != null:
return walletCreated(_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.includeInTotal,_that.icon,_that.color);case _WorkspaceSettingsWalletUpdated() when walletUpdated != null:
return walletUpdated(_that.id,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.includeInTotal,_that.icon,_that.color);case _WorkspaceSettingsWalletDeleted() when walletDeleted != null:
return walletDeleted(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  retryRequested,required TResult Function( CategoryFilter filter)  categoryFilterChanged,required TResult Function( String name,  String baseCurrencyCode)  ledgerCreated,required TResult Function( String id,  String name,  String baseCurrencyCode)  ledgerUpdated,required TResult Function( String sourceLedgerId,  String name,  String baseCurrencyCode)  ledgerDuplicated,required TResult Function( String id)  ledgerDeleted,required TResult Function( String ledgerId)  ledgerSelected,required TResult Function( String ledgerId,  String name,  CategoryType type,  String? parentId,  String? color)  categoryCreated,required TResult Function( String id,  String name,  CategoryType type,  String? parentId,  String? color)  categoryUpdated,required TResult Function( String id)  categoryDeleted,required TResult Function( String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  bool includeInTotal,  String? icon,  String? color)  walletCreated,required TResult Function( String id,  String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  bool includeInTotal,  String? icon,  String? color)  walletUpdated,required TResult Function( String id)  walletDeleted,}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted():
return started();case _WorkspaceSettingsRetryRequested():
return retryRequested();case _WorkspaceSettingsCategoryFilterChanged():
return categoryFilterChanged(_that.filter);case _WorkspaceSettingsLedgerCreated():
return ledgerCreated(_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerUpdated():
return ledgerUpdated(_that.id,_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerDuplicated():
return ledgerDuplicated(_that.sourceLedgerId,_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerDeleted():
return ledgerDeleted(_that.id);case _WorkspaceSettingsLedgerSelected():
return ledgerSelected(_that.ledgerId);case _WorkspaceSettingsCategoryCreated():
return categoryCreated(_that.ledgerId,_that.name,_that.type,_that.parentId,_that.color);case _WorkspaceSettingsCategoryUpdated():
return categoryUpdated(_that.id,_that.name,_that.type,_that.parentId,_that.color);case _WorkspaceSettingsCategoryDeleted():
return categoryDeleted(_that.id);case _WorkspaceSettingsWalletCreated():
return walletCreated(_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.includeInTotal,_that.icon,_that.color);case _WorkspaceSettingsWalletUpdated():
return walletUpdated(_that.id,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.includeInTotal,_that.icon,_that.color);case _WorkspaceSettingsWalletDeleted():
return walletDeleted(_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  retryRequested,TResult? Function( CategoryFilter filter)?  categoryFilterChanged,TResult? Function( String name,  String baseCurrencyCode)?  ledgerCreated,TResult? Function( String id,  String name,  String baseCurrencyCode)?  ledgerUpdated,TResult? Function( String sourceLedgerId,  String name,  String baseCurrencyCode)?  ledgerDuplicated,TResult? Function( String id)?  ledgerDeleted,TResult? Function( String ledgerId)?  ledgerSelected,TResult? Function( String ledgerId,  String name,  CategoryType type,  String? parentId,  String? color)?  categoryCreated,TResult? Function( String id,  String name,  CategoryType type,  String? parentId,  String? color)?  categoryUpdated,TResult? Function( String id)?  categoryDeleted,TResult? Function( String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  bool includeInTotal,  String? icon,  String? color)?  walletCreated,TResult? Function( String id,  String name,  WalletType type,  String currencyCode,  int openingBalanceMinor,  bool includeInTotal,  String? icon,  String? color)?  walletUpdated,TResult? Function( String id)?  walletDeleted,}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started();case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested();case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that.filter);case _WorkspaceSettingsLedgerCreated() when ledgerCreated != null:
return ledgerCreated(_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerUpdated() when ledgerUpdated != null:
return ledgerUpdated(_that.id,_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerDuplicated() when ledgerDuplicated != null:
return ledgerDuplicated(_that.sourceLedgerId,_that.name,_that.baseCurrencyCode);case _WorkspaceSettingsLedgerDeleted() when ledgerDeleted != null:
return ledgerDeleted(_that.id);case _WorkspaceSettingsLedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that.ledgerId);case _WorkspaceSettingsCategoryCreated() when categoryCreated != null:
return categoryCreated(_that.ledgerId,_that.name,_that.type,_that.parentId,_that.color);case _WorkspaceSettingsCategoryUpdated() when categoryUpdated != null:
return categoryUpdated(_that.id,_that.name,_that.type,_that.parentId,_that.color);case _WorkspaceSettingsCategoryDeleted() when categoryDeleted != null:
return categoryDeleted(_that.id);case _WorkspaceSettingsWalletCreated() when walletCreated != null:
return walletCreated(_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.includeInTotal,_that.icon,_that.color);case _WorkspaceSettingsWalletUpdated() when walletUpdated != null:
return walletUpdated(_that.id,_that.name,_that.type,_that.currencyCode,_that.openingBalanceMinor,_that.includeInTotal,_that.icon,_that.color);case _WorkspaceSettingsWalletDeleted() when walletDeleted != null:
return walletDeleted(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _WorkspaceSettingsStarted implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkspaceSettingsEvent.started()';
}


}




/// @nodoc


class _WorkspaceSettingsRetryRequested implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsRetryRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsRetryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'WorkspaceSettingsEvent.retryRequested()';
}


}




/// @nodoc


class _WorkspaceSettingsCategoryFilterChanged implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsCategoryFilterChanged(this.filter);
  

 final  CategoryFilter filter;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsCategoryFilterChangedCopyWith<_WorkspaceSettingsCategoryFilterChanged> get copyWith => __$WorkspaceSettingsCategoryFilterChangedCopyWithImpl<_WorkspaceSettingsCategoryFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsCategoryFilterChanged&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,filter);

@override
String toString() {
  return 'WorkspaceSettingsEvent.categoryFilterChanged(filter: $filter)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsCategoryFilterChangedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsCategoryFilterChangedCopyWith(_WorkspaceSettingsCategoryFilterChanged value, $Res Function(_WorkspaceSettingsCategoryFilterChanged) _then) = __$WorkspaceSettingsCategoryFilterChangedCopyWithImpl;
@useResult
$Res call({
 CategoryFilter filter
});




}
/// @nodoc
class __$WorkspaceSettingsCategoryFilterChangedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsCategoryFilterChangedCopyWith<$Res> {
  __$WorkspaceSettingsCategoryFilterChangedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsCategoryFilterChanged _self;
  final $Res Function(_WorkspaceSettingsCategoryFilterChanged) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(_WorkspaceSettingsCategoryFilterChanged(
null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as CategoryFilter,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsLedgerCreated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsLedgerCreated({required this.name, required this.baseCurrencyCode});
  

 final  String name;
 final  String baseCurrencyCode;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsLedgerCreatedCopyWith<_WorkspaceSettingsLedgerCreated> get copyWith => __$WorkspaceSettingsLedgerCreatedCopyWithImpl<_WorkspaceSettingsLedgerCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsLedgerCreated&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode));
}


@override
int get hashCode => Object.hash(runtimeType,name,baseCurrencyCode);

@override
String toString() {
  return 'WorkspaceSettingsEvent.ledgerCreated(name: $name, baseCurrencyCode: $baseCurrencyCode)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsLedgerCreatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsLedgerCreatedCopyWith(_WorkspaceSettingsLedgerCreated value, $Res Function(_WorkspaceSettingsLedgerCreated) _then) = __$WorkspaceSettingsLedgerCreatedCopyWithImpl;
@useResult
$Res call({
 String name, String baseCurrencyCode
});




}
/// @nodoc
class __$WorkspaceSettingsLedgerCreatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsLedgerCreatedCopyWith<$Res> {
  __$WorkspaceSettingsLedgerCreatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsLedgerCreated _self;
  final $Res Function(_WorkspaceSettingsLedgerCreated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? baseCurrencyCode = null,}) {
  return _then(_WorkspaceSettingsLedgerCreated(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsLedgerUpdated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsLedgerUpdated({required this.id, required this.name, required this.baseCurrencyCode});
  

 final  String id;
 final  String name;
 final  String baseCurrencyCode;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsLedgerUpdatedCopyWith<_WorkspaceSettingsLedgerUpdated> get copyWith => __$WorkspaceSettingsLedgerUpdatedCopyWithImpl<_WorkspaceSettingsLedgerUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsLedgerUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,baseCurrencyCode);

@override
String toString() {
  return 'WorkspaceSettingsEvent.ledgerUpdated(id: $id, name: $name, baseCurrencyCode: $baseCurrencyCode)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsLedgerUpdatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsLedgerUpdatedCopyWith(_WorkspaceSettingsLedgerUpdated value, $Res Function(_WorkspaceSettingsLedgerUpdated) _then) = __$WorkspaceSettingsLedgerUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, String name, String baseCurrencyCode
});




}
/// @nodoc
class __$WorkspaceSettingsLedgerUpdatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsLedgerUpdatedCopyWith<$Res> {
  __$WorkspaceSettingsLedgerUpdatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsLedgerUpdated _self;
  final $Res Function(_WorkspaceSettingsLedgerUpdated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? baseCurrencyCode = null,}) {
  return _then(_WorkspaceSettingsLedgerUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsLedgerDuplicated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsLedgerDuplicated({required this.sourceLedgerId, required this.name, required this.baseCurrencyCode});
  

 final  String sourceLedgerId;
 final  String name;
 final  String baseCurrencyCode;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsLedgerDuplicatedCopyWith<_WorkspaceSettingsLedgerDuplicated> get copyWith => __$WorkspaceSettingsLedgerDuplicatedCopyWithImpl<_WorkspaceSettingsLedgerDuplicated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsLedgerDuplicated&&(identical(other.sourceLedgerId, sourceLedgerId) || other.sourceLedgerId == sourceLedgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.baseCurrencyCode, baseCurrencyCode) || other.baseCurrencyCode == baseCurrencyCode));
}


@override
int get hashCode => Object.hash(runtimeType,sourceLedgerId,name,baseCurrencyCode);

@override
String toString() {
  return 'WorkspaceSettingsEvent.ledgerDuplicated(sourceLedgerId: $sourceLedgerId, name: $name, baseCurrencyCode: $baseCurrencyCode)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsLedgerDuplicatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsLedgerDuplicatedCopyWith(_WorkspaceSettingsLedgerDuplicated value, $Res Function(_WorkspaceSettingsLedgerDuplicated) _then) = __$WorkspaceSettingsLedgerDuplicatedCopyWithImpl;
@useResult
$Res call({
 String sourceLedgerId, String name, String baseCurrencyCode
});




}
/// @nodoc
class __$WorkspaceSettingsLedgerDuplicatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsLedgerDuplicatedCopyWith<$Res> {
  __$WorkspaceSettingsLedgerDuplicatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsLedgerDuplicated _self;
  final $Res Function(_WorkspaceSettingsLedgerDuplicated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sourceLedgerId = null,Object? name = null,Object? baseCurrencyCode = null,}) {
  return _then(_WorkspaceSettingsLedgerDuplicated(
sourceLedgerId: null == sourceLedgerId ? _self.sourceLedgerId : sourceLedgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,baseCurrencyCode: null == baseCurrencyCode ? _self.baseCurrencyCode : baseCurrencyCode // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsLedgerDeleted implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsLedgerDeleted(this.id);
  

 final  String id;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsLedgerDeletedCopyWith<_WorkspaceSettingsLedgerDeleted> get copyWith => __$WorkspaceSettingsLedgerDeletedCopyWithImpl<_WorkspaceSettingsLedgerDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsLedgerDeleted&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'WorkspaceSettingsEvent.ledgerDeleted(id: $id)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsLedgerDeletedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsLedgerDeletedCopyWith(_WorkspaceSettingsLedgerDeleted value, $Res Function(_WorkspaceSettingsLedgerDeleted) _then) = __$WorkspaceSettingsLedgerDeletedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class __$WorkspaceSettingsLedgerDeletedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsLedgerDeletedCopyWith<$Res> {
  __$WorkspaceSettingsLedgerDeletedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsLedgerDeleted _self;
  final $Res Function(_WorkspaceSettingsLedgerDeleted) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_WorkspaceSettingsLedgerDeleted(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsLedgerSelected implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsLedgerSelected(this.ledgerId);
  

 final  String ledgerId;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsLedgerSelectedCopyWith<_WorkspaceSettingsLedgerSelected> get copyWith => __$WorkspaceSettingsLedgerSelectedCopyWithImpl<_WorkspaceSettingsLedgerSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsLedgerSelected&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId);

@override
String toString() {
  return 'WorkspaceSettingsEvent.ledgerSelected(ledgerId: $ledgerId)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsLedgerSelectedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsLedgerSelectedCopyWith(_WorkspaceSettingsLedgerSelected value, $Res Function(_WorkspaceSettingsLedgerSelected) _then) = __$WorkspaceSettingsLedgerSelectedCopyWithImpl;
@useResult
$Res call({
 String ledgerId
});




}
/// @nodoc
class __$WorkspaceSettingsLedgerSelectedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsLedgerSelectedCopyWith<$Res> {
  __$WorkspaceSettingsLedgerSelectedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsLedgerSelected _self;
  final $Res Function(_WorkspaceSettingsLedgerSelected) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,}) {
  return _then(_WorkspaceSettingsLedgerSelected(
null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsCategoryCreated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsCategoryCreated({required this.ledgerId, required this.name, required this.type, this.parentId, this.color});
  

 final  String ledgerId;
 final  String name;
 final  CategoryType type;
 final  String? parentId;
 final  String? color;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsCategoryCreatedCopyWith<_WorkspaceSettingsCategoryCreated> get copyWith => __$WorkspaceSettingsCategoryCreatedCopyWithImpl<_WorkspaceSettingsCategoryCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsCategoryCreated&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId,name,type,parentId,color);

@override
String toString() {
  return 'WorkspaceSettingsEvent.categoryCreated(ledgerId: $ledgerId, name: $name, type: $type, parentId: $parentId, color: $color)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsCategoryCreatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsCategoryCreatedCopyWith(_WorkspaceSettingsCategoryCreated value, $Res Function(_WorkspaceSettingsCategoryCreated) _then) = __$WorkspaceSettingsCategoryCreatedCopyWithImpl;
@useResult
$Res call({
 String ledgerId, String name, CategoryType type, String? parentId, String? color
});




}
/// @nodoc
class __$WorkspaceSettingsCategoryCreatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsCategoryCreatedCopyWith<$Res> {
  __$WorkspaceSettingsCategoryCreatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsCategoryCreated _self;
  final $Res Function(_WorkspaceSettingsCategoryCreated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? name = null,Object? type = null,Object? parentId = freezed,Object? color = freezed,}) {
  return _then(_WorkspaceSettingsCategoryCreated(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CategoryType,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsCategoryUpdated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsCategoryUpdated({required this.id, required this.name, required this.type, this.parentId, this.color});
  

 final  String id;
 final  String name;
 final  CategoryType type;
 final  String? parentId;
 final  String? color;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsCategoryUpdatedCopyWith<_WorkspaceSettingsCategoryUpdated> get copyWith => __$WorkspaceSettingsCategoryUpdatedCopyWithImpl<_WorkspaceSettingsCategoryUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsCategoryUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,type,parentId,color);

@override
String toString() {
  return 'WorkspaceSettingsEvent.categoryUpdated(id: $id, name: $name, type: $type, parentId: $parentId, color: $color)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsCategoryUpdatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsCategoryUpdatedCopyWith(_WorkspaceSettingsCategoryUpdated value, $Res Function(_WorkspaceSettingsCategoryUpdated) _then) = __$WorkspaceSettingsCategoryUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, String name, CategoryType type, String? parentId, String? color
});




}
/// @nodoc
class __$WorkspaceSettingsCategoryUpdatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsCategoryUpdatedCopyWith<$Res> {
  __$WorkspaceSettingsCategoryUpdatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsCategoryUpdated _self;
  final $Res Function(_WorkspaceSettingsCategoryUpdated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? parentId = freezed,Object? color = freezed,}) {
  return _then(_WorkspaceSettingsCategoryUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CategoryType,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsCategoryDeleted implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsCategoryDeleted(this.id);
  

 final  String id;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsCategoryDeletedCopyWith<_WorkspaceSettingsCategoryDeleted> get copyWith => __$WorkspaceSettingsCategoryDeletedCopyWithImpl<_WorkspaceSettingsCategoryDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsCategoryDeleted&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'WorkspaceSettingsEvent.categoryDeleted(id: $id)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsCategoryDeletedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsCategoryDeletedCopyWith(_WorkspaceSettingsCategoryDeleted value, $Res Function(_WorkspaceSettingsCategoryDeleted) _then) = __$WorkspaceSettingsCategoryDeletedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class __$WorkspaceSettingsCategoryDeletedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsCategoryDeletedCopyWith<$Res> {
  __$WorkspaceSettingsCategoryDeletedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsCategoryDeleted _self;
  final $Res Function(_WorkspaceSettingsCategoryDeleted) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_WorkspaceSettingsCategoryDeleted(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsWalletCreated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsWalletCreated({required this.name, required this.type, required this.currencyCode, required this.openingBalanceMinor, this.includeInTotal = true, this.icon, this.color});
  

 final  String name;
 final  WalletType type;
 final  String currencyCode;
 final  int openingBalanceMinor;
@JsonKey() final  bool includeInTotal;
 final  String? icon;
 final  String? color;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsWalletCreatedCopyWith<_WorkspaceSettingsWalletCreated> get copyWith => __$WorkspaceSettingsWalletCreatedCopyWithImpl<_WorkspaceSettingsWalletCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsWalletCreated&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.includeInTotal, includeInTotal) || other.includeInTotal == includeInTotal)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode => Object.hash(runtimeType,name,type,currencyCode,openingBalanceMinor,includeInTotal,icon,color);

@override
String toString() {
  return 'WorkspaceSettingsEvent.walletCreated(name: $name, type: $type, currencyCode: $currencyCode, openingBalanceMinor: $openingBalanceMinor, includeInTotal: $includeInTotal, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsWalletCreatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsWalletCreatedCopyWith(_WorkspaceSettingsWalletCreated value, $Res Function(_WorkspaceSettingsWalletCreated) _then) = __$WorkspaceSettingsWalletCreatedCopyWithImpl;
@useResult
$Res call({
 String name, WalletType type, String currencyCode, int openingBalanceMinor, bool includeInTotal, String? icon, String? color
});




}
/// @nodoc
class __$WorkspaceSettingsWalletCreatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsWalletCreatedCopyWith<$Res> {
  __$WorkspaceSettingsWalletCreatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsWalletCreated _self;
  final $Res Function(_WorkspaceSettingsWalletCreated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? type = null,Object? currencyCode = null,Object? openingBalanceMinor = null,Object? includeInTotal = null,Object? icon = freezed,Object? color = freezed,}) {
  return _then(_WorkspaceSettingsWalletCreated(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WalletType,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,includeInTotal: null == includeInTotal ? _self.includeInTotal : includeInTotal // ignore: cast_nullable_to_non_nullable
as bool,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsWalletUpdated implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsWalletUpdated({required this.id, required this.name, required this.type, required this.currencyCode, required this.openingBalanceMinor, this.includeInTotal = true, this.icon, this.color});
  

 final  String id;
 final  String name;
 final  WalletType type;
 final  String currencyCode;
 final  int openingBalanceMinor;
@JsonKey() final  bool includeInTotal;
 final  String? icon;
 final  String? color;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsWalletUpdatedCopyWith<_WorkspaceSettingsWalletUpdated> get copyWith => __$WorkspaceSettingsWalletUpdatedCopyWithImpl<_WorkspaceSettingsWalletUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsWalletUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.openingBalanceMinor, openingBalanceMinor) || other.openingBalanceMinor == openingBalanceMinor)&&(identical(other.includeInTotal, includeInTotal) || other.includeInTotal == includeInTotal)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,type,currencyCode,openingBalanceMinor,includeInTotal,icon,color);

@override
String toString() {
  return 'WorkspaceSettingsEvent.walletUpdated(id: $id, name: $name, type: $type, currencyCode: $currencyCode, openingBalanceMinor: $openingBalanceMinor, includeInTotal: $includeInTotal, icon: $icon, color: $color)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsWalletUpdatedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsWalletUpdatedCopyWith(_WorkspaceSettingsWalletUpdated value, $Res Function(_WorkspaceSettingsWalletUpdated) _then) = __$WorkspaceSettingsWalletUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, String name, WalletType type, String currencyCode, int openingBalanceMinor, bool includeInTotal, String? icon, String? color
});




}
/// @nodoc
class __$WorkspaceSettingsWalletUpdatedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsWalletUpdatedCopyWith<$Res> {
  __$WorkspaceSettingsWalletUpdatedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsWalletUpdated _self;
  final $Res Function(_WorkspaceSettingsWalletUpdated) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? currencyCode = null,Object? openingBalanceMinor = null,Object? includeInTotal = null,Object? icon = freezed,Object? color = freezed,}) {
  return _then(_WorkspaceSettingsWalletUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as WalletType,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,openingBalanceMinor: null == openingBalanceMinor ? _self.openingBalanceMinor : openingBalanceMinor // ignore: cast_nullable_to_non_nullable
as int,includeInTotal: null == includeInTotal ? _self.includeInTotal : includeInTotal // ignore: cast_nullable_to_non_nullable
as bool,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _WorkspaceSettingsWalletDeleted implements WorkspaceSettingsEvent {
  const _WorkspaceSettingsWalletDeleted(this.id);
  

 final  String id;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsWalletDeletedCopyWith<_WorkspaceSettingsWalletDeleted> get copyWith => __$WorkspaceSettingsWalletDeletedCopyWithImpl<_WorkspaceSettingsWalletDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsWalletDeleted&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'WorkspaceSettingsEvent.walletDeleted(id: $id)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsWalletDeletedCopyWith<$Res> implements $WorkspaceSettingsEventCopyWith<$Res> {
  factory _$WorkspaceSettingsWalletDeletedCopyWith(_WorkspaceSettingsWalletDeleted value, $Res Function(_WorkspaceSettingsWalletDeleted) _then) = __$WorkspaceSettingsWalletDeletedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class __$WorkspaceSettingsWalletDeletedCopyWithImpl<$Res>
    implements _$WorkspaceSettingsWalletDeletedCopyWith<$Res> {
  __$WorkspaceSettingsWalletDeletedCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsWalletDeleted _self;
  final $Res Function(_WorkspaceSettingsWalletDeleted) _then;

/// Create a copy of WorkspaceSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_WorkspaceSettingsWalletDeleted(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$WorkspaceSettingsState {

/// Status of the most recent asynchronous operation.
 AppStatus get status;/// Operation associated with [status] and [error].
 WorkspaceSettingsOperation? get activeOperation;/// Presentation error emitted by the most recent failed operation.
 AppError? get error;/// Ledgers owned by the signed-in user.
 List<Ledger> get ledgers;/// Active ledger identifier whose categories and wallets are displayed.
 String? get selectedLedgerId;/// Active categories belonging to [selectedLedgerId].
 List<Category> get categories;/// Active wallets belonging to [selectedLedgerId].
 List<Wallet> get wallets;/// Active filter tab for the categories card.
 CategoryFilter get categoryFilter;
/// Create a copy of WorkspaceSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkspaceSettingsStateCopyWith<WorkspaceSettingsState> get copyWith => _$WorkspaceSettingsStateCopyWithImpl<WorkspaceSettingsState>(this as WorkspaceSettingsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceSettingsState&&(identical(other.status, status) || other.status == status)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.ledgers, ledgers)&&(identical(other.selectedLedgerId, selectedLedgerId) || other.selectedLedgerId == selectedLedgerId)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.wallets, wallets)&&(identical(other.categoryFilter, categoryFilter) || other.categoryFilter == categoryFilter));
}


@override
int get hashCode => Object.hash(runtimeType,status,activeOperation,error,const DeepCollectionEquality().hash(ledgers),selectedLedgerId,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(wallets),categoryFilter);

@override
String toString() {
  return 'WorkspaceSettingsState(status: $status, activeOperation: $activeOperation, error: $error, ledgers: $ledgers, selectedLedgerId: $selectedLedgerId, categories: $categories, wallets: $wallets, categoryFilter: $categoryFilter)';
}


}

/// @nodoc
abstract mixin class $WorkspaceSettingsStateCopyWith<$Res>  {
  factory $WorkspaceSettingsStateCopyWith(WorkspaceSettingsState value, $Res Function(WorkspaceSettingsState) _then) = _$WorkspaceSettingsStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, WorkspaceSettingsOperation? activeOperation, AppError? error, List<Ledger> ledgers, String? selectedLedgerId, List<Category> categories, List<Wallet> wallets, CategoryFilter categoryFilter
});




}
/// @nodoc
class _$WorkspaceSettingsStateCopyWithImpl<$Res>
    implements $WorkspaceSettingsStateCopyWith<$Res> {
  _$WorkspaceSettingsStateCopyWithImpl(this._self, this._then);

  final WorkspaceSettingsState _self;
  final $Res Function(WorkspaceSettingsState) _then;

/// Create a copy of WorkspaceSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? activeOperation = freezed,Object? error = freezed,Object? ledgers = null,Object? selectedLedgerId = freezed,Object? categories = null,Object? wallets = null,Object? categoryFilter = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as WorkspaceSettingsOperation?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,ledgers: null == ledgers ? _self.ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,selectedLedgerId: freezed == selectedLedgerId ? _self.selectedLedgerId : selectedLedgerId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,wallets: null == wallets ? _self.wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categoryFilter: null == categoryFilter ? _self.categoryFilter : categoryFilter // ignore: cast_nullable_to_non_nullable
as CategoryFilter,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkspaceSettingsState].
extension WorkspaceSettingsStatePatterns on WorkspaceSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkspaceSettingsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkspaceSettingsState value)  $default,){
final _that = this;
switch (_that) {
case _WorkspaceSettingsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkspaceSettingsState value)?  $default,){
final _that = this;
switch (_that) {
case _WorkspaceSettingsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  WorkspaceSettingsOperation? activeOperation,  AppError? error,  List<Ledger> ledgers,  String? selectedLedgerId,  List<Category> categories,  List<Wallet> wallets,  CategoryFilter categoryFilter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsState() when $default != null:
return $default(_that.status,_that.activeOperation,_that.error,_that.ledgers,_that.selectedLedgerId,_that.categories,_that.wallets,_that.categoryFilter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  WorkspaceSettingsOperation? activeOperation,  AppError? error,  List<Ledger> ledgers,  String? selectedLedgerId,  List<Category> categories,  List<Wallet> wallets,  CategoryFilter categoryFilter)  $default,) {final _that = this;
switch (_that) {
case _WorkspaceSettingsState():
return $default(_that.status,_that.activeOperation,_that.error,_that.ledgers,_that.selectedLedgerId,_that.categories,_that.wallets,_that.categoryFilter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  WorkspaceSettingsOperation? activeOperation,  AppError? error,  List<Ledger> ledgers,  String? selectedLedgerId,  List<Category> categories,  List<Wallet> wallets,  CategoryFilter categoryFilter)?  $default,) {final _that = this;
switch (_that) {
case _WorkspaceSettingsState() when $default != null:
return $default(_that.status,_that.activeOperation,_that.error,_that.ledgers,_that.selectedLedgerId,_that.categories,_that.wallets,_that.categoryFilter);case _:
  return null;

}
}

}

/// @nodoc


class _WorkspaceSettingsState extends WorkspaceSettingsState {
  const _WorkspaceSettingsState({this.status = AppStatus.initial, this.activeOperation, this.error, final  List<Ledger> ledgers = const <Ledger>[], this.selectedLedgerId, final  List<Category> categories = const <Category>[], final  List<Wallet> wallets = const <Wallet>[], this.categoryFilter = CategoryFilter.all}): _ledgers = ledgers,_categories = categories,_wallets = wallets,super._();
  

/// Status of the most recent asynchronous operation.
@override@JsonKey() final  AppStatus status;
/// Operation associated with [status] and [error].
@override final  WorkspaceSettingsOperation? activeOperation;
/// Presentation error emitted by the most recent failed operation.
@override final  AppError? error;
/// Ledgers owned by the signed-in user.
 final  List<Ledger> _ledgers;
/// Ledgers owned by the signed-in user.
@override@JsonKey() List<Ledger> get ledgers {
  if (_ledgers is EqualUnmodifiableListView) return _ledgers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ledgers);
}

/// Active ledger identifier whose categories and wallets are displayed.
@override final  String? selectedLedgerId;
/// Active categories belonging to [selectedLedgerId].
 final  List<Category> _categories;
/// Active categories belonging to [selectedLedgerId].
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// Active wallets belonging to [selectedLedgerId].
 final  List<Wallet> _wallets;
/// Active wallets belonging to [selectedLedgerId].
@override@JsonKey() List<Wallet> get wallets {
  if (_wallets is EqualUnmodifiableListView) return _wallets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wallets);
}

/// Active filter tab for the categories card.
@override@JsonKey() final  CategoryFilter categoryFilter;

/// Create a copy of WorkspaceSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkspaceSettingsStateCopyWith<_WorkspaceSettingsState> get copyWith => __$WorkspaceSettingsStateCopyWithImpl<_WorkspaceSettingsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsState&&(identical(other.status, status) || other.status == status)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other._ledgers, _ledgers)&&(identical(other.selectedLedgerId, selectedLedgerId) || other.selectedLedgerId == selectedLedgerId)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&(identical(other.categoryFilter, categoryFilter) || other.categoryFilter == categoryFilter));
}


@override
int get hashCode => Object.hash(runtimeType,status,activeOperation,error,const DeepCollectionEquality().hash(_ledgers),selectedLedgerId,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_wallets),categoryFilter);

@override
String toString() {
  return 'WorkspaceSettingsState(status: $status, activeOperation: $activeOperation, error: $error, ledgers: $ledgers, selectedLedgerId: $selectedLedgerId, categories: $categories, wallets: $wallets, categoryFilter: $categoryFilter)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsStateCopyWith<$Res> implements $WorkspaceSettingsStateCopyWith<$Res> {
  factory _$WorkspaceSettingsStateCopyWith(_WorkspaceSettingsState value, $Res Function(_WorkspaceSettingsState) _then) = __$WorkspaceSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, WorkspaceSettingsOperation? activeOperation, AppError? error, List<Ledger> ledgers, String? selectedLedgerId, List<Category> categories, List<Wallet> wallets, CategoryFilter categoryFilter
});




}
/// @nodoc
class __$WorkspaceSettingsStateCopyWithImpl<$Res>
    implements _$WorkspaceSettingsStateCopyWith<$Res> {
  __$WorkspaceSettingsStateCopyWithImpl(this._self, this._then);

  final _WorkspaceSettingsState _self;
  final $Res Function(_WorkspaceSettingsState) _then;

/// Create a copy of WorkspaceSettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? activeOperation = freezed,Object? error = freezed,Object? ledgers = null,Object? selectedLedgerId = freezed,Object? categories = null,Object? wallets = null,Object? categoryFilter = null,}) {
  return _then(_WorkspaceSettingsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as WorkspaceSettingsOperation?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,ledgers: null == ledgers ? _self._ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,selectedLedgerId: freezed == selectedLedgerId ? _self.selectedLedgerId : selectedLedgerId // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,wallets: null == wallets ? _self._wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categoryFilter: null == categoryFilter ? _self.categoryFilter : categoryFilter // ignore: cast_nullable_to_non_nullable
as CategoryFilter,
  ));
}


}

// dart format on
