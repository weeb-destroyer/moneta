// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'category_api_client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CategoryDto {

/// Unique category UUID.
 String get id;/// Owning ledger UUID.
@JsonKey(name: 'ledger_id') String get ledgerId;/// Human-readable category name.
 String get name;/// Backend category type code (`expense` or `income`).
 String get type;/// Display sort order.
@JsonKey(name: 'sort_order') int get sortOrder;/// Whether this category was created by the system bootstrap.
@JsonKey(name: 'is_system') bool get isSystem;/// Whether this category is archived.
@JsonKey(name: 'is_archived') bool get isArchived;/// Creation timestamp.
@JsonKey(name: 'created_at') DateTime get createdAt;/// Last update timestamp.
@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Optional parent category UUID.
@JsonKey(name: 'parent_id') String? get parentId;/// Optional UI icon token.
 String? get icon;/// Optional hex display color.
 String? get color;/// Embedded PostgREST aggregate list for related transactions.
 List<TransactionCountDto> get transactions;
/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryDtoCopyWith<CategoryDto> get copyWith => _$CategoryDtoCopyWithImpl<CategoryDto>(this as CategoryDto, _$identity);

  /// Serializes this CategoryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&const DeepCollectionEquality().equals(other.transactions, transactions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ledgerId,name,type,sortOrder,isSystem,isArchived,createdAt,updatedAt,parentId,icon,color,const DeepCollectionEquality().hash(transactions));

@override
String toString() {
  return 'CategoryDto(id: $id, ledgerId: $ledgerId, name: $name, type: $type, sortOrder: $sortOrder, isSystem: $isSystem, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, parentId: $parentId, icon: $icon, color: $color, transactions: $transactions)';
}


}

/// @nodoc
abstract mixin class $CategoryDtoCopyWith<$Res>  {
  factory $CategoryDtoCopyWith(CategoryDto value, $Res Function(CategoryDto) _then) = _$CategoryDtoCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'ledger_id') String ledgerId, String name, String type,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_system') bool isSystem,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'parent_id') String? parentId, String? icon, String? color, List<TransactionCountDto> transactions
});




}
/// @nodoc
class _$CategoryDtoCopyWithImpl<$Res>
    implements $CategoryDtoCopyWith<$Res> {
  _$CategoryDtoCopyWithImpl(this._self, this._then);

  final CategoryDto _self;
  final $Res Function(CategoryDto) _then;

/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? ledgerId = null,Object? name = null,Object? type = null,Object? sortOrder = null,Object? isSystem = null,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? parentId = freezed,Object? icon = freezed,Object? color = freezed,Object? transactions = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,transactions: null == transactions ? _self.transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<TransactionCountDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [CategoryDto].
extension CategoryDtoPatterns on CategoryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryDto value)  $default,){
final _that = this;
switch (_that) {
case _CategoryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryDto value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String name,  String type, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_system')  bool isSystem, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'parent_id')  String? parentId,  String? icon,  String? color,  List<TransactionCountDto> transactions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.sortOrder,_that.isSystem,_that.isArchived,_that.createdAt,_that.updatedAt,_that.parentId,_that.icon,_that.color,_that.transactions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String name,  String type, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_system')  bool isSystem, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'parent_id')  String? parentId,  String? icon,  String? color,  List<TransactionCountDto> transactions)  $default,) {final _that = this;
switch (_that) {
case _CategoryDto():
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.sortOrder,_that.isSystem,_that.isArchived,_that.createdAt,_that.updatedAt,_that.parentId,_that.icon,_that.color,_that.transactions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'ledger_id')  String ledgerId,  String name,  String type, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_system')  bool isSystem, @JsonKey(name: 'is_archived')  bool isArchived, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt, @JsonKey(name: 'parent_id')  String? parentId,  String? icon,  String? color,  List<TransactionCountDto> transactions)?  $default,) {final _that = this;
switch (_that) {
case _CategoryDto() when $default != null:
return $default(_that.id,_that.ledgerId,_that.name,_that.type,_that.sortOrder,_that.isSystem,_that.isArchived,_that.createdAt,_that.updatedAt,_that.parentId,_that.icon,_that.color,_that.transactions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CategoryDto implements CategoryDto {
  const _CategoryDto({required this.id, @JsonKey(name: 'ledger_id') required this.ledgerId, required this.name, required this.type, @JsonKey(name: 'sort_order') required this.sortOrder, @JsonKey(name: 'is_system') required this.isSystem, @JsonKey(name: 'is_archived') required this.isArchived, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, @JsonKey(name: 'parent_id') this.parentId, this.icon, this.color, final  List<TransactionCountDto> transactions = const <TransactionCountDto>[]}): _transactions = transactions;
  factory _CategoryDto.fromJson(Map<String, dynamic> json) => _$CategoryDtoFromJson(json);

/// Unique category UUID.
@override final  String id;
/// Owning ledger UUID.
@override@JsonKey(name: 'ledger_id') final  String ledgerId;
/// Human-readable category name.
@override final  String name;
/// Backend category type code (`expense` or `income`).
@override final  String type;
/// Display sort order.
@override@JsonKey(name: 'sort_order') final  int sortOrder;
/// Whether this category was created by the system bootstrap.
@override@JsonKey(name: 'is_system') final  bool isSystem;
/// Whether this category is archived.
@override@JsonKey(name: 'is_archived') final  bool isArchived;
/// Creation timestamp.
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
/// Last update timestamp.
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Optional parent category UUID.
@override@JsonKey(name: 'parent_id') final  String? parentId;
/// Optional UI icon token.
@override final  String? icon;
/// Optional hex display color.
@override final  String? color;
/// Embedded PostgREST aggregate list for related transactions.
 final  List<TransactionCountDto> _transactions;
/// Embedded PostgREST aggregate list for related transactions.
@override@JsonKey() List<TransactionCountDto> get transactions {
  if (_transactions is EqualUnmodifiableListView) return _transactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transactions);
}


/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryDtoCopyWith<_CategoryDto> get copyWith => __$CategoryDtoCopyWithImpl<_CategoryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isSystem, isSystem) || other.isSystem == isSystem)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.color, color) || other.color == color)&&const DeepCollectionEquality().equals(other._transactions, _transactions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,ledgerId,name,type,sortOrder,isSystem,isArchived,createdAt,updatedAt,parentId,icon,color,const DeepCollectionEquality().hash(_transactions));

@override
String toString() {
  return 'CategoryDto(id: $id, ledgerId: $ledgerId, name: $name, type: $type, sortOrder: $sortOrder, isSystem: $isSystem, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, parentId: $parentId, icon: $icon, color: $color, transactions: $transactions)';
}


}

/// @nodoc
abstract mixin class _$CategoryDtoCopyWith<$Res> implements $CategoryDtoCopyWith<$Res> {
  factory _$CategoryDtoCopyWith(_CategoryDto value, $Res Function(_CategoryDto) _then) = __$CategoryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'ledger_id') String ledgerId, String name, String type,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_system') bool isSystem,@JsonKey(name: 'is_archived') bool isArchived,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt,@JsonKey(name: 'parent_id') String? parentId, String? icon, String? color, List<TransactionCountDto> transactions
});




}
/// @nodoc
class __$CategoryDtoCopyWithImpl<$Res>
    implements _$CategoryDtoCopyWith<$Res> {
  __$CategoryDtoCopyWithImpl(this._self, this._then);

  final _CategoryDto _self;
  final $Res Function(_CategoryDto) _then;

/// Create a copy of CategoryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? ledgerId = null,Object? name = null,Object? type = null,Object? sortOrder = null,Object? isSystem = null,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? parentId = freezed,Object? icon = freezed,Object? color = freezed,Object? transactions = null,}) {
  return _then(_CategoryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isSystem: null == isSystem ? _self.isSystem : isSystem // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as String?,icon: freezed == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,transactions: null == transactions ? _self._transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<TransactionCountDto>,
  ));
}


}

// dart format on
