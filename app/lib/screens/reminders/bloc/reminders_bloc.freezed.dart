// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminders_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RemindersEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemindersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RemindersEvent()';
}


}

/// @nodoc
class $RemindersEventCopyWith<$Res>  {
$RemindersEventCopyWith(RemindersEvent _, $Res Function(RemindersEvent) __);
}


/// Adds pattern-matching-related methods to [RemindersEvent].
extension RemindersEventPatterns on RemindersEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _RemindersStarted value)?  started,TResult Function( _RemindersRefreshed value)?  refreshed,TResult Function( _RemindersRetryRequested value)?  retryRequested,TResult Function( _RemindersFilterChanged value)?  filterChanged,TResult Function( _RemindersReminderCreated value)?  reminderCreated,TResult Function( _RemindersReminderUpdated value)?  reminderUpdated,TResult Function( _RemindersReminderStatusToggled value)?  reminderStatusToggled,TResult Function( _RemindersReminderDeleted value)?  reminderDeleted,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemindersStarted() when started != null:
return started(_that);case _RemindersRefreshed() when refreshed != null:
return refreshed(_that);case _RemindersRetryRequested() when retryRequested != null:
return retryRequested(_that);case _RemindersFilterChanged() when filterChanged != null:
return filterChanged(_that);case _RemindersReminderCreated() when reminderCreated != null:
return reminderCreated(_that);case _RemindersReminderUpdated() when reminderUpdated != null:
return reminderUpdated(_that);case _RemindersReminderStatusToggled() when reminderStatusToggled != null:
return reminderStatusToggled(_that);case _RemindersReminderDeleted() when reminderDeleted != null:
return reminderDeleted(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _RemindersStarted value)  started,required TResult Function( _RemindersRefreshed value)  refreshed,required TResult Function( _RemindersRetryRequested value)  retryRequested,required TResult Function( _RemindersFilterChanged value)  filterChanged,required TResult Function( _RemindersReminderCreated value)  reminderCreated,required TResult Function( _RemindersReminderUpdated value)  reminderUpdated,required TResult Function( _RemindersReminderStatusToggled value)  reminderStatusToggled,required TResult Function( _RemindersReminderDeleted value)  reminderDeleted,}){
final _that = this;
switch (_that) {
case _RemindersStarted():
return started(_that);case _RemindersRefreshed():
return refreshed(_that);case _RemindersRetryRequested():
return retryRequested(_that);case _RemindersFilterChanged():
return filterChanged(_that);case _RemindersReminderCreated():
return reminderCreated(_that);case _RemindersReminderUpdated():
return reminderUpdated(_that);case _RemindersReminderStatusToggled():
return reminderStatusToggled(_that);case _RemindersReminderDeleted():
return reminderDeleted(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _RemindersStarted value)?  started,TResult? Function( _RemindersRefreshed value)?  refreshed,TResult? Function( _RemindersRetryRequested value)?  retryRequested,TResult? Function( _RemindersFilterChanged value)?  filterChanged,TResult? Function( _RemindersReminderCreated value)?  reminderCreated,TResult? Function( _RemindersReminderUpdated value)?  reminderUpdated,TResult? Function( _RemindersReminderStatusToggled value)?  reminderStatusToggled,TResult? Function( _RemindersReminderDeleted value)?  reminderDeleted,}){
final _that = this;
switch (_that) {
case _RemindersStarted() when started != null:
return started(_that);case _RemindersRefreshed() when refreshed != null:
return refreshed(_that);case _RemindersRetryRequested() when retryRequested != null:
return retryRequested(_that);case _RemindersFilterChanged() when filterChanged != null:
return filterChanged(_that);case _RemindersReminderCreated() when reminderCreated != null:
return reminderCreated(_that);case _RemindersReminderUpdated() when reminderUpdated != null:
return reminderUpdated(_that);case _RemindersReminderStatusToggled() when reminderStatusToggled != null:
return reminderStatusToggled(_that);case _RemindersReminderDeleted() when reminderDeleted != null:
return reminderDeleted(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function()?  retryRequested,TResult Function( RemindersFilter filter)?  filterChanged,TResult Function( String title,  DateTime remindAt,  String? note)?  reminderCreated,TResult Function( String id,  String title,  DateTime remindAt,  String? note)?  reminderUpdated,TResult Function( String id,  ReminderStatus status)?  reminderStatusToggled,TResult Function( String id)?  reminderDeleted,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemindersStarted() when started != null:
return started();case _RemindersRefreshed() when refreshed != null:
return refreshed();case _RemindersRetryRequested() when retryRequested != null:
return retryRequested();case _RemindersFilterChanged() when filterChanged != null:
return filterChanged(_that.filter);case _RemindersReminderCreated() when reminderCreated != null:
return reminderCreated(_that.title,_that.remindAt,_that.note);case _RemindersReminderUpdated() when reminderUpdated != null:
return reminderUpdated(_that.id,_that.title,_that.remindAt,_that.note);case _RemindersReminderStatusToggled() when reminderStatusToggled != null:
return reminderStatusToggled(_that.id,_that.status);case _RemindersReminderDeleted() when reminderDeleted != null:
return reminderDeleted(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function()  retryRequested,required TResult Function( RemindersFilter filter)  filterChanged,required TResult Function( String title,  DateTime remindAt,  String? note)  reminderCreated,required TResult Function( String id,  String title,  DateTime remindAt,  String? note)  reminderUpdated,required TResult Function( String id,  ReminderStatus status)  reminderStatusToggled,required TResult Function( String id)  reminderDeleted,}) {final _that = this;
switch (_that) {
case _RemindersStarted():
return started();case _RemindersRefreshed():
return refreshed();case _RemindersRetryRequested():
return retryRequested();case _RemindersFilterChanged():
return filterChanged(_that.filter);case _RemindersReminderCreated():
return reminderCreated(_that.title,_that.remindAt,_that.note);case _RemindersReminderUpdated():
return reminderUpdated(_that.id,_that.title,_that.remindAt,_that.note);case _RemindersReminderStatusToggled():
return reminderStatusToggled(_that.id,_that.status);case _RemindersReminderDeleted():
return reminderDeleted(_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function()?  retryRequested,TResult? Function( RemindersFilter filter)?  filterChanged,TResult? Function( String title,  DateTime remindAt,  String? note)?  reminderCreated,TResult? Function( String id,  String title,  DateTime remindAt,  String? note)?  reminderUpdated,TResult? Function( String id,  ReminderStatus status)?  reminderStatusToggled,TResult? Function( String id)?  reminderDeleted,}) {final _that = this;
switch (_that) {
case _RemindersStarted() when started != null:
return started();case _RemindersRefreshed() when refreshed != null:
return refreshed();case _RemindersRetryRequested() when retryRequested != null:
return retryRequested();case _RemindersFilterChanged() when filterChanged != null:
return filterChanged(_that.filter);case _RemindersReminderCreated() when reminderCreated != null:
return reminderCreated(_that.title,_that.remindAt,_that.note);case _RemindersReminderUpdated() when reminderUpdated != null:
return reminderUpdated(_that.id,_that.title,_that.remindAt,_that.note);case _RemindersReminderStatusToggled() when reminderStatusToggled != null:
return reminderStatusToggled(_that.id,_that.status);case _RemindersReminderDeleted() when reminderDeleted != null:
return reminderDeleted(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _RemindersStarted implements RemindersEvent {
  const _RemindersStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RemindersEvent.started()';
}


}




/// @nodoc


class _RemindersRefreshed implements RemindersEvent {
  const _RemindersRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RemindersEvent.refreshed()';
}


}




/// @nodoc


class _RemindersRetryRequested implements RemindersEvent {
  const _RemindersRetryRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersRetryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RemindersEvent.retryRequested()';
}


}




/// @nodoc


class _RemindersFilterChanged implements RemindersEvent {
  const _RemindersFilterChanged(this.filter);
  

 final  RemindersFilter filter;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemindersFilterChangedCopyWith<_RemindersFilterChanged> get copyWith => __$RemindersFilterChangedCopyWithImpl<_RemindersFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersFilterChanged&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,filter);

@override
String toString() {
  return 'RemindersEvent.filterChanged(filter: $filter)';
}


}

/// @nodoc
abstract mixin class _$RemindersFilterChangedCopyWith<$Res> implements $RemindersEventCopyWith<$Res> {
  factory _$RemindersFilterChangedCopyWith(_RemindersFilterChanged value, $Res Function(_RemindersFilterChanged) _then) = __$RemindersFilterChangedCopyWithImpl;
@useResult
$Res call({
 RemindersFilter filter
});




}
/// @nodoc
class __$RemindersFilterChangedCopyWithImpl<$Res>
    implements _$RemindersFilterChangedCopyWith<$Res> {
  __$RemindersFilterChangedCopyWithImpl(this._self, this._then);

  final _RemindersFilterChanged _self;
  final $Res Function(_RemindersFilterChanged) _then;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? filter = null,}) {
  return _then(_RemindersFilterChanged(
null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as RemindersFilter,
  ));
}


}

/// @nodoc


class _RemindersReminderCreated implements RemindersEvent {
  const _RemindersReminderCreated({required this.title, required this.remindAt, this.note});
  

 final  String title;
 final  DateTime remindAt;
 final  String? note;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemindersReminderCreatedCopyWith<_RemindersReminderCreated> get copyWith => __$RemindersReminderCreatedCopyWithImpl<_RemindersReminderCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersReminderCreated&&(identical(other.title, title) || other.title == title)&&(identical(other.remindAt, remindAt) || other.remindAt == remindAt)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,title,remindAt,note);

@override
String toString() {
  return 'RemindersEvent.reminderCreated(title: $title, remindAt: $remindAt, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RemindersReminderCreatedCopyWith<$Res> implements $RemindersEventCopyWith<$Res> {
  factory _$RemindersReminderCreatedCopyWith(_RemindersReminderCreated value, $Res Function(_RemindersReminderCreated) _then) = __$RemindersReminderCreatedCopyWithImpl;
@useResult
$Res call({
 String title, DateTime remindAt, String? note
});




}
/// @nodoc
class __$RemindersReminderCreatedCopyWithImpl<$Res>
    implements _$RemindersReminderCreatedCopyWith<$Res> {
  __$RemindersReminderCreatedCopyWithImpl(this._self, this._then);

  final _RemindersReminderCreated _self;
  final $Res Function(_RemindersReminderCreated) _then;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? title = null,Object? remindAt = null,Object? note = freezed,}) {
  return _then(_RemindersReminderCreated(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,remindAt: null == remindAt ? _self.remindAt : remindAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _RemindersReminderUpdated implements RemindersEvent {
  const _RemindersReminderUpdated({required this.id, required this.title, required this.remindAt, this.note});
  

 final  String id;
 final  String title;
 final  DateTime remindAt;
 final  String? note;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemindersReminderUpdatedCopyWith<_RemindersReminderUpdated> get copyWith => __$RemindersReminderUpdatedCopyWithImpl<_RemindersReminderUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersReminderUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.remindAt, remindAt) || other.remindAt == remindAt)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,id,title,remindAt,note);

@override
String toString() {
  return 'RemindersEvent.reminderUpdated(id: $id, title: $title, remindAt: $remindAt, note: $note)';
}


}

/// @nodoc
abstract mixin class _$RemindersReminderUpdatedCopyWith<$Res> implements $RemindersEventCopyWith<$Res> {
  factory _$RemindersReminderUpdatedCopyWith(_RemindersReminderUpdated value, $Res Function(_RemindersReminderUpdated) _then) = __$RemindersReminderUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, String title, DateTime remindAt, String? note
});




}
/// @nodoc
class __$RemindersReminderUpdatedCopyWithImpl<$Res>
    implements _$RemindersReminderUpdatedCopyWith<$Res> {
  __$RemindersReminderUpdatedCopyWithImpl(this._self, this._then);

  final _RemindersReminderUpdated _self;
  final $Res Function(_RemindersReminderUpdated) _then;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? remindAt = null,Object? note = freezed,}) {
  return _then(_RemindersReminderUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,remindAt: null == remindAt ? _self.remindAt : remindAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _RemindersReminderStatusToggled implements RemindersEvent {
  const _RemindersReminderStatusToggled({required this.id, required this.status});
  

 final  String id;
 final  ReminderStatus status;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemindersReminderStatusToggledCopyWith<_RemindersReminderStatusToggled> get copyWith => __$RemindersReminderStatusToggledCopyWithImpl<_RemindersReminderStatusToggled>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersReminderStatusToggled&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,status);

@override
String toString() {
  return 'RemindersEvent.reminderStatusToggled(id: $id, status: $status)';
}


}

/// @nodoc
abstract mixin class _$RemindersReminderStatusToggledCopyWith<$Res> implements $RemindersEventCopyWith<$Res> {
  factory _$RemindersReminderStatusToggledCopyWith(_RemindersReminderStatusToggled value, $Res Function(_RemindersReminderStatusToggled) _then) = __$RemindersReminderStatusToggledCopyWithImpl;
@useResult
$Res call({
 String id, ReminderStatus status
});




}
/// @nodoc
class __$RemindersReminderStatusToggledCopyWithImpl<$Res>
    implements _$RemindersReminderStatusToggledCopyWith<$Res> {
  __$RemindersReminderStatusToggledCopyWithImpl(this._self, this._then);

  final _RemindersReminderStatusToggled _self;
  final $Res Function(_RemindersReminderStatusToggled) _then;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,}) {
  return _then(_RemindersReminderStatusToggled(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ReminderStatus,
  ));
}


}

/// @nodoc


class _RemindersReminderDeleted implements RemindersEvent {
  const _RemindersReminderDeleted(this.id);
  

 final  String id;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemindersReminderDeletedCopyWith<_RemindersReminderDeleted> get copyWith => __$RemindersReminderDeletedCopyWithImpl<_RemindersReminderDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersReminderDeleted&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'RemindersEvent.reminderDeleted(id: $id)';
}


}

/// @nodoc
abstract mixin class _$RemindersReminderDeletedCopyWith<$Res> implements $RemindersEventCopyWith<$Res> {
  factory _$RemindersReminderDeletedCopyWith(_RemindersReminderDeleted value, $Res Function(_RemindersReminderDeleted) _then) = __$RemindersReminderDeletedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class __$RemindersReminderDeletedCopyWithImpl<$Res>
    implements _$RemindersReminderDeletedCopyWith<$Res> {
  __$RemindersReminderDeletedCopyWithImpl(this._self, this._then);

  final _RemindersReminderDeleted _self;
  final $Res Function(_RemindersReminderDeleted) _then;

/// Create a copy of RemindersEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_RemindersReminderDeleted(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RemindersState {

/// Status of the most recent asynchronous operation.
 AppStatus get status;/// Presentation error emitted by the most recent failed operation.
 AppError? get error;/// Operation currently executing or most recently attempted.
 RemindersOperation? get activeOperation;/// All reminders owned by the signed-in user.
 List<Reminder> get reminders;/// Active status filter tab.
 RemindersFilter get filter;
/// Create a copy of RemindersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RemindersStateCopyWith<RemindersState> get copyWith => _$RemindersStateCopyWithImpl<RemindersState>(this as RemindersState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RemindersState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&const DeepCollectionEquality().equals(other.reminders, reminders)&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,activeOperation,const DeepCollectionEquality().hash(reminders),filter);

@override
String toString() {
  return 'RemindersState(status: $status, error: $error, activeOperation: $activeOperation, reminders: $reminders, filter: $filter)';
}


}

/// @nodoc
abstract mixin class $RemindersStateCopyWith<$Res>  {
  factory $RemindersStateCopyWith(RemindersState value, $Res Function(RemindersState) _then) = _$RemindersStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, AppError? error, RemindersOperation? activeOperation, List<Reminder> reminders, RemindersFilter filter
});




}
/// @nodoc
class _$RemindersStateCopyWithImpl<$Res>
    implements $RemindersStateCopyWith<$Res> {
  _$RemindersStateCopyWithImpl(this._self, this._then);

  final RemindersState _self;
  final $Res Function(RemindersState) _then;

/// Create a copy of RemindersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? activeOperation = freezed,Object? reminders = null,Object? filter = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as RemindersOperation?,reminders: null == reminders ? _self.reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<Reminder>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as RemindersFilter,
  ));
}

}


/// Adds pattern-matching-related methods to [RemindersState].
extension RemindersStatePatterns on RemindersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RemindersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RemindersState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RemindersState value)  $default,){
final _that = this;
switch (_that) {
case _RemindersState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RemindersState value)?  $default,){
final _that = this;
switch (_that) {
case _RemindersState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  RemindersOperation? activeOperation,  List<Reminder> reminders,  RemindersFilter filter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RemindersState() when $default != null:
return $default(_that.status,_that.error,_that.activeOperation,_that.reminders,_that.filter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  RemindersOperation? activeOperation,  List<Reminder> reminders,  RemindersFilter filter)  $default,) {final _that = this;
switch (_that) {
case _RemindersState():
return $default(_that.status,_that.error,_that.activeOperation,_that.reminders,_that.filter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  AppError? error,  RemindersOperation? activeOperation,  List<Reminder> reminders,  RemindersFilter filter)?  $default,) {final _that = this;
switch (_that) {
case _RemindersState() when $default != null:
return $default(_that.status,_that.error,_that.activeOperation,_that.reminders,_that.filter);case _:
  return null;

}
}

}

/// @nodoc


class _RemindersState extends RemindersState {
  const _RemindersState({this.status = AppStatus.initial, this.error, this.activeOperation, final  List<Reminder> reminders = const <Reminder>[], this.filter = RemindersFilter.pending}): _reminders = reminders,super._();
  

/// Status of the most recent asynchronous operation.
@override@JsonKey() final  AppStatus status;
/// Presentation error emitted by the most recent failed operation.
@override final  AppError? error;
/// Operation currently executing or most recently attempted.
@override final  RemindersOperation? activeOperation;
/// All reminders owned by the signed-in user.
 final  List<Reminder> _reminders;
/// All reminders owned by the signed-in user.
@override@JsonKey() List<Reminder> get reminders {
  if (_reminders is EqualUnmodifiableListView) return _reminders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminders);
}

/// Active status filter tab.
@override@JsonKey() final  RemindersFilter filter;

/// Create a copy of RemindersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RemindersStateCopyWith<_RemindersState> get copyWith => __$RemindersStateCopyWithImpl<_RemindersState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RemindersState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&const DeepCollectionEquality().equals(other._reminders, _reminders)&&(identical(other.filter, filter) || other.filter == filter));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,activeOperation,const DeepCollectionEquality().hash(_reminders),filter);

@override
String toString() {
  return 'RemindersState(status: $status, error: $error, activeOperation: $activeOperation, reminders: $reminders, filter: $filter)';
}


}

/// @nodoc
abstract mixin class _$RemindersStateCopyWith<$Res> implements $RemindersStateCopyWith<$Res> {
  factory _$RemindersStateCopyWith(_RemindersState value, $Res Function(_RemindersState) _then) = __$RemindersStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, AppError? error, RemindersOperation? activeOperation, List<Reminder> reminders, RemindersFilter filter
});




}
/// @nodoc
class __$RemindersStateCopyWithImpl<$Res>
    implements _$RemindersStateCopyWith<$Res> {
  __$RemindersStateCopyWithImpl(this._self, this._then);

  final _RemindersState _self;
  final $Res Function(_RemindersState) _then;

/// Create a copy of RemindersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? activeOperation = freezed,Object? reminders = null,Object? filter = null,}) {
  return _then(_RemindersState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as RemindersOperation?,reminders: null == reminders ? _self._reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<Reminder>,filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as RemindersFilter,
  ));
}


}

// dart format on
