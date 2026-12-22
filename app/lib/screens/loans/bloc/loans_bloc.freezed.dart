// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'loans_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoansEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoansEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LoansEvent()';
}


}

/// @nodoc
class $LoansEventCopyWith<$Res>  {
$LoansEventCopyWith(LoansEvent _, $Res Function(LoansEvent) __);
}


/// Adds pattern-matching-related methods to [LoansEvent].
extension LoansEventPatterns on LoansEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _LoansStarted value)?  started,TResult Function( _LoansRetryRequested value)?  retryRequested,TResult Function( _LoansViewModeChanged value)?  viewModeChanged,TResult Function( _LoansFilterChanged value)?  filterChanged,TResult Function( _LoansContactFilterChanged value)?  contactFilterChanged,TResult Function( _LoansContactCreated value)?  contactCreated,TResult Function( _LoansDebtCreated value)?  debtCreated,TResult Function( _LoansDebtUpdated value)?  debtUpdated,TResult Function( _LoansDebtDeleted value)?  debtDeleted,TResult Function( _LoansSettlementRecorded value)?  settlementRecorded,TResult Function( _LoansSettlementDeleted value)?  settlementDeleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoansStarted() when started != null:
return started(_that);case _LoansRetryRequested() when retryRequested != null:
return retryRequested(_that);case _LoansViewModeChanged() when viewModeChanged != null:
return viewModeChanged(_that);case _LoansFilterChanged() when filterChanged != null:
return filterChanged(_that);case _LoansContactFilterChanged() when contactFilterChanged != null:
return contactFilterChanged(_that);case _LoansContactCreated() when contactCreated != null:
return contactCreated(_that);case _LoansDebtCreated() when debtCreated != null:
return debtCreated(_that);case _LoansDebtUpdated() when debtUpdated != null:
return debtUpdated(_that);case _LoansDebtDeleted() when debtDeleted != null:
return debtDeleted(_that);case _LoansSettlementRecorded() when settlementRecorded != null:
return settlementRecorded(_that);case _LoansSettlementDeleted() when settlementDeleted != null:
return settlementDeleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _LoansStarted value)  started,required TResult Function( _LoansRetryRequested value)  retryRequested,required TResult Function( _LoansViewModeChanged value)  viewModeChanged,required TResult Function( _LoansFilterChanged value)  filterChanged,required TResult Function( _LoansContactFilterChanged value)  contactFilterChanged,required TResult Function( _LoansContactCreated value)  contactCreated,required TResult Function( _LoansDebtCreated value)  debtCreated,required TResult Function( _LoansDebtUpdated value)  debtUpdated,required TResult Function( _LoansDebtDeleted value)  debtDeleted,required TResult Function( _LoansSettlementRecorded value)  settlementRecorded,required TResult Function( _LoansSettlementDeleted value)  settlementDeleted,}){
final _that = this;
switch (_that) {
case _LoansStarted():
return started(_that);case _LoansRetryRequested():
return retryRequested(_that);case _LoansViewModeChanged():
return viewModeChanged(_that);case _LoansFilterChanged():
return filterChanged(_that);case _LoansContactFilterChanged():
return contactFilterChanged(_that);case _LoansContactCreated():
return contactCreated(_that);case _LoansDebtCreated():
return debtCreated(_that);case _LoansDebtUpdated():
return debtUpdated(_that);case _LoansDebtDeleted():
return debtDeleted(_that);case _LoansSettlementRecorded():
return settlementRecorded(_that);case _LoansSettlementDeleted():
return settlementDeleted(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _LoansStarted value)?  started,TResult? Function( _LoansRetryRequested value)?  retryRequested,TResult? Function( _LoansViewModeChanged value)?  viewModeChanged,TResult? Function( _LoansFilterChanged value)?  filterChanged,TResult? Function( _LoansContactFilterChanged value)?  contactFilterChanged,TResult? Function( _LoansContactCreated value)?  contactCreated,TResult? Function( _LoansDebtCreated value)?  debtCreated,TResult? Function( _LoansDebtUpdated value)?  debtUpdated,TResult? Function( _LoansDebtDeleted value)?  debtDeleted,TResult? Function( _LoansSettlementRecorded value)?  settlementRecorded,TResult? Function( _LoansSettlementDeleted value)?  settlementDeleted,}){
final _that = this;
switch (_that) {
case _LoansStarted() when started != null:
return started(_that);case _LoansRetryRequested() when retryRequested != null:
return retryRequested(_that);case _LoansViewModeChanged() when viewModeChanged != null:
return viewModeChanged(_that);case _LoansFilterChanged() when filterChanged != null:
return filterChanged(_that);case _LoansContactFilterChanged() when contactFilterChanged != null:
return contactFilterChanged(_that);case _LoansContactCreated() when contactCreated != null:
return contactCreated(_that);case _LoansDebtCreated() when debtCreated != null:
return debtCreated(_that);case _LoansDebtUpdated() when debtUpdated != null:
return debtUpdated(_that);case _LoansDebtDeleted() when debtDeleted != null:
return debtDeleted(_that);case _LoansSettlementRecorded() when settlementRecorded != null:
return settlementRecorded(_that);case _LoansSettlementDeleted() when settlementDeleted != null:
return settlementDeleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  retryRequested,TResult Function( LoansViewMode mode)?  viewModeChanged,TResult Function( LoansFilter filter)?  filterChanged,TResult Function( String? contactId)?  contactFilterChanged,TResult Function( String name,  String? phone,  String? note)?  contactCreated,TResult Function( String contactId,  DebtDirection direction,  String title,  String currencyCode,  int principalMinor,  DateTime issuedAt,  DateTime? dueAt,  String? note,  bool recordTransaction,  String? ledgerId,  String? walletId)?  debtCreated,TResult Function( String id,  String title,  DateTime? dueAt,  String? note)?  debtUpdated,TResult Function( String id)?  debtDeleted,TResult Function( String debtId,  int principalMinor,  int interestMinor,  DateTime settledAt,  String? note,  bool recordTransaction,  String? ledgerId,  String? walletId,  String? interestCategoryId)?  settlementRecorded,TResult Function( String debtId,  String settlementId)?  settlementDeleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoansStarted() when started != null:
return started();case _LoansRetryRequested() when retryRequested != null:
return retryRequested();case _LoansViewModeChanged() when viewModeChanged != null:
return viewModeChanged(_that.mode);case _LoansFilterChanged() when filterChanged != null:
return filterChanged(_that.filter);case _LoansContactFilterChanged() when contactFilterChanged != null:
return contactFilterChanged(_that.contactId);case _LoansContactCreated() when contactCreated != null:
return contactCreated(_that.name,_that.phone,_that.note);case _LoansDebtCreated() when debtCreated != null:
return debtCreated(_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.issuedAt,_that.dueAt,_that.note,_that.recordTransaction,_that.ledgerId,_that.walletId);case _LoansDebtUpdated() when debtUpdated != null:
return debtUpdated(_that.id,_that.title,_that.dueAt,_that.note);case _LoansDebtDeleted() when debtDeleted != null:
return debtDeleted(_that.id);case _LoansSettlementRecorded() when settlementRecorded != null:
return settlementRecorded(_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.note,_that.recordTransaction,_that.ledgerId,_that.walletId,_that.interestCategoryId);case _LoansSettlementDeleted() when settlementDeleted != null:
return settlementDeleted(_that.debtId,_that.settlementId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  retryRequested,required TResult Function( LoansViewMode mode)  viewModeChanged,required TResult Function( LoansFilter filter)  filterChanged,required TResult Function( String? contactId)  contactFilterChanged,required TResult Function( String name,  String? phone,  String? note)  contactCreated,required TResult Function( String contactId,  DebtDirection direction,  String title,  String currencyCode,  int principalMinor,  DateTime issuedAt,  DateTime? dueAt,  String? note,  bool recordTransaction,  String? ledgerId,  String? walletId)  debtCreated,required TResult Function( String id,  String title,  DateTime? dueAt,  String? note)  debtUpdated,required TResult Function( String id)  debtDeleted,required TResult Function( String debtId,  int principalMinor,  int interestMinor,  DateTime settledAt,  String? note,  bool recordTransaction,  String? ledgerId,  String? walletId,  String? interestCategoryId)  settlementRecorded,required TResult Function( String debtId,  String settlementId)  settlementDeleted,}) {final _that = this;
switch (_that) {
case _LoansStarted():
return started();case _LoansRetryRequested():
return retryRequested();case _LoansViewModeChanged():
return viewModeChanged(_that.mode);case _LoansFilterChanged():
return filterChanged(_that.filter);case _LoansContactFilterChanged():
return contactFilterChanged(_that.contactId);case _LoansContactCreated():
return contactCreated(_that.name,_that.phone,_that.note);case _LoansDebtCreated():
return debtCreated(_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.issuedAt,_that.dueAt,_that.note,_that.recordTransaction,_that.ledgerId,_that.walletId);case _LoansDebtUpdated():
return debtUpdated(_that.id,_that.title,_that.dueAt,_that.note);case _LoansDebtDeleted():
return debtDeleted(_that.id);case _LoansSettlementRecorded():
return settlementRecorded(_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.note,_that.recordTransaction,_that.ledgerId,_that.walletId,_that.interestCategoryId);case _LoansSettlementDeleted():
return settlementDeleted(_that.debtId,_that.settlementId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  retryRequested,TResult? Function( LoansViewMode mode)?  viewModeChanged,TResult? Function( LoansFilter filter)?  filterChanged,TResult? Function( String? contactId)?  contactFilterChanged,TResult? Function( String name,  String? phone,  String? note)?  contactCreated,TResult? Function( String contactId,  DebtDirection direction,  String title,  String currencyCode,  int principalMinor,  DateTime issuedAt,  DateTime? dueAt,  String? note,  bool recordTransaction,  String? ledgerId,  String? walletId)?  debtCreated,TResult? Function( String id,  String title,  DateTime? dueAt,  String? note)?  debtUpdated,TResult? Function( String id)?  debtDeleted,TResult? Function( String debtId,  int principalMinor,  int interestMinor,  DateTime settledAt,  String? note,  bool recordTransaction,  String? ledgerId,  String? walletId,  String? interestCategoryId)?  settlementRecorded,TResult? Function( String debtId,  String settlementId)?  settlementDeleted,}) {final _that = this;
switch (_that) {
case _LoansStarted() when started != null:
return started();case _LoansRetryRequested() when retryRequested != null:
return retryRequested();case _LoansViewModeChanged() when viewModeChanged != null:
return viewModeChanged(_that.mode);case _LoansFilterChanged() when filterChanged != null:
return filterChanged(_that.filter);case _LoansContactFilterChanged() when contactFilterChanged != null:
return contactFilterChanged(_that.contactId);case _LoansContactCreated() when contactCreated != null:
return contactCreated(_that.name,_that.phone,_that.note);case _LoansDebtCreated() when debtCreated != null:
return debtCreated(_that.contactId,_that.direction,_that.title,_that.currencyCode,_that.principalMinor,_that.issuedAt,_that.dueAt,_that.note,_that.recordTransaction,_that.ledgerId,_that.walletId);case _LoansDebtUpdated() when debtUpdated != null:
return debtUpdated(_that.id,_that.title,_that.dueAt,_that.note);case _LoansDebtDeleted() when debtDeleted != null:
return debtDeleted(_that.id);case _LoansSettlementRecorded() when settlementRecorded != null:
return settlementRecorded(_that.debtId,_that.principalMinor,_that.interestMinor,_that.settledAt,_that.note,_that.recordTransaction,_that.ledgerId,_that.walletId,_that.interestCategoryId);case _LoansSettlementDeleted() when settlementDeleted != null:
return settlementDeleted(_that.debtId,_that.settlementId);case _:
  return null;

}
}

}

/// @nodoc


class _LoansStarted implements LoansEvent {
  const _LoansStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LoansEvent.started()';
}


}




/// @nodoc


class _LoansRetryRequested implements LoansEvent {
  const _LoansRetryRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansRetryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LoansEvent.retryRequested()';
}


}




/// @nodoc


class _LoansViewModeChanged implements LoansEvent {
  const _LoansViewModeChanged(this.mode);
  

 final  LoansViewMode mode;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansViewModeChangedCopyWith<_LoansViewModeChanged> get copyWith => __$LoansViewModeChangedCopyWithImpl<_LoansViewModeChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansViewModeChanged&&(identical(other.mode, mode) || other.mode == mode));
}


@override
int get hashCode => Object.hash(runtimeType,mode);

@override
String toString() {
  return 'LoansEvent.viewModeChanged(mode: $mode)';
}


}

/// @nodoc
abstract mixin class _$LoansViewModeChangedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansViewModeChangedCopyWith(_LoansViewModeChanged value, $Res Function(_LoansViewModeChanged) _then) = __$LoansViewModeChangedCopyWithImpl;
@useResult
$Res call({
 LoansViewMode mode
});




}
/// @nodoc
class __$LoansViewModeChangedCopyWithImpl<$Res>
    implements _$LoansViewModeChangedCopyWith<$Res> {
  __$LoansViewModeChangedCopyWithImpl(this._self, this._then);

  final _LoansViewModeChanged _self;
  final $Res Function(_LoansViewModeChanged) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mode = null,}) {
  return _then(_LoansViewModeChanged(
null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as LoansViewMode,
  ));
}


}

/// @nodoc


class _LoansFilterChanged implements LoansEvent {
  const _LoansFilterChanged(this.filter);
  

 final  LoansFilter filter;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansFilterChangedCopyWith<_LoansFilterChanged> get copyWith => __$LoansFilterChangedCopyWithImpl<_LoansFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansFilterChanged&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,filter);

@override
String toString() {
  return 'LoansEvent.filterChanged(filter: $filter)';
}


}

/// @nodoc
abstract mixin class _$LoansFilterChangedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansFilterChangedCopyWith(_LoansFilterChanged value, $Res Function(_LoansFilterChanged) _then) = __$LoansFilterChangedCopyWithImpl;
@useResult
$Res call({
 LoansFilter filter
});




}
/// @nodoc
class __$LoansFilterChangedCopyWithImpl<$Res>
    implements _$LoansFilterChangedCopyWith<$Res> {
  __$LoansFilterChangedCopyWithImpl(this._self, this._then);

  final _LoansFilterChanged _self;
  final $Res Function(_LoansFilterChanged) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(_LoansFilterChanged(
null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LoansFilter,
  ));
}


}

/// @nodoc


class _LoansContactFilterChanged implements LoansEvent {
  const _LoansContactFilterChanged(this.contactId);
  

 final  String? contactId;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansContactFilterChangedCopyWith<_LoansContactFilterChanged> get copyWith => __$LoansContactFilterChangedCopyWithImpl<_LoansContactFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansContactFilterChanged&&(identical(other.contactId, contactId) || other.contactId == contactId));
}


@override
int get hashCode => Object.hash(runtimeType,contactId);

@override
String toString() {
  return 'LoansEvent.contactFilterChanged(contactId: $contactId)';
}


}

/// @nodoc
abstract mixin class _$LoansContactFilterChangedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansContactFilterChangedCopyWith(_LoansContactFilterChanged value, $Res Function(_LoansContactFilterChanged) _then) = __$LoansContactFilterChangedCopyWithImpl;
@useResult
$Res call({
 String? contactId
});




}
/// @nodoc
class __$LoansContactFilterChangedCopyWithImpl<$Res>
    implements _$LoansContactFilterChangedCopyWith<$Res> {
  __$LoansContactFilterChangedCopyWithImpl(this._self, this._then);

  final _LoansContactFilterChanged _self;
  final $Res Function(_LoansContactFilterChanged) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? contactId = freezed,}) {
  return _then(_LoansContactFilterChanged(
freezed == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LoansContactCreated implements LoansEvent {
  const _LoansContactCreated({required this.name, this.phone, this.note});
  

 final  String name;
 final  String? phone;
 final  String? note;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansContactCreatedCopyWith<_LoansContactCreated> get copyWith => __$LoansContactCreatedCopyWithImpl<_LoansContactCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansContactCreated&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,name,phone,note);

@override
String toString() {
  return 'LoansEvent.contactCreated(name: $name, phone: $phone, note: $note)';
}


}

/// @nodoc
abstract mixin class _$LoansContactCreatedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansContactCreatedCopyWith(_LoansContactCreated value, $Res Function(_LoansContactCreated) _then) = __$LoansContactCreatedCopyWithImpl;
@useResult
$Res call({
 String name, String? phone, String? note
});




}
/// @nodoc
class __$LoansContactCreatedCopyWithImpl<$Res>
    implements _$LoansContactCreatedCopyWith<$Res> {
  __$LoansContactCreatedCopyWithImpl(this._self, this._then);

  final _LoansContactCreated _self;
  final $Res Function(_LoansContactCreated) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = freezed,Object? note = freezed,}) {
  return _then(_LoansContactCreated(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LoansDebtCreated implements LoansEvent {
  const _LoansDebtCreated({required this.contactId, required this.direction, required this.title, required this.currencyCode, required this.principalMinor, required this.issuedAt, this.dueAt, this.note, this.recordTransaction = false, this.ledgerId, this.walletId});
  

 final  String contactId;
 final  DebtDirection direction;
 final  String title;
 final  String currencyCode;
 final  int principalMinor;
 final  DateTime issuedAt;
 final  DateTime? dueAt;
 final  String? note;
@JsonKey() final  bool recordTransaction;
 final  String? ledgerId;
 final  String? walletId;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansDebtCreatedCopyWith<_LoansDebtCreated> get copyWith => __$LoansDebtCreatedCopyWithImpl<_LoansDebtCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansDebtCreated&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.title, title) || other.title == title)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.recordTransaction, recordTransaction) || other.recordTransaction == recordTransaction)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.walletId, walletId) || other.walletId == walletId));
}


@override
int get hashCode => Object.hash(runtimeType,contactId,direction,title,currencyCode,principalMinor,issuedAt,dueAt,note,recordTransaction,ledgerId,walletId);

@override
String toString() {
  return 'LoansEvent.debtCreated(contactId: $contactId, direction: $direction, title: $title, currencyCode: $currencyCode, principalMinor: $principalMinor, issuedAt: $issuedAt, dueAt: $dueAt, note: $note, recordTransaction: $recordTransaction, ledgerId: $ledgerId, walletId: $walletId)';
}


}

/// @nodoc
abstract mixin class _$LoansDebtCreatedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansDebtCreatedCopyWith(_LoansDebtCreated value, $Res Function(_LoansDebtCreated) _then) = __$LoansDebtCreatedCopyWithImpl;
@useResult
$Res call({
 String contactId, DebtDirection direction, String title, String currencyCode, int principalMinor, DateTime issuedAt, DateTime? dueAt, String? note, bool recordTransaction, String? ledgerId, String? walletId
});




}
/// @nodoc
class __$LoansDebtCreatedCopyWithImpl<$Res>
    implements _$LoansDebtCreatedCopyWith<$Res> {
  __$LoansDebtCreatedCopyWithImpl(this._self, this._then);

  final _LoansDebtCreated _self;
  final $Res Function(_LoansDebtCreated) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? contactId = null,Object? direction = null,Object? title = null,Object? currencyCode = null,Object? principalMinor = null,Object? issuedAt = null,Object? dueAt = freezed,Object? note = freezed,Object? recordTransaction = null,Object? ledgerId = freezed,Object? walletId = freezed,}) {
  return _then(_LoansDebtCreated(
contactId: null == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as DebtDirection,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recordTransaction: null == recordTransaction ? _self.recordTransaction : recordTransaction // ignore: cast_nullable_to_non_nullable
as bool,ledgerId: freezed == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String?,walletId: freezed == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LoansDebtUpdated implements LoansEvent {
  const _LoansDebtUpdated({required this.id, required this.title, this.dueAt, this.note});
  

 final  String id;
 final  String title;
 final  DateTime? dueAt;
 final  String? note;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansDebtUpdatedCopyWith<_LoansDebtUpdated> get copyWith => __$LoansDebtUpdatedCopyWithImpl<_LoansDebtUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansDebtUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,dueAt,note);

@override
String toString() {
  return 'LoansEvent.debtUpdated(id: $id, title: $title, dueAt: $dueAt, note: $note)';
}


}

/// @nodoc
abstract mixin class _$LoansDebtUpdatedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansDebtUpdatedCopyWith(_LoansDebtUpdated value, $Res Function(_LoansDebtUpdated) _then) = __$LoansDebtUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime? dueAt, String? note
});




}
/// @nodoc
class __$LoansDebtUpdatedCopyWithImpl<$Res>
    implements _$LoansDebtUpdatedCopyWith<$Res> {
  __$LoansDebtUpdatedCopyWithImpl(this._self, this._then);

  final _LoansDebtUpdated _self;
  final $Res Function(_LoansDebtUpdated) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? dueAt = freezed,Object? note = freezed,}) {
  return _then(_LoansDebtUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LoansDebtDeleted implements LoansEvent {
  const _LoansDebtDeleted(this.id);
  

 final  String id;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansDebtDeletedCopyWith<_LoansDebtDeleted> get copyWith => __$LoansDebtDeletedCopyWithImpl<_LoansDebtDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansDebtDeleted&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'LoansEvent.debtDeleted(id: $id)';
}


}

/// @nodoc
abstract mixin class _$LoansDebtDeletedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansDebtDeletedCopyWith(_LoansDebtDeleted value, $Res Function(_LoansDebtDeleted) _then) = __$LoansDebtDeletedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class __$LoansDebtDeletedCopyWithImpl<$Res>
    implements _$LoansDebtDeletedCopyWith<$Res> {
  __$LoansDebtDeletedCopyWithImpl(this._self, this._then);

  final _LoansDebtDeleted _self;
  final $Res Function(_LoansDebtDeleted) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_LoansDebtDeleted(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LoansSettlementRecorded implements LoansEvent {
  const _LoansSettlementRecorded({required this.debtId, required this.principalMinor, this.interestMinor = 0, required this.settledAt, this.note, this.recordTransaction = false, this.ledgerId, this.walletId, this.interestCategoryId});
  

 final  String debtId;
 final  int principalMinor;
@JsonKey() final  int interestMinor;
 final  DateTime settledAt;
 final  String? note;
@JsonKey() final  bool recordTransaction;
 final  String? ledgerId;
 final  String? walletId;
 final  String? interestCategoryId;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansSettlementRecordedCopyWith<_LoansSettlementRecorded> get copyWith => __$LoansSettlementRecordedCopyWithImpl<_LoansSettlementRecorded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansSettlementRecorded&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.principalMinor, principalMinor) || other.principalMinor == principalMinor)&&(identical(other.interestMinor, interestMinor) || other.interestMinor == interestMinor)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.recordTransaction, recordTransaction) || other.recordTransaction == recordTransaction)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.interestCategoryId, interestCategoryId) || other.interestCategoryId == interestCategoryId));
}


@override
int get hashCode => Object.hash(runtimeType,debtId,principalMinor,interestMinor,settledAt,note,recordTransaction,ledgerId,walletId,interestCategoryId);

@override
String toString() {
  return 'LoansEvent.settlementRecorded(debtId: $debtId, principalMinor: $principalMinor, interestMinor: $interestMinor, settledAt: $settledAt, note: $note, recordTransaction: $recordTransaction, ledgerId: $ledgerId, walletId: $walletId, interestCategoryId: $interestCategoryId)';
}


}

/// @nodoc
abstract mixin class _$LoansSettlementRecordedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansSettlementRecordedCopyWith(_LoansSettlementRecorded value, $Res Function(_LoansSettlementRecorded) _then) = __$LoansSettlementRecordedCopyWithImpl;
@useResult
$Res call({
 String debtId, int principalMinor, int interestMinor, DateTime settledAt, String? note, bool recordTransaction, String? ledgerId, String? walletId, String? interestCategoryId
});




}
/// @nodoc
class __$LoansSettlementRecordedCopyWithImpl<$Res>
    implements _$LoansSettlementRecordedCopyWith<$Res> {
  __$LoansSettlementRecordedCopyWithImpl(this._self, this._then);

  final _LoansSettlementRecorded _self;
  final $Res Function(_LoansSettlementRecorded) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? debtId = null,Object? principalMinor = null,Object? interestMinor = null,Object? settledAt = null,Object? note = freezed,Object? recordTransaction = null,Object? ledgerId = freezed,Object? walletId = freezed,Object? interestCategoryId = freezed,}) {
  return _then(_LoansSettlementRecorded(
debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,principalMinor: null == principalMinor ? _self.principalMinor : principalMinor // ignore: cast_nullable_to_non_nullable
as int,interestMinor: null == interestMinor ? _self.interestMinor : interestMinor // ignore: cast_nullable_to_non_nullable
as int,settledAt: null == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,recordTransaction: null == recordTransaction ? _self.recordTransaction : recordTransaction // ignore: cast_nullable_to_non_nullable
as bool,ledgerId: freezed == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String?,walletId: freezed == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String?,interestCategoryId: freezed == interestCategoryId ? _self.interestCategoryId : interestCategoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LoansSettlementDeleted implements LoansEvent {
  const _LoansSettlementDeleted({required this.debtId, required this.settlementId});
  

 final  String debtId;
 final  String settlementId;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansSettlementDeletedCopyWith<_LoansSettlementDeleted> get copyWith => __$LoansSettlementDeletedCopyWithImpl<_LoansSettlementDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansSettlementDeleted&&(identical(other.debtId, debtId) || other.debtId == debtId)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId));
}


@override
int get hashCode => Object.hash(runtimeType,debtId,settlementId);

@override
String toString() {
  return 'LoansEvent.settlementDeleted(debtId: $debtId, settlementId: $settlementId)';
}


}

/// @nodoc
abstract mixin class _$LoansSettlementDeletedCopyWith<$Res> implements $LoansEventCopyWith<$Res> {
  factory _$LoansSettlementDeletedCopyWith(_LoansSettlementDeleted value, $Res Function(_LoansSettlementDeleted) _then) = __$LoansSettlementDeletedCopyWithImpl;
@useResult
$Res call({
 String debtId, String settlementId
});




}
/// @nodoc
class __$LoansSettlementDeletedCopyWithImpl<$Res>
    implements _$LoansSettlementDeletedCopyWith<$Res> {
  __$LoansSettlementDeletedCopyWithImpl(this._self, this._then);

  final _LoansSettlementDeleted _self;
  final $Res Function(_LoansSettlementDeleted) _then;

/// Create a copy of LoansEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? debtId = null,Object? settlementId = null,}) {
  return _then(_LoansSettlementDeleted(
debtId: null == debtId ? _self.debtId : debtId // ignore: cast_nullable_to_non_nullable
as String,settlementId: null == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$LoansState {

/// Current lifecycle status for asynchronous operations.
 AppStatus get status;/// Most recent asynchronous operation executed by [LoansBloc].
 LoansOperation? get activeOperation;/// Presentation error mapped from the most recent failed operation.
 AppError? get error;/// Active counterparty contacts owned by the user.
 List<Contact> get contacts;/// All tracked debts owned by the user with nested settlements.
 List<Debt> get debts;/// Ledgers owned by the user (used when recording wallet cash-flow transactions).
 List<Ledger> get ledgers;/// Active wallets owned by the user.
 List<Wallet> get wallets;/// Active categories across all ledgers (used when choosing an interest category).
 List<Category> get categories;/// Active view mode switching between flat debt rows and contact grouping.
 LoansViewMode get viewMode;/// Active direction/status filter tab.
 LoansFilter get filter;/// Optional contact identifier filtering visible debts.
 String? get selectedContactId;
/// Create a copy of LoansState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoansStateCopyWith<LoansState> get copyWith => _$LoansStateCopyWithImpl<LoansState>(this as LoansState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoansState&&(identical(other.status, status) || other.status == status)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.contacts, contacts)&&const DeepCollectionEquality().equals(other.debts, debts)&&const DeepCollectionEquality().equals(other.ledgers, ledgers)&&const DeepCollectionEquality().equals(other.wallets, wallets)&&const DeepCollectionEquality().equals(other.categories, categories)&&(identical(other.viewMode, viewMode) || other.viewMode == viewMode)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.selectedContactId, selectedContactId) || other.selectedContactId == selectedContactId));
}


@override
int get hashCode => Object.hash(runtimeType,status,activeOperation,error,const DeepCollectionEquality().hash(contacts),const DeepCollectionEquality().hash(debts),const DeepCollectionEquality().hash(ledgers),const DeepCollectionEquality().hash(wallets),const DeepCollectionEquality().hash(categories),viewMode,filter,selectedContactId);

@override
String toString() {
  return 'LoansState(status: $status, activeOperation: $activeOperation, error: $error, contacts: $contacts, debts: $debts, ledgers: $ledgers, wallets: $wallets, categories: $categories, viewMode: $viewMode, filter: $filter, selectedContactId: $selectedContactId)';
}


}

/// @nodoc
abstract mixin class $LoansStateCopyWith<$Res>  {
  factory $LoansStateCopyWith(LoansState value, $Res Function(LoansState) _then) = _$LoansStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, LoansOperation? activeOperation, AppError? error, List<Contact> contacts, List<Debt> debts, List<Ledger> ledgers, List<Wallet> wallets, List<Category> categories, LoansViewMode viewMode, LoansFilter filter, String? selectedContactId
});




}
/// @nodoc
class _$LoansStateCopyWithImpl<$Res>
    implements $LoansStateCopyWith<$Res> {
  _$LoansStateCopyWithImpl(this._self, this._then);

  final LoansState _self;
  final $Res Function(LoansState) _then;

/// Create a copy of LoansState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? activeOperation = freezed,Object? error = freezed,Object? contacts = null,Object? debts = null,Object? ledgers = null,Object? wallets = null,Object? categories = null,Object? viewMode = null,Object? filter = null,Object? selectedContactId = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as LoansOperation?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,debts: null == debts ? _self.debts : debts // ignore: cast_nullable_to_non_nullable
as List<Debt>,ledgers: null == ledgers ? _self.ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,wallets: null == wallets ? _self.wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,viewMode: null == viewMode ? _self.viewMode : viewMode // ignore: cast_nullable_to_non_nullable
as LoansViewMode,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LoansFilter,selectedContactId: freezed == selectedContactId ? _self.selectedContactId : selectedContactId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LoansState].
extension LoansStatePatterns on LoansState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoansState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoansState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoansState value)  $default,){
final _that = this;
switch (_that) {
case _LoansState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoansState value)?  $default,){
final _that = this;
switch (_that) {
case _LoansState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  LoansOperation? activeOperation,  AppError? error,  List<Contact> contacts,  List<Debt> debts,  List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  LoansViewMode viewMode,  LoansFilter filter,  String? selectedContactId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoansState() when $default != null:
return $default(_that.status,_that.activeOperation,_that.error,_that.contacts,_that.debts,_that.ledgers,_that.wallets,_that.categories,_that.viewMode,_that.filter,_that.selectedContactId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  LoansOperation? activeOperation,  AppError? error,  List<Contact> contacts,  List<Debt> debts,  List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  LoansViewMode viewMode,  LoansFilter filter,  String? selectedContactId)  $default,) {final _that = this;
switch (_that) {
case _LoansState():
return $default(_that.status,_that.activeOperation,_that.error,_that.contacts,_that.debts,_that.ledgers,_that.wallets,_that.categories,_that.viewMode,_that.filter,_that.selectedContactId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  LoansOperation? activeOperation,  AppError? error,  List<Contact> contacts,  List<Debt> debts,  List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  LoansViewMode viewMode,  LoansFilter filter,  String? selectedContactId)?  $default,) {final _that = this;
switch (_that) {
case _LoansState() when $default != null:
return $default(_that.status,_that.activeOperation,_that.error,_that.contacts,_that.debts,_that.ledgers,_that.wallets,_that.categories,_that.viewMode,_that.filter,_that.selectedContactId);case _:
  return null;

}
}

}

/// @nodoc


class _LoansState extends LoansState {
  const _LoansState({this.status = AppStatus.initial, this.activeOperation, this.error, final  List<Contact> contacts = const <Contact>[], final  List<Debt> debts = const <Debt>[], final  List<Ledger> ledgers = const <Ledger>[], final  List<Wallet> wallets = const <Wallet>[], final  List<Category> categories = const <Category>[], this.viewMode = LoansViewMode.byDebt, this.filter = LoansFilter.all, this.selectedContactId}): _contacts = contacts,_debts = debts,_ledgers = ledgers,_wallets = wallets,_categories = categories,super._();
  

/// Current lifecycle status for asynchronous operations.
@override@JsonKey() final  AppStatus status;
/// Most recent asynchronous operation executed by [LoansBloc].
@override final  LoansOperation? activeOperation;
/// Presentation error mapped from the most recent failed operation.
@override final  AppError? error;
/// Active counterparty contacts owned by the user.
 final  List<Contact> _contacts;
/// Active counterparty contacts owned by the user.
@override@JsonKey() List<Contact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

/// All tracked debts owned by the user with nested settlements.
 final  List<Debt> _debts;
/// All tracked debts owned by the user with nested settlements.
@override@JsonKey() List<Debt> get debts {
  if (_debts is EqualUnmodifiableListView) return _debts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_debts);
}

/// Ledgers owned by the user (used when recording wallet cash-flow transactions).
 final  List<Ledger> _ledgers;
/// Ledgers owned by the user (used when recording wallet cash-flow transactions).
@override@JsonKey() List<Ledger> get ledgers {
  if (_ledgers is EqualUnmodifiableListView) return _ledgers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ledgers);
}

/// Active wallets owned by the user.
 final  List<Wallet> _wallets;
/// Active wallets owned by the user.
@override@JsonKey() List<Wallet> get wallets {
  if (_wallets is EqualUnmodifiableListView) return _wallets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wallets);
}

/// Active categories across all ledgers (used when choosing an interest category).
 final  List<Category> _categories;
/// Active categories across all ledgers (used when choosing an interest category).
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// Active view mode switching between flat debt rows and contact grouping.
@override@JsonKey() final  LoansViewMode viewMode;
/// Active direction/status filter tab.
@override@JsonKey() final  LoansFilter filter;
/// Optional contact identifier filtering visible debts.
@override final  String? selectedContactId;

/// Create a copy of LoansState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoansStateCopyWith<_LoansState> get copyWith => __$LoansStateCopyWithImpl<_LoansState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoansState&&(identical(other.status, status) || other.status == status)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&const DeepCollectionEquality().equals(other._debts, _debts)&&const DeepCollectionEquality().equals(other._ledgers, _ledgers)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&const DeepCollectionEquality().equals(other._categories, _categories)&&(identical(other.viewMode, viewMode) || other.viewMode == viewMode)&&(identical(other.filter, filter) || other.filter == filter)&&(identical(other.selectedContactId, selectedContactId) || other.selectedContactId == selectedContactId));
}


@override
int get hashCode => Object.hash(runtimeType,status,activeOperation,error,const DeepCollectionEquality().hash(_contacts),const DeepCollectionEquality().hash(_debts),const DeepCollectionEquality().hash(_ledgers),const DeepCollectionEquality().hash(_wallets),const DeepCollectionEquality().hash(_categories),viewMode,filter,selectedContactId);

@override
String toString() {
  return 'LoansState(status: $status, activeOperation: $activeOperation, error: $error, contacts: $contacts, debts: $debts, ledgers: $ledgers, wallets: $wallets, categories: $categories, viewMode: $viewMode, filter: $filter, selectedContactId: $selectedContactId)';
}


}

/// @nodoc
abstract mixin class _$LoansStateCopyWith<$Res> implements $LoansStateCopyWith<$Res> {
  factory _$LoansStateCopyWith(_LoansState value, $Res Function(_LoansState) _then) = __$LoansStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, LoansOperation? activeOperation, AppError? error, List<Contact> contacts, List<Debt> debts, List<Ledger> ledgers, List<Wallet> wallets, List<Category> categories, LoansViewMode viewMode, LoansFilter filter, String? selectedContactId
});




}
/// @nodoc
class __$LoansStateCopyWithImpl<$Res>
    implements _$LoansStateCopyWith<$Res> {
  __$LoansStateCopyWithImpl(this._self, this._then);

  final _LoansState _self;
  final $Res Function(_LoansState) _then;

/// Create a copy of LoansState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? activeOperation = freezed,Object? error = freezed,Object? contacts = null,Object? debts = null,Object? ledgers = null,Object? wallets = null,Object? categories = null,Object? viewMode = null,Object? filter = null,Object? selectedContactId = freezed,}) {
  return _then(_LoansState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as LoansOperation?,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,debts: null == debts ? _self._debts : debts // ignore: cast_nullable_to_non_nullable
as List<Debt>,ledgers: null == ledgers ? _self._ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,wallets: null == wallets ? _self._wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,viewMode: null == viewMode ? _self.viewMode : viewMode // ignore: cast_nullable_to_non_nullable
as LoansViewMode,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LoansFilter,selectedContactId: freezed == selectedContactId ? _self.selectedContactId : selectedContactId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
