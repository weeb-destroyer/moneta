// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Category {

/// Unique category identifier (UUID).
 String get id;/// Owning ledger identifier (UUID).
 String get ledgerId;/// Human-readable category name.
 String get name;/// Transaction direction supported by this category.
 CategoryType get type;/// Display ordering within its ledger and type.
 int get sortOrder;/// Whether this category is a protected system fallback category (such as "Khác") that cannot be deleted.
 bool get isSystem;/// Whether this category is archived and hidden from new entries.
 bool get isArchived;/// Timestamp when the category was created.
 DateTime get createdAt;/// Timestamp when the category was last updated.
 DateTime get updatedAt;/// Optional parent category identifier when this record is a subcategory.
 String? get parentId;/// Optional UI icon token.
 String? get icon;/// Optional hex display color.
 String? get color;/// Total number of transactions categorized directly under this category.
 int get transactionCount;
/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCopyWith<Category> get copyWith => _$CategoryCopyWithImpl<Category>(this as Category, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Category&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,ledgerId,name,type,sortOrder,isSystem,isArchived,createdAt,updatedAt,parentId,icon,color,transactionCount);

@override
String toString() {
  return 'Category(id: $id, ledgerId: $ledgerId, name: $name, type: $type, sortOrder: $sortOrder, isSystem: $isSystem, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, parentId: $parentId, icon: $icon, color: $color, transactionCount: $transactionCount)';
}


}

/// @nodoc
abstract mixin class $CategoryCopyWith<$Res>  {
  factory $CategoryCopyWith(Category value, $Res Function(Category) _then) = _$CategoryCopyWithImpl;
@useResult
$Res call({
 String id, String ledgerId, String name, CategoryType type, int sortOrder, bool isSystem, bool isArchived, DateTime createdAt, DateTime updatedAt, String? parentId, String? icon, String? color, int transactionCount
});




}
/// @nodoc
class _$CategoryCopyWithImpl<$Res>
    implements $CategoryCopyWith<$Res> {
  _$CategoryCopyWithImpl(this._self, this._then);

  final Category _self;
  final $Res Function(Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ledgerId = null,Object? name = null,Object? type = null,Object? sortOrder = null,Object? isSystem = null,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? parentId = freezed,Object? icon = freezed,Object? color = freezed,Object? transactionCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CategoryType,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Category].
extension CategoryPatterns on Category {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Category value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Category value)  $default,){
final _that = this;
switch (_that) {
case _Category():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Category value)?  $default,){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String ledgerId,  String name,  CategoryType type,  int sortOrder,  bool isSystem,  bool isArchived,  DateTime createdAt,  DateTime updatedAt,  String? parentId,  String? icon,  String? color,  int transactionCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.sortOrder,_that.isSystem,_that.isArchived,_that.createdAt,_that.updatedAt,_that.parentId,_that.icon,_that.color,_that.transactionCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String ledgerId,  String name,  CategoryType type,  int sortOrder,  bool isSystem,  bool isArchived,  DateTime createdAt,  DateTime updatedAt,  String? parentId,  String? icon,  String? color,  int transactionCount)  $default,) {final _that = this;
switch (_that) {
case _Category():
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.sortOrder,_that.isSystem,_that.isArchived,_that.createdAt,_that.updatedAt,_that.parentId,_that.icon,_that.color,_that.transactionCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String ledgerId,  String name,  CategoryType type,  int sortOrder,  bool isSystem,  bool isArchived,  DateTime createdAt,  DateTime updatedAt,  String? parentId,  String? icon,  String? color,  int transactionCount)?  $default,) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.sortOrder,_that.isSystem,_that.isArchived,_that.createdAt,_that.updatedAt,_that.parentId,_that.icon,_that.color,_that.transactionCount);case _:
  return null;

}
}

}

/// @nodoc


class _Category implements Category {
  const _Category({required this.id, required this.ledgerId, required this.name, required this.type, required this.sortOrder, required this.isSystem, required this.isArchived, required this.createdAt, required this.updatedAt, this.parentId, this.icon, this.color, this.transactionCount = 0});
  

/// Unique category identifier (UUID).
@override final  String id;
/// Owning ledger identifier (UUID).
@override final  String ledgerId;
/// Human-readable category name.
@override final  String name;
/// Transaction direction supported by this category.
@override final  CategoryType type;
/// Display ordering within its ledger and type.
@override final  int sortOrder;
/// Whether this category is a protected system fallback category (such as "Khác") that cannot be deleted.
@override final  bool isSystem;
/// Whether this category is archived and hidden from new entries.
@override final  bool isArchived;
/// Timestamp when the category was created.
@override final  DateTime createdAt;
/// Timestamp when the category was last updated.
@override final  DateTime updatedAt;
/// Optional parent category identifier when this record is a subcategory.
@override final  String? parentId;
/// Optional UI icon token.
@override final  String? icon;
/// Optional hex display color.
@override final  String? color;
/// Total number of transactions categorized directly under this category.
@override@JsonKey() final  int transactionCount;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryCopyWith<_Category> get copyWith => __$CategoryCopyWithImpl<_Category>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Category&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&(identical(other.transactionCount, transactionCount) || other.transactionCount == transactionCount));
}


@override
int get hashCode => Object.hash(runtimeType,id,ledgerId,name,type,sortOrder,isSystem,isArchived,createdAt,updatedAt,parentId,icon,color,transactionCount);

@override
String toString() {
  return 'Category(id: $id, ledgerId: $ledgerId, name: $name, type: $type, sortOrder: $sortOrder, isSystem: $isSystem, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, parentId: $parentId, icon: $icon, color: $color, transactionCount: $transactionCount)';
}


}

/// @nodoc
abstract mixin class _$CategoryCopyWith<$Res> implements $CategoryCopyWith<$Res> {
  factory _$CategoryCopyWith(_Category value, $Res Function(_Category) _then) = __$CategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String ledgerId, String name, CategoryType type, int sortOrder, bool isSystem, bool isArchived, DateTime createdAt, DateTime updatedAt, String? parentId, String? icon, String? color, int transactionCount
});




}
/// @nodoc
class __$CategoryCopyWithImpl<$Res>
    implements _$CategoryCopyWith<$Res> {
  __$CategoryCopyWithImpl(this._self, this._then);

  final _Category _self;
  final $Res Function(_Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ledgerId = null,Object? name = null,Object? type = null,Object? sortOrder = null,Object? isSystem = null,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? parentId = freezed,Object? icon = freezed,Object? color = freezed,Object? transactionCount = null,}) {
  return _then(_Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CategoryType,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,transactionCount: null == transactionCount ? _self.transactionCount : transactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
