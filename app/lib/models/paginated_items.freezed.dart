// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paginated_items.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaginatedItems<T> {

/// Items loaded so far in server order.
 List<T> get items;/// Total matching item count reported by the server.
 int get totalCount;/// Zero-based page number used by the next append request.
 int get nextPage;
/// Create a copy of PaginatedItems
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginatedItemsCopyWith<T, PaginatedItems<T>> get copyWith => _$PaginatedItemsCopyWithImpl<T, PaginatedItems<T>>(this as PaginatedItems<T>, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginatedItems<T>&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),totalCount,nextPage);

@override
String toString() {
  return 'PaginatedItems<$T>(items: $items, totalCount: $totalCount, nextPage: $nextPage)';
}


}

/// @nodoc
abstract mixin class $PaginatedItemsCopyWith<T,$Res>  {
  factory $PaginatedItemsCopyWith(PaginatedItems<T> value, $Res Function(PaginatedItems<T>) _then) = _$PaginatedItemsCopyWithImpl;
@useResult
$Res call({
 List<T> items, int totalCount, int nextPage
});




}
/// @nodoc
class _$PaginatedItemsCopyWithImpl<T,$Res>
    implements $PaginatedItemsCopyWith<T, $Res> {
  _$PaginatedItemsCopyWithImpl(this._self, this._then);

  final PaginatedItems<T> _self;
  final $Res Function(PaginatedItems<T>) _then;

/// Create a copy of PaginatedItems
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalCount = null,Object? nextPage = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<T>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextPage: null == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PaginatedItems].
extension PaginatedItemsPatterns<T> on PaginatedItems<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginatedItems<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginatedItems() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginatedItems<T> value)  $default,){
final _that = this;
switch (_that) {
case _PaginatedItems():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginatedItems<T> value)?  $default,){
final _that = this;
switch (_that) {
case _PaginatedItems() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<T> items,  int totalCount,  int nextPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginatedItems() when $default != null:
return $default(_that.items,_that.totalCount,_that.nextPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<T> items,  int totalCount,  int nextPage)  $default,) {final _that = this;
switch (_that) {
case _PaginatedItems():
return $default(_that.items,_that.totalCount,_that.nextPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<T> items,  int totalCount,  int nextPage)?  $default,) {final _that = this;
switch (_that) {
case _PaginatedItems() when $default != null:
return $default(_that.items,_that.totalCount,_that.nextPage);case _:
  return null;

}
}

}

/// @nodoc


class _PaginatedItems<T> extends PaginatedItems<T> {
  const _PaginatedItems({final  List<T> items = const [], this.totalCount = 0, this.nextPage = 0}): _items = items,super._();
  

/// Items loaded so far in server order.
 final  List<T> _items;
/// Items loaded so far in server order.
@override@JsonKey() List<T> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Total matching item count reported by the server.
@override@JsonKey() final  int totalCount;
/// Zero-based page number used by the next append request.
@override@JsonKey() final  int nextPage;

/// Create a copy of PaginatedItems
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginatedItemsCopyWith<T, _PaginatedItems<T>> get copyWith => __$PaginatedItemsCopyWithImpl<T, _PaginatedItems<T>>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginatedItems<T>&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,nextPage);

@override
String toString() {
  return 'PaginatedItems<$T>(items: $items, totalCount: $totalCount, nextPage: $nextPage)';
}


}

/// @nodoc
abstract mixin class _$PaginatedItemsCopyWith<T,$Res> implements $PaginatedItemsCopyWith<T, $Res> {
  factory _$PaginatedItemsCopyWith(_PaginatedItems<T> value, $Res Function(_PaginatedItems<T>) _then) = __$PaginatedItemsCopyWithImpl;
@override @useResult
$Res call({
 List<T> items, int totalCount, int nextPage
});




}
/// @nodoc
class __$PaginatedItemsCopyWithImpl<T,$Res>
    implements _$PaginatedItemsCopyWith<T, $Res> {
  __$PaginatedItemsCopyWithImpl(this._self, this._then);

  final _PaginatedItems<T> _self;
  final $Res Function(_PaginatedItems<T>) _then;

/// Create a copy of PaginatedItems
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? nextPage = null,}) {
  return _then(_PaginatedItems<T>(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<T>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextPage: null == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
