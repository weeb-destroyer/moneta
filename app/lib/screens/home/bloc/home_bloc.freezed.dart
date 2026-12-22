// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeEvent()';
}


}

/// @nodoc
class $HomeEventCopyWith<$Res>  {
$HomeEventCopyWith(HomeEvent _, $Res Function(HomeEvent) __);
}


/// Adds pattern-matching-related methods to [HomeEvent].
extension HomeEventPatterns on HomeEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _HomeStarted value)?  started,TResult Function( _HomeSectionSelected value)?  sectionSelected,TResult Function( _HomeSignOutRequested value)?  signOutRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeStarted() when started != null:
return started(_that);case _HomeSectionSelected() when sectionSelected != null:
return sectionSelected(_that);case _HomeSignOutRequested() when signOutRequested != null:
return signOutRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _HomeStarted value)  started,required TResult Function( _HomeSectionSelected value)  sectionSelected,required TResult Function( _HomeSignOutRequested value)  signOutRequested,}){
final _that = this;
switch (_that) {
case _HomeStarted():
return started(_that);case _HomeSectionSelected():
return sectionSelected(_that);case _HomeSignOutRequested():
return signOutRequested(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _HomeStarted value)?  started,TResult? Function( _HomeSectionSelected value)?  sectionSelected,TResult? Function( _HomeSignOutRequested value)?  signOutRequested,}){
final _that = this;
switch (_that) {
case _HomeStarted() when started != null:
return started(_that);case _HomeSectionSelected() when sectionSelected != null:
return sectionSelected(_that);case _HomeSignOutRequested() when signOutRequested != null:
return signOutRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function( HomeSection section)?  sectionSelected,TResult Function()?  signOutRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeStarted() when started != null:
return started();case _HomeSectionSelected() when sectionSelected != null:
return sectionSelected(_that.section);case _HomeSignOutRequested() when signOutRequested != null:
return signOutRequested();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function( HomeSection section)  sectionSelected,required TResult Function()  signOutRequested,}) {final _that = this;
switch (_that) {
case _HomeStarted():
return started();case _HomeSectionSelected():
return sectionSelected(_that.section);case _HomeSignOutRequested():
return signOutRequested();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function( HomeSection section)?  sectionSelected,TResult? Function()?  signOutRequested,}) {final _that = this;
switch (_that) {
case _HomeStarted() when started != null:
return started();case _HomeSectionSelected() when sectionSelected != null:
return sectionSelected(_that.section);case _HomeSignOutRequested() when signOutRequested != null:
return signOutRequested();case _:
  return null;

}
}

}

/// @nodoc


class _HomeStarted implements HomeEvent {
  const _HomeStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeEvent.started()';
}


}




/// @nodoc


class _HomeSectionSelected implements HomeEvent {
  const _HomeSectionSelected(this.section);
  

 final  HomeSection section;

/// Create a copy of HomeEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeSectionSelectedCopyWith<_HomeSectionSelected> get copyWith => __$HomeSectionSelectedCopyWithImpl<_HomeSectionSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeSectionSelected&&(identical(other.section, section) || other.section == section));
}


@override
int get hashCode => Object.hash(runtimeType,section);

@override
String toString() {
  return 'HomeEvent.sectionSelected(section: $section)';
}


}

/// @nodoc
abstract mixin class _$HomeSectionSelectedCopyWith<$Res> implements $HomeEventCopyWith<$Res> {
  factory _$HomeSectionSelectedCopyWith(_HomeSectionSelected value, $Res Function(_HomeSectionSelected) _then) = __$HomeSectionSelectedCopyWithImpl;
@useResult
$Res call({
 HomeSection section
});




}
/// @nodoc
class __$HomeSectionSelectedCopyWithImpl<$Res>
    implements _$HomeSectionSelectedCopyWith<$Res> {
  __$HomeSectionSelectedCopyWithImpl(this._self, this._then);

  final _HomeSectionSelected _self;
  final $Res Function(_HomeSectionSelected) _then;

/// Create a copy of HomeEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? section = null,}) {
  return _then(_HomeSectionSelected(
null == section ? _self.section : section // ignore: cast_nullable_to_non_nullable
as HomeSection,
  ));
}


}

/// @nodoc


class _HomeSignOutRequested implements HomeEvent {
  const _HomeSignOutRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeSignOutRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'HomeEvent.signOutRequested()';
}


}




/// @nodoc
mixin _$HomeState {

/// Status of the most recent asynchronous home operation.
 AppStatus get status;/// Presentation error emitted by the most recent failed operation.
 AppError? get error;/// Authenticated session details for the current user, when available.
 Session? get session;/// Currently selected sidebar navigation section.
 HomeSection get activeSection;/// Operation currently in flight.
 HomeOperation get operation;
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeStateCopyWith<HomeState> get copyWith => _$HomeStateCopyWithImpl<HomeState>(this as HomeState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.session, session) || other.session == session)&&(identical(other.activeSection, activeSection) || other.activeSection == activeSection)&&(identical(other.operation, operation) || other.operation == operation));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,session,activeSection,operation);

@override
String toString() {
  return 'HomeState(status: $status, error: $error, session: $session, activeSection: $activeSection, operation: $operation)';
}


}

/// @nodoc
abstract mixin class $HomeStateCopyWith<$Res>  {
  factory $HomeStateCopyWith(HomeState value, $Res Function(HomeState) _then) = _$HomeStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, AppError? error, Session? session, HomeSection activeSection, HomeOperation operation
});


$SessionCopyWith<$Res>? get session;

}
/// @nodoc
class _$HomeStateCopyWithImpl<$Res>
    implements $HomeStateCopyWith<$Res> {
  _$HomeStateCopyWithImpl(this._self, this._then);

  final HomeState _self;
  final $Res Function(HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? session = freezed,Object? activeSection = null,Object? operation = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,activeSection: null == activeSection ? _self.activeSection : activeSection // ignore: cast_nullable_to_non_nullable
as HomeSection,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as HomeOperation,
  ));
}
/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $SessionCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeState value)  $default,){
final _that = this;
switch (_that) {
case _HomeState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeState value)?  $default,){
final _that = this;
switch (_that) {
case _HomeState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  Session? session,  HomeSection activeSection,  HomeOperation operation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.status,_that.error,_that.session,_that.activeSection,_that.operation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  Session? session,  HomeSection activeSection,  HomeOperation operation)  $default,) {final _that = this;
switch (_that) {
case _HomeState():
return $default(_that.status,_that.error,_that.session,_that.activeSection,_that.operation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  AppError? error,  Session? session,  HomeSection activeSection,  HomeOperation operation)?  $default,) {final _that = this;
switch (_that) {
case _HomeState() when $default != null:
return $default(_that.status,_that.error,_that.session,_that.activeSection,_that.operation);case _:
  return null;

}
}

}

/// @nodoc


class _HomeState extends HomeState {
  const _HomeState({this.status = AppStatus.initial, this.error, this.session, this.activeSection = HomeSection.overview, this.operation = HomeOperation.none}): super._();
  

/// Status of the most recent asynchronous home operation.
@override@JsonKey() final  AppStatus status;
/// Presentation error emitted by the most recent failed operation.
@override final  AppError? error;
/// Authenticated session details for the current user, when available.
@override final  Session? session;
/// Currently selected sidebar navigation section.
@override@JsonKey() final  HomeSection activeSection;
/// Operation currently in flight.
@override@JsonKey() final  HomeOperation operation;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeStateCopyWith<_HomeState> get copyWith => __$HomeStateCopyWithImpl<_HomeState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.session, session) || other.session == session)&&(identical(other.activeSection, activeSection) || other.activeSection == activeSection)&&(identical(other.operation, operation) || other.operation == operation));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,session,activeSection,operation);

@override
String toString() {
  return 'HomeState(status: $status, error: $error, session: $session, activeSection: $activeSection, operation: $operation)';
}


}

/// @nodoc
abstract mixin class _$HomeStateCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$HomeStateCopyWith(_HomeState value, $Res Function(_HomeState) _then) = __$HomeStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, AppError? error, Session? session, HomeSection activeSection, HomeOperation operation
});


@override $SessionCopyWith<$Res>? get session;

}
/// @nodoc
class __$HomeStateCopyWithImpl<$Res>
    implements _$HomeStateCopyWith<$Res> {
  __$HomeStateCopyWithImpl(this._self, this._then);

  final _HomeState _self;
  final $Res Function(_HomeState) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? session = freezed,Object? activeSection = null,Object? operation = null,}) {
  return _then(_HomeState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,session: freezed == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as Session?,activeSection: null == activeSection ? _self.activeSection : activeSection // ignore: cast_nullable_to_non_nullable
as HomeSection,operation: null == operation ? _self.operation : operation // ignore: cast_nullable_to_non_nullable
as HomeOperation,
  ));
}

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionCopyWith<$Res>? get session {
    if (_self.session == null) {
    return null;
  }

  return $SessionCopyWith<$Res>(_self.session!, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

// dart format on
