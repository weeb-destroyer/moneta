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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _WorkspaceSettingsStarted value)?  started,TResult Function( _WorkspaceSettingsRetryRequested value)?  retryRequested,TResult Function( _WorkspaceSettingsCategoryFilterChanged value)?  categoryFilterChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started(_that);case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested(_that);case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _WorkspaceSettingsStarted value)  started,required TResult Function( _WorkspaceSettingsRetryRequested value)  retryRequested,required TResult Function( _WorkspaceSettingsCategoryFilterChanged value)  categoryFilterChanged,}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted():
return started(_that);case _WorkspaceSettingsRetryRequested():
return retryRequested(_that);case _WorkspaceSettingsCategoryFilterChanged():
return categoryFilterChanged(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _WorkspaceSettingsStarted value)?  started,TResult? Function( _WorkspaceSettingsRetryRequested value)?  retryRequested,TResult? Function( _WorkspaceSettingsCategoryFilterChanged value)?  categoryFilterChanged,}){
final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started(_that);case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested(_that);case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  retryRequested,TResult Function( CategoryFilter filter)?  categoryFilterChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started();case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested();case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that.filter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  retryRequested,required TResult Function( CategoryFilter filter)  categoryFilterChanged,}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted():
return started();case _WorkspaceSettingsRetryRequested():
return retryRequested();case _WorkspaceSettingsCategoryFilterChanged():
return categoryFilterChanged(_that.filter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  retryRequested,TResult? Function( CategoryFilter filter)?  categoryFilterChanged,}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsStarted() when started != null:
return started();case _WorkspaceSettingsRetryRequested() when retryRequested != null:
return retryRequested();case _WorkspaceSettingsCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that.filter);case _:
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
mixin _$WorkspaceSettingsState {

/// Status of the most recent asynchronous load operation.
 AppStatus get status;/// Presentation error emitted by the most recent failed load.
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkspaceSettingsState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.ledgers, ledgers)&&(identical(other.selectedLedgerId, selectedLedgerId) || other.selectedLedgerId == selectedLedgerId)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.wallets, wallets)&&(identical(other.categoryFilter, categoryFilter) || other.categoryFilter == categoryFilter));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,const DeepCollectionEquality().hash(ledgers),selectedLedgerId,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(wallets),categoryFilter);

@override
String toString() {
  return 'WorkspaceSettingsState(status: $status, error: $error, ledgers: $ledgers, selectedLedgerId: $selectedLedgerId, categories: $categories, wallets: $wallets, categoryFilter: $categoryFilter)';
}


}

/// @nodoc
abstract mixin class $WorkspaceSettingsStateCopyWith<$Res>  {
  factory $WorkspaceSettingsStateCopyWith(WorkspaceSettingsState value, $Res Function(WorkspaceSettingsState) _then) = _$WorkspaceSettingsStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, AppError? error, List<Ledger> ledgers, String? selectedLedgerId, List<Category> categories, List<Wallet> wallets, CategoryFilter categoryFilter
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
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? ledgers = null,Object? selectedLedgerId = freezed,Object? categories = null,Object? wallets = null,Object? categoryFilter = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  List<Ledger> ledgers,  String? selectedLedgerId,  List<Category> categories,  List<Wallet> wallets,  CategoryFilter categoryFilter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkspaceSettingsState() when $default != null:
return $default(_that.status,_that.error,_that.ledgers,_that.selectedLedgerId,_that.categories,_that.wallets,_that.categoryFilter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  List<Ledger> ledgers,  String? selectedLedgerId,  List<Category> categories,  List<Wallet> wallets,  CategoryFilter categoryFilter)  $default,) {final _that = this;
switch (_that) {
case _WorkspaceSettingsState():
return $default(_that.status,_that.error,_that.ledgers,_that.selectedLedgerId,_that.categories,_that.wallets,_that.categoryFilter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  AppError? error,  List<Ledger> ledgers,  String? selectedLedgerId,  List<Category> categories,  List<Wallet> wallets,  CategoryFilter categoryFilter)?  $default,) {final _that = this;
switch (_that) {
case _WorkspaceSettingsState() when $default != null:
return $default(_that.status,_that.error,_that.ledgers,_that.selectedLedgerId,_that.categories,_that.wallets,_that.categoryFilter);case _:
  return null;

}
}

}

/// @nodoc


class _WorkspaceSettingsState extends WorkspaceSettingsState {
  const _WorkspaceSettingsState({this.status = AppStatus.initial, this.error, final  List<Ledger> ledgers = const <Ledger>[], this.selectedLedgerId, final  List<Category> categories = const <Category>[], final  List<Wallet> wallets = const <Wallet>[], this.categoryFilter = CategoryFilter.all}): _ledgers = ledgers,_categories = categories,_wallets = wallets,super._();
  

/// Status of the most recent asynchronous load operation.
@override@JsonKey() final  AppStatus status;
/// Presentation error emitted by the most recent failed load.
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkspaceSettingsState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other._ledgers, _ledgers)&&(identical(other.selectedLedgerId, selectedLedgerId) || other.selectedLedgerId == selectedLedgerId)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&(identical(other.categoryFilter, categoryFilter) || other.categoryFilter == categoryFilter));
}


@override
int get hashCode => Object.hash(runtimeType,status,error,const DeepCollectionEquality().hash(_ledgers),selectedLedgerId,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_wallets),categoryFilter);

@override
String toString() {
  return 'WorkspaceSettingsState(status: $status, error: $error, ledgers: $ledgers, selectedLedgerId: $selectedLedgerId, categories: $categories, wallets: $wallets, categoryFilter: $categoryFilter)';
}


}

/// @nodoc
abstract mixin class _$WorkspaceSettingsStateCopyWith<$Res> implements $WorkspaceSettingsStateCopyWith<$Res> {
  factory _$WorkspaceSettingsStateCopyWith(_WorkspaceSettingsState value, $Res Function(_WorkspaceSettingsState) _then) = __$WorkspaceSettingsStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, AppError? error, List<Ledger> ledgers, String? selectedLedgerId, List<Category> categories, List<Wallet> wallets, CategoryFilter categoryFilter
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
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? ledgers = null,Object? selectedLedgerId = freezed,Object? categories = null,Object? wallets = null,Object? categoryFilter = null,}) {
  return _then(_WorkspaceSettingsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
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
