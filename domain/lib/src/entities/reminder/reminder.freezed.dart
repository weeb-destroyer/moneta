// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Reminder {

/// Unique reminder identifier (UUID).
 String get id;/// Firebase Auth UID of the user who owns this reminder.
 String get ownerId;/// Short human-readable title describing the event (for example a subscription renewal).
 String get title;/// Scheduled date and time when the event occurs or should be reminded.
 DateTime get remindAt;/// Current completion lifecycle status (`pending` or `completed`).
 ReminderStatus get status;/// Timestamp when the reminder was created.
 DateTime get createdAt;/// Timestamp when the reminder was last updated.
 DateTime get updatedAt;/// Optional identifier of the linked expense transaction (deleted automatically if the transaction is deleted).
 String? get transactionId;/// Timestamp when the reminder was marked as completed, or `null` when pending.
 DateTime? get completedAt;/// Optional free-form user note.
 String? get note;/// Optional amount in minor units from the linked expense transaction.
 int? get transactionAmountMinor;/// Optional ISO 4217 currency code from the linked expense transaction.
 String? get transactionCurrencyCode;/// Optional category identifier from the linked expense transaction.
 String? get transactionCategoryId;/// Optional ledger identifier from the linked expense transaction.
 String? get transactionLedgerId;
/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderCopyWith<Reminder> get copyWith => _$ReminderCopyWithImpl<Reminder>(this as Reminder, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Reminder&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.remindAt, remindAt) || other.remindAt == remindAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.transactionAmountMinor, transactionAmountMinor) || other.transactionAmountMinor == transactionAmountMinor)&&(identical(other.transactionCurrencyCode, transactionCurrencyCode) || other.transactionCurrencyCode == transactionCurrencyCode)&&(identical(other.transactionCategoryId, transactionCategoryId) || other.transactionCategoryId == transactionCategoryId)&&(identical(other.transactionLedgerId, transactionLedgerId) || other.transactionLedgerId == transactionLedgerId));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,title,remindAt,status,createdAt,updatedAt,transactionId,completedAt,note,transactionAmountMinor,transactionCurrencyCode,transactionCategoryId,transactionLedgerId);

@override
String toString() {
  return 'Reminder(id: $id, ownerId: $ownerId, title: $title, remindAt: $remindAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, transactionId: $transactionId, completedAt: $completedAt, note: $note, transactionAmountMinor: $transactionAmountMinor, transactionCurrencyCode: $transactionCurrencyCode, transactionCategoryId: $transactionCategoryId, transactionLedgerId: $transactionLedgerId)';
}


}

/// @nodoc
abstract mixin class $ReminderCopyWith<$Res>  {
  factory $ReminderCopyWith(Reminder value, $Res Function(Reminder) _then) = _$ReminderCopyWithImpl;
@useResult
$Res call({
 String id, String ownerId, String title, DateTime remindAt, ReminderStatus status, DateTime createdAt, DateTime updatedAt, String? transactionId, DateTime? completedAt, String? note, int? transactionAmountMinor, String? transactionCurrencyCode, String? transactionCategoryId, String? transactionLedgerId
});




}
/// @nodoc
class _$ReminderCopyWithImpl<$Res>
    implements $ReminderCopyWith<$Res> {
  _$ReminderCopyWithImpl(this._self, this._then);

  final Reminder _self;
  final $Res Function(Reminder) _then;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ownerId = null,Object? title = null,Object? remindAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? transactionId = freezed,Object? completedAt = freezed,Object? note = freezed,Object? transactionAmountMinor = freezed,Object? transactionCurrencyCode = freezed,Object? transactionCategoryId = freezed,Object? transactionLedgerId = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,remindAt: null == remindAt ? _self.remindAt : remindAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReminderStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,transactionAmountMinor: freezed == transactionAmountMinor ? _self.transactionAmountMinor : transactionAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,transactionCurrencyCode: freezed == transactionCurrencyCode ? _self.transactionCurrencyCode : transactionCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,transactionCategoryId: freezed == transactionCategoryId ? _self.transactionCategoryId : transactionCategoryId // ignore: cast_nullable_to_non_nullable
as String?,transactionLedgerId: freezed == transactionLedgerId ? _self.transactionLedgerId : transactionLedgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Reminder].
extension ReminderPatterns on Reminder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Reminder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Reminder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Reminder value)  $default,){
final _that = this;
switch (_that) {
case _Reminder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Reminder value)?  $default,){
final _that = this;
switch (_that) {
case _Reminder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ownerId,  String title,  DateTime remindAt,  ReminderStatus status,  DateTime createdAt,  DateTime updatedAt,  String? transactionId,  DateTime? completedAt,  String? note,  int? transactionAmountMinor,  String? transactionCurrencyCode,  String? transactionCategoryId,  String? transactionLedgerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Reminder() when $default != null:
return $default(_that.id,_that.ownerId,_that.title,_that.remindAt,_that.status,_that.createdAt,_that.updatedAt,_that.transactionId,_that.completedAt,_that.note,_that.transactionAmountMinor,_that.transactionCurrencyCode,_that.transactionCategoryId,_that.transactionLedgerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ownerId,  String title,  DateTime remindAt,  ReminderStatus status,  DateTime createdAt,  DateTime updatedAt,  String? transactionId,  DateTime? completedAt,  String? note,  int? transactionAmountMinor,  String? transactionCurrencyCode,  String? transactionCategoryId,  String? transactionLedgerId)  $default,) {final _that = this;
switch (_that) {
case _Reminder():
return $default(_that.id,_that.ownerId,_that.title,_that.remindAt,_that.status,_that.createdAt,_that.updatedAt,_that.transactionId,_that.completedAt,_that.note,_that.transactionAmountMinor,_that.transactionCurrencyCode,_that.transactionCategoryId,_that.transactionLedgerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ownerId,  String title,  DateTime remindAt,  ReminderStatus status,  DateTime createdAt,  DateTime updatedAt,  String? transactionId,  DateTime? completedAt,  String? note,  int? transactionAmountMinor,  String? transactionCurrencyCode,  String? transactionCategoryId,  String? transactionLedgerId)?  $default,) {final _that = this;
switch (_that) {
case _Reminder() when $default != null:
return $default(_that.id,_that.ownerId,_that.title,_that.remindAt,_that.status,_that.createdAt,_that.updatedAt,_that.transactionId,_that.completedAt,_that.note,_that.transactionAmountMinor,_that.transactionCurrencyCode,_that.transactionCategoryId,_that.transactionLedgerId);case _:
  return null;

}
}

}

/// @nodoc


class _Reminder implements Reminder {
  const _Reminder({required this.id, required this.ownerId, required this.title, required this.remindAt, required this.status, required this.createdAt, required this.updatedAt, this.transactionId, this.completedAt, this.note, this.transactionAmountMinor, this.transactionCurrencyCode, this.transactionCategoryId, this.transactionLedgerId});
  

/// Unique reminder identifier (UUID).
@override final  String id;
/// Firebase Auth UID of the user who owns this reminder.
@override final  String ownerId;
/// Short human-readable title describing the event (for example a subscription renewal).
@override final  String title;
/// Scheduled date and time when the event occurs or should be reminded.
@override final  DateTime remindAt;
/// Current completion lifecycle status (`pending` or `completed`).
@override final  ReminderStatus status;
/// Timestamp when the reminder was created.
@override final  DateTime createdAt;
/// Timestamp when the reminder was last updated.
@override final  DateTime updatedAt;
/// Optional identifier of the linked expense transaction (deleted automatically if the transaction is deleted).
@override final  String? transactionId;
/// Timestamp when the reminder was marked as completed, or `null` when pending.
@override final  DateTime? completedAt;
/// Optional free-form user note.
@override final  String? note;
/// Optional amount in minor units from the linked expense transaction.
@override final  int? transactionAmountMinor;
/// Optional ISO 4217 currency code from the linked expense transaction.
@override final  String? transactionCurrencyCode;
/// Optional category identifier from the linked expense transaction.
@override final  String? transactionCategoryId;
/// Optional ledger identifier from the linked expense transaction.
@override final  String? transactionLedgerId;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderCopyWith<_Reminder> get copyWith => __$ReminderCopyWithImpl<_Reminder>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Reminder&&(identical(other.id, id) || other.id == id)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.remindAt, remindAt) || other.remindAt == remindAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.note, note) || other.note == note)&&(identical(other.transactionAmountMinor, transactionAmountMinor) || other.transactionAmountMinor == transactionAmountMinor)&&(identical(other.transactionCurrencyCode, transactionCurrencyCode) || other.transactionCurrencyCode == transactionCurrencyCode)&&(identical(other.transactionCategoryId, transactionCategoryId) || other.transactionCategoryId == transactionCategoryId)&&(identical(other.transactionLedgerId, transactionLedgerId) || other.transactionLedgerId == transactionLedgerId));
}


@override
int get hashCode => Object.hash(runtimeType,id,ownerId,title,remindAt,status,createdAt,updatedAt,transactionId,completedAt,note,transactionAmountMinor,transactionCurrencyCode,transactionCategoryId,transactionLedgerId);

@override
String toString() {
  return 'Reminder(id: $id, ownerId: $ownerId, title: $title, remindAt: $remindAt, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, transactionId: $transactionId, completedAt: $completedAt, note: $note, transactionAmountMinor: $transactionAmountMinor, transactionCurrencyCode: $transactionCurrencyCode, transactionCategoryId: $transactionCategoryId, transactionLedgerId: $transactionLedgerId)';
}


}

/// @nodoc
abstract mixin class _$ReminderCopyWith<$Res> implements $ReminderCopyWith<$Res> {
  factory _$ReminderCopyWith(_Reminder value, $Res Function(_Reminder) _then) = __$ReminderCopyWithImpl;
@override @useResult
$Res call({
 String id, String ownerId, String title, DateTime remindAt, ReminderStatus status, DateTime createdAt, DateTime updatedAt, String? transactionId, DateTime? completedAt, String? note, int? transactionAmountMinor, String? transactionCurrencyCode, String? transactionCategoryId, String? transactionLedgerId
});




}
/// @nodoc
class __$ReminderCopyWithImpl<$Res>
    implements _$ReminderCopyWith<$Res> {
  __$ReminderCopyWithImpl(this._self, this._then);

  final _Reminder _self;
  final $Res Function(_Reminder) _then;

/// Create a copy of Reminder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ownerId = null,Object? title = null,Object? remindAt = null,Object? status = null,Object? createdAt = null,Object? updatedAt = null,Object? transactionId = freezed,Object? completedAt = freezed,Object? note = freezed,Object? transactionAmountMinor = freezed,Object? transactionCurrencyCode = freezed,Object? transactionCategoryId = freezed,Object? transactionLedgerId = freezed,}) {
  return _then(_Reminder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,remindAt: null == remindAt ? _self.remindAt : remindAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReminderStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,transactionId: freezed == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,transactionAmountMinor: freezed == transactionAmountMinor ? _self.transactionAmountMinor : transactionAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,transactionCurrencyCode: freezed == transactionCurrencyCode ? _self.transactionCurrencyCode : transactionCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,transactionCategoryId: freezed == transactionCategoryId ? _self.transactionCategoryId : transactionCategoryId // ignore: cast_nullable_to_non_nullable
as String?,transactionLedgerId: freezed == transactionLedgerId ? _self.transactionLedgerId : transactionLedgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
