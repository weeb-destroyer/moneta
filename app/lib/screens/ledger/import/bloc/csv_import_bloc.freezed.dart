// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'csv_import_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CsvImportEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CsvImportEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CsvImportEvent()';
}


}

/// @nodoc
class $CsvImportEventCopyWith<$Res>  {
$CsvImportEventCopyWith(CsvImportEvent _, $Res Function(CsvImportEvent) __);
}


/// Adds pattern-matching-related methods to [CsvImportEvent].
extension CsvImportEventPatterns on CsvImportEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _CsvImportStarted value)?  started,TResult Function( _CsvImportFileLoaded value)?  fileLoaded,TResult Function( _CsvImportDefaultLedgerChanged value)?  defaultLedgerChanged,TResult Function( _CsvImportDefaultWalletChanged value)?  defaultWalletChanged,TResult Function( _CsvImportLedgerResolutionChanged value)?  ledgerResolutionChanged,TResult Function( _CsvImportWalletResolutionChanged value)?  walletResolutionChanged,TResult Function( _CsvImportCategoryResolutionChanged value)?  categoryResolutionChanged,TResult Function( _CsvImportSubcategoryResolutionChanged value)?  subcategoryResolutionChanged,TResult Function( _CsvImportContactResolutionChanged value)?  contactResolutionChanged,TResult Function( _CsvImportStepChanged value)?  stepChanged,TResult Function( _CsvImportConfirmed value)?  importConfirmed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CsvImportStarted() when started != null:
return started(_that);case _CsvImportFileLoaded() when fileLoaded != null:
return fileLoaded(_that);case _CsvImportDefaultLedgerChanged() when defaultLedgerChanged != null:
return defaultLedgerChanged(_that);case _CsvImportDefaultWalletChanged() when defaultWalletChanged != null:
return defaultWalletChanged(_that);case _CsvImportLedgerResolutionChanged() when ledgerResolutionChanged != null:
return ledgerResolutionChanged(_that);case _CsvImportWalletResolutionChanged() when walletResolutionChanged != null:
return walletResolutionChanged(_that);case _CsvImportCategoryResolutionChanged() when categoryResolutionChanged != null:
return categoryResolutionChanged(_that);case _CsvImportSubcategoryResolutionChanged() when subcategoryResolutionChanged != null:
return subcategoryResolutionChanged(_that);case _CsvImportContactResolutionChanged() when contactResolutionChanged != null:
return contactResolutionChanged(_that);case _CsvImportStepChanged() when stepChanged != null:
return stepChanged(_that);case _CsvImportConfirmed() when importConfirmed != null:
return importConfirmed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _CsvImportStarted value)  started,required TResult Function( _CsvImportFileLoaded value)  fileLoaded,required TResult Function( _CsvImportDefaultLedgerChanged value)  defaultLedgerChanged,required TResult Function( _CsvImportDefaultWalletChanged value)  defaultWalletChanged,required TResult Function( _CsvImportLedgerResolutionChanged value)  ledgerResolutionChanged,required TResult Function( _CsvImportWalletResolutionChanged value)  walletResolutionChanged,required TResult Function( _CsvImportCategoryResolutionChanged value)  categoryResolutionChanged,required TResult Function( _CsvImportSubcategoryResolutionChanged value)  subcategoryResolutionChanged,required TResult Function( _CsvImportContactResolutionChanged value)  contactResolutionChanged,required TResult Function( _CsvImportStepChanged value)  stepChanged,required TResult Function( _CsvImportConfirmed value)  importConfirmed,}){
final _that = this;
switch (_that) {
case _CsvImportStarted():
return started(_that);case _CsvImportFileLoaded():
return fileLoaded(_that);case _CsvImportDefaultLedgerChanged():
return defaultLedgerChanged(_that);case _CsvImportDefaultWalletChanged():
return defaultWalletChanged(_that);case _CsvImportLedgerResolutionChanged():
return ledgerResolutionChanged(_that);case _CsvImportWalletResolutionChanged():
return walletResolutionChanged(_that);case _CsvImportCategoryResolutionChanged():
return categoryResolutionChanged(_that);case _CsvImportSubcategoryResolutionChanged():
return subcategoryResolutionChanged(_that);case _CsvImportContactResolutionChanged():
return contactResolutionChanged(_that);case _CsvImportStepChanged():
return stepChanged(_that);case _CsvImportConfirmed():
return importConfirmed(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _CsvImportStarted value)?  started,TResult? Function( _CsvImportFileLoaded value)?  fileLoaded,TResult? Function( _CsvImportDefaultLedgerChanged value)?  defaultLedgerChanged,TResult? Function( _CsvImportDefaultWalletChanged value)?  defaultWalletChanged,TResult? Function( _CsvImportLedgerResolutionChanged value)?  ledgerResolutionChanged,TResult? Function( _CsvImportWalletResolutionChanged value)?  walletResolutionChanged,TResult? Function( _CsvImportCategoryResolutionChanged value)?  categoryResolutionChanged,TResult? Function( _CsvImportSubcategoryResolutionChanged value)?  subcategoryResolutionChanged,TResult? Function( _CsvImportContactResolutionChanged value)?  contactResolutionChanged,TResult? Function( _CsvImportStepChanged value)?  stepChanged,TResult? Function( _CsvImportConfirmed value)?  importConfirmed,}){
final _that = this;
switch (_that) {
case _CsvImportStarted() when started != null:
return started(_that);case _CsvImportFileLoaded() when fileLoaded != null:
return fileLoaded(_that);case _CsvImportDefaultLedgerChanged() when defaultLedgerChanged != null:
return defaultLedgerChanged(_that);case _CsvImportDefaultWalletChanged() when defaultWalletChanged != null:
return defaultWalletChanged(_that);case _CsvImportLedgerResolutionChanged() when ledgerResolutionChanged != null:
return ledgerResolutionChanged(_that);case _CsvImportWalletResolutionChanged() when walletResolutionChanged != null:
return walletResolutionChanged(_that);case _CsvImportCategoryResolutionChanged() when categoryResolutionChanged != null:
return categoryResolutionChanged(_that);case _CsvImportSubcategoryResolutionChanged() when subcategoryResolutionChanged != null:
return subcategoryResolutionChanged(_that);case _CsvImportContactResolutionChanged() when contactResolutionChanged != null:
return contactResolutionChanged(_that);case _CsvImportStepChanged() when stepChanged != null:
return stepChanged(_that);case _CsvImportConfirmed() when importConfirmed != null:
return importConfirmed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  List<Contact> contacts,  String? defaultLedgerId)?  started,TResult Function( String fileName,  String content)?  fileLoaded,TResult Function( String? ledgerId)?  defaultLedgerChanged,TResult Function( String? walletId)?  defaultWalletChanged,TResult Function( String key,  CsvEntityResolution resolution)?  ledgerResolutionChanged,TResult Function( String key,  CsvEntityResolution resolution)?  walletResolutionChanged,TResult Function( String key,  CsvEntityResolution resolution)?  categoryResolutionChanged,TResult Function( String key,  CsvEntityResolution resolution)?  subcategoryResolutionChanged,TResult Function( String key,  CsvEntityResolution resolution)?  contactResolutionChanged,TResult Function( CsvImportStep step)?  stepChanged,TResult Function()?  importConfirmed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CsvImportStarted() when started != null:
return started(_that.ledgers,_that.wallets,_that.categories,_that.contacts,_that.defaultLedgerId);case _CsvImportFileLoaded() when fileLoaded != null:
return fileLoaded(_that.fileName,_that.content);case _CsvImportDefaultLedgerChanged() when defaultLedgerChanged != null:
return defaultLedgerChanged(_that.ledgerId);case _CsvImportDefaultWalletChanged() when defaultWalletChanged != null:
return defaultWalletChanged(_that.walletId);case _CsvImportLedgerResolutionChanged() when ledgerResolutionChanged != null:
return ledgerResolutionChanged(_that.key,_that.resolution);case _CsvImportWalletResolutionChanged() when walletResolutionChanged != null:
return walletResolutionChanged(_that.key,_that.resolution);case _CsvImportCategoryResolutionChanged() when categoryResolutionChanged != null:
return categoryResolutionChanged(_that.key,_that.resolution);case _CsvImportSubcategoryResolutionChanged() when subcategoryResolutionChanged != null:
return subcategoryResolutionChanged(_that.key,_that.resolution);case _CsvImportContactResolutionChanged() when contactResolutionChanged != null:
return contactResolutionChanged(_that.key,_that.resolution);case _CsvImportStepChanged() when stepChanged != null:
return stepChanged(_that.step);case _CsvImportConfirmed() when importConfirmed != null:
return importConfirmed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  List<Contact> contacts,  String? defaultLedgerId)  started,required TResult Function( String fileName,  String content)  fileLoaded,required TResult Function( String? ledgerId)  defaultLedgerChanged,required TResult Function( String? walletId)  defaultWalletChanged,required TResult Function( String key,  CsvEntityResolution resolution)  ledgerResolutionChanged,required TResult Function( String key,  CsvEntityResolution resolution)  walletResolutionChanged,required TResult Function( String key,  CsvEntityResolution resolution)  categoryResolutionChanged,required TResult Function( String key,  CsvEntityResolution resolution)  subcategoryResolutionChanged,required TResult Function( String key,  CsvEntityResolution resolution)  contactResolutionChanged,required TResult Function( CsvImportStep step)  stepChanged,required TResult Function()  importConfirmed,}) {final _that = this;
switch (_that) {
case _CsvImportStarted():
return started(_that.ledgers,_that.wallets,_that.categories,_that.contacts,_that.defaultLedgerId);case _CsvImportFileLoaded():
return fileLoaded(_that.fileName,_that.content);case _CsvImportDefaultLedgerChanged():
return defaultLedgerChanged(_that.ledgerId);case _CsvImportDefaultWalletChanged():
return defaultWalletChanged(_that.walletId);case _CsvImportLedgerResolutionChanged():
return ledgerResolutionChanged(_that.key,_that.resolution);case _CsvImportWalletResolutionChanged():
return walletResolutionChanged(_that.key,_that.resolution);case _CsvImportCategoryResolutionChanged():
return categoryResolutionChanged(_that.key,_that.resolution);case _CsvImportSubcategoryResolutionChanged():
return subcategoryResolutionChanged(_that.key,_that.resolution);case _CsvImportContactResolutionChanged():
return contactResolutionChanged(_that.key,_that.resolution);case _CsvImportStepChanged():
return stepChanged(_that.step);case _CsvImportConfirmed():
return importConfirmed();case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  List<Contact> contacts,  String? defaultLedgerId)?  started,TResult? Function( String fileName,  String content)?  fileLoaded,TResult? Function( String? ledgerId)?  defaultLedgerChanged,TResult? Function( String? walletId)?  defaultWalletChanged,TResult? Function( String key,  CsvEntityResolution resolution)?  ledgerResolutionChanged,TResult? Function( String key,  CsvEntityResolution resolution)?  walletResolutionChanged,TResult? Function( String key,  CsvEntityResolution resolution)?  categoryResolutionChanged,TResult? Function( String key,  CsvEntityResolution resolution)?  subcategoryResolutionChanged,TResult? Function( String key,  CsvEntityResolution resolution)?  contactResolutionChanged,TResult? Function( CsvImportStep step)?  stepChanged,TResult? Function()?  importConfirmed,}) {final _that = this;
switch (_that) {
case _CsvImportStarted() when started != null:
return started(_that.ledgers,_that.wallets,_that.categories,_that.contacts,_that.defaultLedgerId);case _CsvImportFileLoaded() when fileLoaded != null:
return fileLoaded(_that.fileName,_that.content);case _CsvImportDefaultLedgerChanged() when defaultLedgerChanged != null:
return defaultLedgerChanged(_that.ledgerId);case _CsvImportDefaultWalletChanged() when defaultWalletChanged != null:
return defaultWalletChanged(_that.walletId);case _CsvImportLedgerResolutionChanged() when ledgerResolutionChanged != null:
return ledgerResolutionChanged(_that.key,_that.resolution);case _CsvImportWalletResolutionChanged() when walletResolutionChanged != null:
return walletResolutionChanged(_that.key,_that.resolution);case _CsvImportCategoryResolutionChanged() when categoryResolutionChanged != null:
return categoryResolutionChanged(_that.key,_that.resolution);case _CsvImportSubcategoryResolutionChanged() when subcategoryResolutionChanged != null:
return subcategoryResolutionChanged(_that.key,_that.resolution);case _CsvImportContactResolutionChanged() when contactResolutionChanged != null:
return contactResolutionChanged(_that.key,_that.resolution);case _CsvImportStepChanged() when stepChanged != null:
return stepChanged(_that.step);case _CsvImportConfirmed() when importConfirmed != null:
return importConfirmed();case _:
  return null;

}
}

}

/// @nodoc


class _CsvImportStarted implements CsvImportEvent {
  const _CsvImportStarted({required final  List<Ledger> ledgers, required final  List<Wallet> wallets, required final  List<Category> categories, required final  List<Contact> contacts, this.defaultLedgerId}): _ledgers = ledgers,_wallets = wallets,_categories = categories,_contacts = contacts;
  

 final  List<Ledger> _ledgers;
 List<Ledger> get ledgers {
  if (_ledgers is EqualUnmodifiableListView) return _ledgers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ledgers);
}

 final  List<Wallet> _wallets;
 List<Wallet> get wallets {
  if (_wallets is EqualUnmodifiableListView) return _wallets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wallets);
}

 final  List<Category> _categories;
 List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<Contact> _contacts;
 List<Contact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

 final  String? defaultLedgerId;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportStartedCopyWith<_CsvImportStarted> get copyWith => __$CsvImportStartedCopyWithImpl<_CsvImportStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportStarted&&const DeepCollectionEquality().equals(other._ledgers, _ledgers)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&(identical(other.defaultLedgerId, defaultLedgerId) || other.defaultLedgerId == defaultLedgerId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_ledgers),const DeepCollectionEquality().hash(_wallets),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_contacts),defaultLedgerId);

@override
String toString() {
  return 'CsvImportEvent.started(ledgers: $ledgers, wallets: $wallets, categories: $categories, contacts: $contacts, defaultLedgerId: $defaultLedgerId)';
}


}

/// @nodoc
abstract mixin class _$CsvImportStartedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportStartedCopyWith(_CsvImportStarted value, $Res Function(_CsvImportStarted) _then) = __$CsvImportStartedCopyWithImpl;
@useResult
$Res call({
 List<Ledger> ledgers, List<Wallet> wallets, List<Category> categories, List<Contact> contacts, String? defaultLedgerId
});




}
/// @nodoc
class __$CsvImportStartedCopyWithImpl<$Res>
    implements _$CsvImportStartedCopyWith<$Res> {
  __$CsvImportStartedCopyWithImpl(this._self, this._then);

  final _CsvImportStarted _self;
  final $Res Function(_CsvImportStarted) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgers = null,Object? wallets = null,Object? categories = null,Object? contacts = null,Object? defaultLedgerId = freezed,}) {
  return _then(_CsvImportStarted(
ledgers: null == ledgers ? _self._ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,wallets: null == wallets ? _self._wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,defaultLedgerId: freezed == defaultLedgerId ? _self.defaultLedgerId : defaultLedgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _CsvImportFileLoaded implements CsvImportEvent {
  const _CsvImportFileLoaded({required this.fileName, required this.content});
  

 final  String fileName;
 final  String content;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportFileLoadedCopyWith<_CsvImportFileLoaded> get copyWith => __$CsvImportFileLoadedCopyWithImpl<_CsvImportFileLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportFileLoaded&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.content, content) || other.content == content));
}


@override
int get hashCode => Object.hash(runtimeType,fileName,content);

@override
String toString() {
  return 'CsvImportEvent.fileLoaded(fileName: $fileName, content: $content)';
}


}

/// @nodoc
abstract mixin class _$CsvImportFileLoadedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportFileLoadedCopyWith(_CsvImportFileLoaded value, $Res Function(_CsvImportFileLoaded) _then) = __$CsvImportFileLoadedCopyWithImpl;
@useResult
$Res call({
 String fileName, String content
});




}
/// @nodoc
class __$CsvImportFileLoadedCopyWithImpl<$Res>
    implements _$CsvImportFileLoadedCopyWith<$Res> {
  __$CsvImportFileLoadedCopyWithImpl(this._self, this._then);

  final _CsvImportFileLoaded _self;
  final $Res Function(_CsvImportFileLoaded) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? fileName = null,Object? content = null,}) {
  return _then(_CsvImportFileLoaded(
fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _CsvImportDefaultLedgerChanged implements CsvImportEvent {
  const _CsvImportDefaultLedgerChanged(this.ledgerId);
  

 final  String? ledgerId;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportDefaultLedgerChangedCopyWith<_CsvImportDefaultLedgerChanged> get copyWith => __$CsvImportDefaultLedgerChangedCopyWithImpl<_CsvImportDefaultLedgerChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportDefaultLedgerChanged&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId);

@override
String toString() {
  return 'CsvImportEvent.defaultLedgerChanged(ledgerId: $ledgerId)';
}


}

/// @nodoc
abstract mixin class _$CsvImportDefaultLedgerChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportDefaultLedgerChangedCopyWith(_CsvImportDefaultLedgerChanged value, $Res Function(_CsvImportDefaultLedgerChanged) _then) = __$CsvImportDefaultLedgerChangedCopyWithImpl;
@useResult
$Res call({
 String? ledgerId
});




}
/// @nodoc
class __$CsvImportDefaultLedgerChangedCopyWithImpl<$Res>
    implements _$CsvImportDefaultLedgerChangedCopyWith<$Res> {
  __$CsvImportDefaultLedgerChangedCopyWithImpl(this._self, this._then);

  final _CsvImportDefaultLedgerChanged _self;
  final $Res Function(_CsvImportDefaultLedgerChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = freezed,}) {
  return _then(_CsvImportDefaultLedgerChanged(
freezed == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _CsvImportDefaultWalletChanged implements CsvImportEvent {
  const _CsvImportDefaultWalletChanged(this.walletId);
  

 final  String? walletId;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportDefaultWalletChangedCopyWith<_CsvImportDefaultWalletChanged> get copyWith => __$CsvImportDefaultWalletChangedCopyWithImpl<_CsvImportDefaultWalletChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportDefaultWalletChanged&&(identical(other.walletId, walletId) || other.walletId == walletId));
}


@override
int get hashCode => Object.hash(runtimeType,walletId);

@override
String toString() {
  return 'CsvImportEvent.defaultWalletChanged(walletId: $walletId)';
}


}

/// @nodoc
abstract mixin class _$CsvImportDefaultWalletChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportDefaultWalletChangedCopyWith(_CsvImportDefaultWalletChanged value, $Res Function(_CsvImportDefaultWalletChanged) _then) = __$CsvImportDefaultWalletChangedCopyWithImpl;
@useResult
$Res call({
 String? walletId
});




}
/// @nodoc
class __$CsvImportDefaultWalletChangedCopyWithImpl<$Res>
    implements _$CsvImportDefaultWalletChangedCopyWith<$Res> {
  __$CsvImportDefaultWalletChangedCopyWithImpl(this._self, this._then);

  final _CsvImportDefaultWalletChanged _self;
  final $Res Function(_CsvImportDefaultWalletChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? walletId = freezed,}) {
  return _then(_CsvImportDefaultWalletChanged(
freezed == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _CsvImportLedgerResolutionChanged implements CsvImportEvent {
  const _CsvImportLedgerResolutionChanged({required this.key, required this.resolution});
  

 final  String key;
 final  CsvEntityResolution resolution;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportLedgerResolutionChangedCopyWith<_CsvImportLedgerResolutionChanged> get copyWith => __$CsvImportLedgerResolutionChangedCopyWithImpl<_CsvImportLedgerResolutionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportLedgerResolutionChanged&&(identical(other.key, key) || other.key == key)&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode => Object.hash(runtimeType,key,resolution);

@override
String toString() {
  return 'CsvImportEvent.ledgerResolutionChanged(key: $key, resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$CsvImportLedgerResolutionChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportLedgerResolutionChangedCopyWith(_CsvImportLedgerResolutionChanged value, $Res Function(_CsvImportLedgerResolutionChanged) _then) = __$CsvImportLedgerResolutionChangedCopyWithImpl;
@useResult
$Res call({
 String key, CsvEntityResolution resolution
});




}
/// @nodoc
class __$CsvImportLedgerResolutionChangedCopyWithImpl<$Res>
    implements _$CsvImportLedgerResolutionChangedCopyWith<$Res> {
  __$CsvImportLedgerResolutionChangedCopyWithImpl(this._self, this._then);

  final _CsvImportLedgerResolutionChanged _self;
  final $Res Function(_CsvImportLedgerResolutionChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? resolution = null,}) {
  return _then(_CsvImportLedgerResolutionChanged(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as CsvEntityResolution,
  ));
}


}

/// @nodoc


class _CsvImportWalletResolutionChanged implements CsvImportEvent {
  const _CsvImportWalletResolutionChanged({required this.key, required this.resolution});
  

 final  String key;
 final  CsvEntityResolution resolution;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportWalletResolutionChangedCopyWith<_CsvImportWalletResolutionChanged> get copyWith => __$CsvImportWalletResolutionChangedCopyWithImpl<_CsvImportWalletResolutionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportWalletResolutionChanged&&(identical(other.key, key) || other.key == key)&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode => Object.hash(runtimeType,key,resolution);

@override
String toString() {
  return 'CsvImportEvent.walletResolutionChanged(key: $key, resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$CsvImportWalletResolutionChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportWalletResolutionChangedCopyWith(_CsvImportWalletResolutionChanged value, $Res Function(_CsvImportWalletResolutionChanged) _then) = __$CsvImportWalletResolutionChangedCopyWithImpl;
@useResult
$Res call({
 String key, CsvEntityResolution resolution
});




}
/// @nodoc
class __$CsvImportWalletResolutionChangedCopyWithImpl<$Res>
    implements _$CsvImportWalletResolutionChangedCopyWith<$Res> {
  __$CsvImportWalletResolutionChangedCopyWithImpl(this._self, this._then);

  final _CsvImportWalletResolutionChanged _self;
  final $Res Function(_CsvImportWalletResolutionChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? resolution = null,}) {
  return _then(_CsvImportWalletResolutionChanged(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as CsvEntityResolution,
  ));
}


}

/// @nodoc


class _CsvImportCategoryResolutionChanged implements CsvImportEvent {
  const _CsvImportCategoryResolutionChanged({required this.key, required this.resolution});
  

 final  String key;
 final  CsvEntityResolution resolution;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportCategoryResolutionChangedCopyWith<_CsvImportCategoryResolutionChanged> get copyWith => __$CsvImportCategoryResolutionChangedCopyWithImpl<_CsvImportCategoryResolutionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportCategoryResolutionChanged&&(identical(other.key, key) || other.key == key)&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode => Object.hash(runtimeType,key,resolution);

@override
String toString() {
  return 'CsvImportEvent.categoryResolutionChanged(key: $key, resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$CsvImportCategoryResolutionChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportCategoryResolutionChangedCopyWith(_CsvImportCategoryResolutionChanged value, $Res Function(_CsvImportCategoryResolutionChanged) _then) = __$CsvImportCategoryResolutionChangedCopyWithImpl;
@useResult
$Res call({
 String key, CsvEntityResolution resolution
});




}
/// @nodoc
class __$CsvImportCategoryResolutionChangedCopyWithImpl<$Res>
    implements _$CsvImportCategoryResolutionChangedCopyWith<$Res> {
  __$CsvImportCategoryResolutionChangedCopyWithImpl(this._self, this._then);

  final _CsvImportCategoryResolutionChanged _self;
  final $Res Function(_CsvImportCategoryResolutionChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? resolution = null,}) {
  return _then(_CsvImportCategoryResolutionChanged(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as CsvEntityResolution,
  ));
}


}

/// @nodoc


class _CsvImportSubcategoryResolutionChanged implements CsvImportEvent {
  const _CsvImportSubcategoryResolutionChanged({required this.key, required this.resolution});
  

 final  String key;
 final  CsvEntityResolution resolution;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportSubcategoryResolutionChangedCopyWith<_CsvImportSubcategoryResolutionChanged> get copyWith => __$CsvImportSubcategoryResolutionChangedCopyWithImpl<_CsvImportSubcategoryResolutionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportSubcategoryResolutionChanged&&(identical(other.key, key) || other.key == key)&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode => Object.hash(runtimeType,key,resolution);

@override
String toString() {
  return 'CsvImportEvent.subcategoryResolutionChanged(key: $key, resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$CsvImportSubcategoryResolutionChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportSubcategoryResolutionChangedCopyWith(_CsvImportSubcategoryResolutionChanged value, $Res Function(_CsvImportSubcategoryResolutionChanged) _then) = __$CsvImportSubcategoryResolutionChangedCopyWithImpl;
@useResult
$Res call({
 String key, CsvEntityResolution resolution
});




}
/// @nodoc
class __$CsvImportSubcategoryResolutionChangedCopyWithImpl<$Res>
    implements _$CsvImportSubcategoryResolutionChangedCopyWith<$Res> {
  __$CsvImportSubcategoryResolutionChangedCopyWithImpl(this._self, this._then);

  final _CsvImportSubcategoryResolutionChanged _self;
  final $Res Function(_CsvImportSubcategoryResolutionChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? resolution = null,}) {
  return _then(_CsvImportSubcategoryResolutionChanged(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as CsvEntityResolution,
  ));
}


}

/// @nodoc


class _CsvImportContactResolutionChanged implements CsvImportEvent {
  const _CsvImportContactResolutionChanged({required this.key, required this.resolution});
  

 final  String key;
 final  CsvEntityResolution resolution;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportContactResolutionChangedCopyWith<_CsvImportContactResolutionChanged> get copyWith => __$CsvImportContactResolutionChangedCopyWithImpl<_CsvImportContactResolutionChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportContactResolutionChanged&&(identical(other.key, key) || other.key == key)&&(identical(other.resolution, resolution) || other.resolution == resolution));
}


@override
int get hashCode => Object.hash(runtimeType,key,resolution);

@override
String toString() {
  return 'CsvImportEvent.contactResolutionChanged(key: $key, resolution: $resolution)';
}


}

/// @nodoc
abstract mixin class _$CsvImportContactResolutionChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportContactResolutionChangedCopyWith(_CsvImportContactResolutionChanged value, $Res Function(_CsvImportContactResolutionChanged) _then) = __$CsvImportContactResolutionChangedCopyWithImpl;
@useResult
$Res call({
 String key, CsvEntityResolution resolution
});




}
/// @nodoc
class __$CsvImportContactResolutionChangedCopyWithImpl<$Res>
    implements _$CsvImportContactResolutionChangedCopyWith<$Res> {
  __$CsvImportContactResolutionChangedCopyWithImpl(this._self, this._then);

  final _CsvImportContactResolutionChanged _self;
  final $Res Function(_CsvImportContactResolutionChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? key = null,Object? resolution = null,}) {
  return _then(_CsvImportContactResolutionChanged(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,resolution: null == resolution ? _self.resolution : resolution // ignore: cast_nullable_to_non_nullable
as CsvEntityResolution,
  ));
}


}

/// @nodoc


class _CsvImportStepChanged implements CsvImportEvent {
  const _CsvImportStepChanged(this.step);
  

 final  CsvImportStep step;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportStepChangedCopyWith<_CsvImportStepChanged> get copyWith => __$CsvImportStepChangedCopyWithImpl<_CsvImportStepChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportStepChanged&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode => Object.hash(runtimeType,step);

@override
String toString() {
  return 'CsvImportEvent.stepChanged(step: $step)';
}


}

/// @nodoc
abstract mixin class _$CsvImportStepChangedCopyWith<$Res> implements $CsvImportEventCopyWith<$Res> {
  factory _$CsvImportStepChangedCopyWith(_CsvImportStepChanged value, $Res Function(_CsvImportStepChanged) _then) = __$CsvImportStepChangedCopyWithImpl;
@useResult
$Res call({
 CsvImportStep step
});




}
/// @nodoc
class __$CsvImportStepChangedCopyWithImpl<$Res>
    implements _$CsvImportStepChangedCopyWith<$Res> {
  __$CsvImportStepChangedCopyWithImpl(this._self, this._then);

  final _CsvImportStepChanged _self;
  final $Res Function(_CsvImportStepChanged) _then;

/// Create a copy of CsvImportEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? step = null,}) {
  return _then(_CsvImportStepChanged(
null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as CsvImportStep,
  ));
}


}

/// @nodoc


class _CsvImportConfirmed implements CsvImportEvent {
  const _CsvImportConfirmed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportConfirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CsvImportEvent.importConfirmed()';
}


}




/// @nodoc
mixin _$CsvImportState {

/// Status of the most recent asynchronous import operation.
 AppStatus get status;/// Presentation error emitted when an entity creation or bulk import RPC fails.
 AppError? get error;/// Active wizard step displayed in the dialog.
 CsvImportStep get step;/// Existing VND ledgers available for matching or mapping.
 List<Ledger> get ledgers;/// Existing active VND wallets available for matching or mapping.
 List<Wallet> get wallets;/// Existing active categories across all user ledgers.
 List<Category> get categories;/// Existing active contacts available for tagging.
 List<Contact> get contacts;/// Default VND ledger ID applied to rows with an empty `sổ cái` cell.
 String? get defaultLedgerId;/// Default VND wallet ID applied to rows with an empty `ví` cell.
 String? get defaultWalletId;/// Selected CSV file name, when loaded.
 String? get fileName;/// Parsed CSV result (valid rows + syntax/validation errors).
 CsvImportParseResult? get parseResult;/// Valid rows that can be imported after checking default ledger/wallet availability.
 List<CsvImportRawRow> get importableRows;/// Combined list of all skipped rows (parse errors + missing default ledger/wallet errors).
 List<CsvImportRowError> get rowErrors;/// Unmatched ledger names requiring user confirmation (create new or map existing).
 List<CsvMissingLedger> get missingLedgers;/// Unmatched wallet names requiring user confirmation (create new or map existing).
 List<CsvMissingWallet> get missingWallets;/// Unmatched parent categories requiring user confirmation (create new or map existing).
 List<CsvMissingCategory> get missingCategories;/// Unmatched subcategories requiring user confirmation (create new or map existing).
 List<CsvMissingSubcategory> get missingSubcategories;/// Unmatched contact names requiring user confirmation (create new, map existing, or skip).
 List<CsvMissingContact> get missingContacts;/// User resolutions keyed by [CsvMissingLedger.key].
 Map<String, CsvEntityResolution> get ledgerResolutions;/// User resolutions keyed by [CsvMissingWallet.key].
 Map<String, CsvEntityResolution> get walletResolutions;/// User resolutions keyed by [CsvMissingCategory.key].
 Map<String, CsvEntityResolution> get categoryResolutions;/// User resolutions keyed by [CsvMissingSubcategory.key].
 Map<String, CsvEntityResolution> get subcategoryResolutions;/// User resolutions keyed by [CsvMissingContact.key].
 Map<String, CsvEntityResolution> get contactResolutions;/// Total number of transactions successfully imported after completion.
 int get importedCount;/// Total number of new entities (ledgers, wallets, categories, contacts) created during import.
 int get createdEntitiesCount;
/// Create a copy of CsvImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CsvImportStateCopyWith<CsvImportState> get copyWith => _$CsvImportStateCopyWithImpl<CsvImportState>(this as CsvImportState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CsvImportState&&const DeepCollectionEquality().equals(other.status, status)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.step, step) || other.step == step)&&const DeepCollectionEquality().equals(other.ledgers, ledgers)&&const DeepCollectionEquality().equals(other.wallets, wallets)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.contacts, contacts)&&(identical(other.defaultLedgerId, defaultLedgerId) || other.defaultLedgerId == defaultLedgerId)&&(identical(other.defaultWalletId, defaultWalletId) || other.defaultWalletId == defaultWalletId)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.parseResult, parseResult) || other.parseResult == parseResult)&&const DeepCollectionEquality().equals(other.importableRows, importableRows)&&const DeepCollectionEquality().equals(other.rowErrors, rowErrors)&&const DeepCollectionEquality().equals(other.missingLedgers, missingLedgers)&&const DeepCollectionEquality().equals(other.missingWallets, missingWallets)&&const DeepCollectionEquality().equals(other.missingCategories, missingCategories)&&const DeepCollectionEquality().equals(other.missingSubcategories, missingSubcategories)&&const DeepCollectionEquality().equals(other.missingContacts, missingContacts)&&const DeepCollectionEquality().equals(other.ledgerResolutions, ledgerResolutions)&&const DeepCollectionEquality().equals(other.walletResolutions, walletResolutions)&&const DeepCollectionEquality().equals(other.categoryResolutions, categoryResolutions)&&const DeepCollectionEquality().equals(other.subcategoryResolutions, subcategoryResolutions)&&const DeepCollectionEquality().equals(other.contactResolutions, contactResolutions)&&(identical(other.importedCount, importedCount) || other.importedCount == importedCount)&&(identical(other.createdEntitiesCount, createdEntitiesCount) || other.createdEntitiesCount == createdEntitiesCount));
}


@override
int get hashCode => Object.hashAll([runtimeType,const DeepCollectionEquality().hash(status),const DeepCollectionEquality().hash(error),step,const DeepCollectionEquality().hash(ledgers),const DeepCollectionEquality().hash(wallets),const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(contacts),defaultLedgerId,defaultWalletId,fileName,parseResult,const DeepCollectionEquality().hash(importableRows),const DeepCollectionEquality().hash(rowErrors),const DeepCollectionEquality().hash(missingLedgers),const DeepCollectionEquality().hash(missingWallets),const DeepCollectionEquality().hash(missingCategories),const DeepCollectionEquality().hash(missingSubcategories),const DeepCollectionEquality().hash(missingContacts),const DeepCollectionEquality().hash(ledgerResolutions),const DeepCollectionEquality().hash(walletResolutions),const DeepCollectionEquality().hash(categoryResolutions),const DeepCollectionEquality().hash(subcategoryResolutions),const DeepCollectionEquality().hash(contactResolutions),importedCount,createdEntitiesCount]);

@override
String toString() {
  return 'CsvImportState(status: $status, error: $error, step: $step, ledgers: $ledgers, wallets: $wallets, categories: $categories, contacts: $contacts, defaultLedgerId: $defaultLedgerId, defaultWalletId: $defaultWalletId, fileName: $fileName, parseResult: $parseResult, importableRows: $importableRows, rowErrors: $rowErrors, missingLedgers: $missingLedgers, missingWallets: $missingWallets, missingCategories: $missingCategories, missingSubcategories: $missingSubcategories, missingContacts: $missingContacts, ledgerResolutions: $ledgerResolutions, walletResolutions: $walletResolutions, categoryResolutions: $categoryResolutions, subcategoryResolutions: $subcategoryResolutions, contactResolutions: $contactResolutions, importedCount: $importedCount, createdEntitiesCount: $createdEntitiesCount)';
}


}

/// @nodoc
abstract mixin class $CsvImportStateCopyWith<$Res>  {
  factory $CsvImportStateCopyWith(CsvImportState value, $Res Function(CsvImportState) _then) = _$CsvImportStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, AppError? error, CsvImportStep step, List<Ledger> ledgers, List<Wallet> wallets, List<Category> categories, List<Contact> contacts, String? defaultLedgerId, String? defaultWalletId, String? fileName, CsvImportParseResult? parseResult, List<CsvImportRawRow> importableRows, List<CsvImportRowError> rowErrors, List<CsvMissingLedger> missingLedgers, List<CsvMissingWallet> missingWallets, List<CsvMissingCategory> missingCategories, List<CsvMissingSubcategory> missingSubcategories, List<CsvMissingContact> missingContacts, Map<String, CsvEntityResolution> ledgerResolutions, Map<String, CsvEntityResolution> walletResolutions, Map<String, CsvEntityResolution> categoryResolutions, Map<String, CsvEntityResolution> subcategoryResolutions, Map<String, CsvEntityResolution> contactResolutions, int importedCount, int createdEntitiesCount
});




}
/// @nodoc
class _$CsvImportStateCopyWithImpl<$Res>
    implements $CsvImportStateCopyWith<$Res> {
  _$CsvImportStateCopyWithImpl(this._self, this._then);

  final CsvImportState _self;
  final $Res Function(CsvImportState) _then;

/// Create a copy of CsvImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = freezed,Object? error = freezed,Object? step = null,Object? ledgers = null,Object? wallets = null,Object? categories = null,Object? contacts = null,Object? defaultLedgerId = freezed,Object? defaultWalletId = freezed,Object? fileName = freezed,Object? parseResult = freezed,Object? importableRows = null,Object? rowErrors = null,Object? missingLedgers = null,Object? missingWallets = null,Object? missingCategories = null,Object? missingSubcategories = null,Object? missingContacts = null,Object? ledgerResolutions = null,Object? walletResolutions = null,Object? categoryResolutions = null,Object? subcategoryResolutions = null,Object? contactResolutions = null,Object? importedCount = null,Object? createdEntitiesCount = null,}) {
  return _then(_self.copyWith(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as CsvImportStep,ledgers: null == ledgers ? _self.ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,wallets: null == wallets ? _self.wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,defaultLedgerId: freezed == defaultLedgerId ? _self.defaultLedgerId : defaultLedgerId // ignore: cast_nullable_to_non_nullable
as String?,defaultWalletId: freezed == defaultWalletId ? _self.defaultWalletId : defaultWalletId // ignore: cast_nullable_to_non_nullable
as String?,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,parseResult: freezed == parseResult ? _self.parseResult : parseResult // ignore: cast_nullable_to_non_nullable
as CsvImportParseResult?,importableRows: null == importableRows ? _self.importableRows : importableRows // ignore: cast_nullable_to_non_nullable
as List<CsvImportRawRow>,rowErrors: null == rowErrors ? _self.rowErrors : rowErrors // ignore: cast_nullable_to_non_nullable
as List<CsvImportRowError>,missingLedgers: null == missingLedgers ? _self.missingLedgers : missingLedgers // ignore: cast_nullable_to_non_nullable
as List<CsvMissingLedger>,missingWallets: null == missingWallets ? _self.missingWallets : missingWallets // ignore: cast_nullable_to_non_nullable
as List<CsvMissingWallet>,missingCategories: null == missingCategories ? _self.missingCategories : missingCategories // ignore: cast_nullable_to_non_nullable
as List<CsvMissingCategory>,missingSubcategories: null == missingSubcategories ? _self.missingSubcategories : missingSubcategories // ignore: cast_nullable_to_non_nullable
as List<CsvMissingSubcategory>,missingContacts: null == missingContacts ? _self.missingContacts : missingContacts // ignore: cast_nullable_to_non_nullable
as List<CsvMissingContact>,ledgerResolutions: null == ledgerResolutions ? _self.ledgerResolutions : ledgerResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,walletResolutions: null == walletResolutions ? _self.walletResolutions : walletResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,categoryResolutions: null == categoryResolutions ? _self.categoryResolutions : categoryResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,subcategoryResolutions: null == subcategoryResolutions ? _self.subcategoryResolutions : subcategoryResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,contactResolutions: null == contactResolutions ? _self.contactResolutions : contactResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,importedCount: null == importedCount ? _self.importedCount : importedCount // ignore: cast_nullable_to_non_nullable
as int,createdEntitiesCount: null == createdEntitiesCount ? _self.createdEntitiesCount : createdEntitiesCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CsvImportState].
extension CsvImportStatePatterns on CsvImportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CsvImportState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CsvImportState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CsvImportState value)  $default,){
final _that = this;
switch (_that) {
case _CsvImportState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CsvImportState value)?  $default,){
final _that = this;
switch (_that) {
case _CsvImportState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  CsvImportStep step,  List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  List<Contact> contacts,  String? defaultLedgerId,  String? defaultWalletId,  String? fileName,  CsvImportParseResult? parseResult,  List<CsvImportRawRow> importableRows,  List<CsvImportRowError> rowErrors,  List<CsvMissingLedger> missingLedgers,  List<CsvMissingWallet> missingWallets,  List<CsvMissingCategory> missingCategories,  List<CsvMissingSubcategory> missingSubcategories,  List<CsvMissingContact> missingContacts,  Map<String, CsvEntityResolution> ledgerResolutions,  Map<String, CsvEntityResolution> walletResolutions,  Map<String, CsvEntityResolution> categoryResolutions,  Map<String, CsvEntityResolution> subcategoryResolutions,  Map<String, CsvEntityResolution> contactResolutions,  int importedCount,  int createdEntitiesCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CsvImportState() when $default != null:
return $default(_that.status,_that.error,_that.step,_that.ledgers,_that.wallets,_that.categories,_that.contacts,_that.defaultLedgerId,_that.defaultWalletId,_that.fileName,_that.parseResult,_that.importableRows,_that.rowErrors,_that.missingLedgers,_that.missingWallets,_that.missingCategories,_that.missingSubcategories,_that.missingContacts,_that.ledgerResolutions,_that.walletResolutions,_that.categoryResolutions,_that.subcategoryResolutions,_that.contactResolutions,_that.importedCount,_that.createdEntitiesCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  CsvImportStep step,  List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  List<Contact> contacts,  String? defaultLedgerId,  String? defaultWalletId,  String? fileName,  CsvImportParseResult? parseResult,  List<CsvImportRawRow> importableRows,  List<CsvImportRowError> rowErrors,  List<CsvMissingLedger> missingLedgers,  List<CsvMissingWallet> missingWallets,  List<CsvMissingCategory> missingCategories,  List<CsvMissingSubcategory> missingSubcategories,  List<CsvMissingContact> missingContacts,  Map<String, CsvEntityResolution> ledgerResolutions,  Map<String, CsvEntityResolution> walletResolutions,  Map<String, CsvEntityResolution> categoryResolutions,  Map<String, CsvEntityResolution> subcategoryResolutions,  Map<String, CsvEntityResolution> contactResolutions,  int importedCount,  int createdEntitiesCount)  $default,) {final _that = this;
switch (_that) {
case _CsvImportState():
return $default(_that.status,_that.error,_that.step,_that.ledgers,_that.wallets,_that.categories,_that.contacts,_that.defaultLedgerId,_that.defaultWalletId,_that.fileName,_that.parseResult,_that.importableRows,_that.rowErrors,_that.missingLedgers,_that.missingWallets,_that.missingCategories,_that.missingSubcategories,_that.missingContacts,_that.ledgerResolutions,_that.walletResolutions,_that.categoryResolutions,_that.subcategoryResolutions,_that.contactResolutions,_that.importedCount,_that.createdEntitiesCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  AppError? error,  CsvImportStep step,  List<Ledger> ledgers,  List<Wallet> wallets,  List<Category> categories,  List<Contact> contacts,  String? defaultLedgerId,  String? defaultWalletId,  String? fileName,  CsvImportParseResult? parseResult,  List<CsvImportRawRow> importableRows,  List<CsvImportRowError> rowErrors,  List<CsvMissingLedger> missingLedgers,  List<CsvMissingWallet> missingWallets,  List<CsvMissingCategory> missingCategories,  List<CsvMissingSubcategory> missingSubcategories,  List<CsvMissingContact> missingContacts,  Map<String, CsvEntityResolution> ledgerResolutions,  Map<String, CsvEntityResolution> walletResolutions,  Map<String, CsvEntityResolution> categoryResolutions,  Map<String, CsvEntityResolution> subcategoryResolutions,  Map<String, CsvEntityResolution> contactResolutions,  int importedCount,  int createdEntitiesCount)?  $default,) {final _that = this;
switch (_that) {
case _CsvImportState() when $default != null:
return $default(_that.status,_that.error,_that.step,_that.ledgers,_that.wallets,_that.categories,_that.contacts,_that.defaultLedgerId,_that.defaultWalletId,_that.fileName,_that.parseResult,_that.importableRows,_that.rowErrors,_that.missingLedgers,_that.missingWallets,_that.missingCategories,_that.missingSubcategories,_that.missingContacts,_that.ledgerResolutions,_that.walletResolutions,_that.categoryResolutions,_that.subcategoryResolutions,_that.contactResolutions,_that.importedCount,_that.createdEntitiesCount);case _:
  return null;

}
}

}

/// @nodoc


class _CsvImportState extends CsvImportState {
  const _CsvImportState({this.status = AppStatus.initial, this.error, this.step = CsvImportStep.selectFile, final  List<Ledger> ledgers = const <Ledger>[], final  List<Wallet> wallets = const <Wallet>[], final  List<Category> categories = const <Category>[], final  List<Contact> contacts = const <Contact>[], this.defaultLedgerId, this.defaultWalletId, this.fileName, this.parseResult, final  List<CsvImportRawRow> importableRows = const <CsvImportRawRow>[], final  List<CsvImportRowError> rowErrors = const <CsvImportRowError>[], final  List<CsvMissingLedger> missingLedgers = const <CsvMissingLedger>[], final  List<CsvMissingWallet> missingWallets = const <CsvMissingWallet>[], final  List<CsvMissingCategory> missingCategories = const <CsvMissingCategory>[], final  List<CsvMissingSubcategory> missingSubcategories = const <CsvMissingSubcategory>[], final  List<CsvMissingContact> missingContacts = const <CsvMissingContact>[], final  Map<String, CsvEntityResolution> ledgerResolutions = const <String, CsvEntityResolution>{}, final  Map<String, CsvEntityResolution> walletResolutions = const <String, CsvEntityResolution>{}, final  Map<String, CsvEntityResolution> categoryResolutions = const <String, CsvEntityResolution>{}, final  Map<String, CsvEntityResolution> subcategoryResolutions = const <String, CsvEntityResolution>{}, final  Map<String, CsvEntityResolution> contactResolutions = const <String, CsvEntityResolution>{}, this.importedCount = 0, this.createdEntitiesCount = 0}): _ledgers = ledgers,_wallets = wallets,_categories = categories,_contacts = contacts,_importableRows = importableRows,_rowErrors = rowErrors,_missingLedgers = missingLedgers,_missingWallets = missingWallets,_missingCategories = missingCategories,_missingSubcategories = missingSubcategories,_missingContacts = missingContacts,_ledgerResolutions = ledgerResolutions,_walletResolutions = walletResolutions,_categoryResolutions = categoryResolutions,_subcategoryResolutions = subcategoryResolutions,_contactResolutions = contactResolutions,super._();
  

/// Status of the most recent asynchronous import operation.
@override@JsonKey() final  AppStatus status;
/// Presentation error emitted when an entity creation or bulk import RPC fails.
@override final  AppError? error;
/// Active wizard step displayed in the dialog.
@override@JsonKey() final  CsvImportStep step;
/// Existing VND ledgers available for matching or mapping.
 final  List<Ledger> _ledgers;
/// Existing VND ledgers available for matching or mapping.
@override@JsonKey() List<Ledger> get ledgers {
  if (_ledgers is EqualUnmodifiableListView) return _ledgers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ledgers);
}

/// Existing active VND wallets available for matching or mapping.
 final  List<Wallet> _wallets;
/// Existing active VND wallets available for matching or mapping.
@override@JsonKey() List<Wallet> get wallets {
  if (_wallets is EqualUnmodifiableListView) return _wallets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_wallets);
}

/// Existing active categories across all user ledgers.
 final  List<Category> _categories;
/// Existing active categories across all user ledgers.
@override@JsonKey() List<Category> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// Existing active contacts available for tagging.
 final  List<Contact> _contacts;
/// Existing active contacts available for tagging.
@override@JsonKey() List<Contact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

/// Default VND ledger ID applied to rows with an empty `sổ cái` cell.
@override final  String? defaultLedgerId;
/// Default VND wallet ID applied to rows with an empty `ví` cell.
@override final  String? defaultWalletId;
/// Selected CSV file name, when loaded.
@override final  String? fileName;
/// Parsed CSV result (valid rows + syntax/validation errors).
@override final  CsvImportParseResult? parseResult;
/// Valid rows that can be imported after checking default ledger/wallet availability.
 final  List<CsvImportRawRow> _importableRows;
/// Valid rows that can be imported after checking default ledger/wallet availability.
@override@JsonKey() List<CsvImportRawRow> get importableRows {
  if (_importableRows is EqualUnmodifiableListView) return _importableRows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_importableRows);
}

/// Combined list of all skipped rows (parse errors + missing default ledger/wallet errors).
 final  List<CsvImportRowError> _rowErrors;
/// Combined list of all skipped rows (parse errors + missing default ledger/wallet errors).
@override@JsonKey() List<CsvImportRowError> get rowErrors {
  if (_rowErrors is EqualUnmodifiableListView) return _rowErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rowErrors);
}

/// Unmatched ledger names requiring user confirmation (create new or map existing).
 final  List<CsvMissingLedger> _missingLedgers;
/// Unmatched ledger names requiring user confirmation (create new or map existing).
@override@JsonKey() List<CsvMissingLedger> get missingLedgers {
  if (_missingLedgers is EqualUnmodifiableListView) return _missingLedgers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingLedgers);
}

/// Unmatched wallet names requiring user confirmation (create new or map existing).
 final  List<CsvMissingWallet> _missingWallets;
/// Unmatched wallet names requiring user confirmation (create new or map existing).
@override@JsonKey() List<CsvMissingWallet> get missingWallets {
  if (_missingWallets is EqualUnmodifiableListView) return _missingWallets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingWallets);
}

/// Unmatched parent categories requiring user confirmation (create new or map existing).
 final  List<CsvMissingCategory> _missingCategories;
/// Unmatched parent categories requiring user confirmation (create new or map existing).
@override@JsonKey() List<CsvMissingCategory> get missingCategories {
  if (_missingCategories is EqualUnmodifiableListView) return _missingCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingCategories);
}

/// Unmatched subcategories requiring user confirmation (create new or map existing).
 final  List<CsvMissingSubcategory> _missingSubcategories;
/// Unmatched subcategories requiring user confirmation (create new or map existing).
@override@JsonKey() List<CsvMissingSubcategory> get missingSubcategories {
  if (_missingSubcategories is EqualUnmodifiableListView) return _missingSubcategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingSubcategories);
}

/// Unmatched contact names requiring user confirmation (create new, map existing, or skip).
 final  List<CsvMissingContact> _missingContacts;
/// Unmatched contact names requiring user confirmation (create new, map existing, or skip).
@override@JsonKey() List<CsvMissingContact> get missingContacts {
  if (_missingContacts is EqualUnmodifiableListView) return _missingContacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_missingContacts);
}

/// User resolutions keyed by [CsvMissingLedger.key].
 final  Map<String, CsvEntityResolution> _ledgerResolutions;
/// User resolutions keyed by [CsvMissingLedger.key].
@override@JsonKey() Map<String, CsvEntityResolution> get ledgerResolutions {
  if (_ledgerResolutions is EqualUnmodifiableMapView) return _ledgerResolutions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_ledgerResolutions);
}

/// User resolutions keyed by [CsvMissingWallet.key].
 final  Map<String, CsvEntityResolution> _walletResolutions;
/// User resolutions keyed by [CsvMissingWallet.key].
@override@JsonKey() Map<String, CsvEntityResolution> get walletResolutions {
  if (_walletResolutions is EqualUnmodifiableMapView) return _walletResolutions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_walletResolutions);
}

/// User resolutions keyed by [CsvMissingCategory.key].
 final  Map<String, CsvEntityResolution> _categoryResolutions;
/// User resolutions keyed by [CsvMissingCategory.key].
@override@JsonKey() Map<String, CsvEntityResolution> get categoryResolutions {
  if (_categoryResolutions is EqualUnmodifiableMapView) return _categoryResolutions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_categoryResolutions);
}

/// User resolutions keyed by [CsvMissingSubcategory.key].
 final  Map<String, CsvEntityResolution> _subcategoryResolutions;
/// User resolutions keyed by [CsvMissingSubcategory.key].
@override@JsonKey() Map<String, CsvEntityResolution> get subcategoryResolutions {
  if (_subcategoryResolutions is EqualUnmodifiableMapView) return _subcategoryResolutions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_subcategoryResolutions);
}

/// User resolutions keyed by [CsvMissingContact.key].
 final  Map<String, CsvEntityResolution> _contactResolutions;
/// User resolutions keyed by [CsvMissingContact.key].
@override@JsonKey() Map<String, CsvEntityResolution> get contactResolutions {
  if (_contactResolutions is EqualUnmodifiableMapView) return _contactResolutions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_contactResolutions);
}

/// Total number of transactions successfully imported after completion.
@override@JsonKey() final  int importedCount;
/// Total number of new entities (ledgers, wallets, categories, contacts) created during import.
@override@JsonKey() final  int createdEntitiesCount;

/// Create a copy of CsvImportState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CsvImportStateCopyWith<_CsvImportState> get copyWith => __$CsvImportStateCopyWithImpl<_CsvImportState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CsvImportState&&const DeepCollectionEquality().equals(other.status, status)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.step, step) || other.step == step)&&const DeepCollectionEquality().equals(other._ledgers, _ledgers)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&(identical(other.defaultLedgerId, defaultLedgerId) || other.defaultLedgerId == defaultLedgerId)&&(identical(other.defaultWalletId, defaultWalletId) || other.defaultWalletId == defaultWalletId)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.parseResult, parseResult) || other.parseResult == parseResult)&&const DeepCollectionEquality().equals(other._importableRows, _importableRows)&&const DeepCollectionEquality().equals(other._rowErrors, _rowErrors)&&const DeepCollectionEquality().equals(other._missingLedgers, _missingLedgers)&&const DeepCollectionEquality().equals(other._missingWallets, _missingWallets)&&const DeepCollectionEquality().equals(other._missingCategories, _missingCategories)&&const DeepCollectionEquality().equals(other._missingSubcategories, _missingSubcategories)&&const DeepCollectionEquality().equals(other._missingContacts, _missingContacts)&&const DeepCollectionEquality().equals(other._ledgerResolutions, _ledgerResolutions)&&const DeepCollectionEquality().equals(other._walletResolutions, _walletResolutions)&&const DeepCollectionEquality().equals(other._categoryResolutions, _categoryResolutions)&&const DeepCollectionEquality().equals(other._subcategoryResolutions, _subcategoryResolutions)&&const DeepCollectionEquality().equals(other._contactResolutions, _contactResolutions)&&(identical(other.importedCount, importedCount) || other.importedCount == importedCount)&&(identical(other.createdEntitiesCount, createdEntitiesCount) || other.createdEntitiesCount == createdEntitiesCount));
}


@override
int get hashCode => Object.hashAll([runtimeType,const DeepCollectionEquality().hash(status),const DeepCollectionEquality().hash(error),step,const DeepCollectionEquality().hash(_ledgers),const DeepCollectionEquality().hash(_wallets),const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_contacts),defaultLedgerId,defaultWalletId,fileName,parseResult,const DeepCollectionEquality().hash(_importableRows),const DeepCollectionEquality().hash(_rowErrors),const DeepCollectionEquality().hash(_missingLedgers),const DeepCollectionEquality().hash(_missingWallets),const DeepCollectionEquality().hash(_missingCategories),const DeepCollectionEquality().hash(_missingSubcategories),const DeepCollectionEquality().hash(_missingContacts),const DeepCollectionEquality().hash(_ledgerResolutions),const DeepCollectionEquality().hash(_walletResolutions),const DeepCollectionEquality().hash(_categoryResolutions),const DeepCollectionEquality().hash(_subcategoryResolutions),const DeepCollectionEquality().hash(_contactResolutions),importedCount,createdEntitiesCount]);

@override
String toString() {
  return 'CsvImportState(status: $status, error: $error, step: $step, ledgers: $ledgers, wallets: $wallets, categories: $categories, contacts: $contacts, defaultLedgerId: $defaultLedgerId, defaultWalletId: $defaultWalletId, fileName: $fileName, parseResult: $parseResult, importableRows: $importableRows, rowErrors: $rowErrors, missingLedgers: $missingLedgers, missingWallets: $missingWallets, missingCategories: $missingCategories, missingSubcategories: $missingSubcategories, missingContacts: $missingContacts, ledgerResolutions: $ledgerResolutions, walletResolutions: $walletResolutions, categoryResolutions: $categoryResolutions, subcategoryResolutions: $subcategoryResolutions, contactResolutions: $contactResolutions, importedCount: $importedCount, createdEntitiesCount: $createdEntitiesCount)';
}


}

/// @nodoc
abstract mixin class _$CsvImportStateCopyWith<$Res> implements $CsvImportStateCopyWith<$Res> {
  factory _$CsvImportStateCopyWith(_CsvImportState value, $Res Function(_CsvImportState) _then) = __$CsvImportStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, AppError? error, CsvImportStep step, List<Ledger> ledgers, List<Wallet> wallets, List<Category> categories, List<Contact> contacts, String? defaultLedgerId, String? defaultWalletId, String? fileName, CsvImportParseResult? parseResult, List<CsvImportRawRow> importableRows, List<CsvImportRowError> rowErrors, List<CsvMissingLedger> missingLedgers, List<CsvMissingWallet> missingWallets, List<CsvMissingCategory> missingCategories, List<CsvMissingSubcategory> missingSubcategories, List<CsvMissingContact> missingContacts, Map<String, CsvEntityResolution> ledgerResolutions, Map<String, CsvEntityResolution> walletResolutions, Map<String, CsvEntityResolution> categoryResolutions, Map<String, CsvEntityResolution> subcategoryResolutions, Map<String, CsvEntityResolution> contactResolutions, int importedCount, int createdEntitiesCount
});




}
/// @nodoc
class __$CsvImportStateCopyWithImpl<$Res>
    implements _$CsvImportStateCopyWith<$Res> {
  __$CsvImportStateCopyWithImpl(this._self, this._then);

  final _CsvImportState _self;
  final $Res Function(_CsvImportState) _then;

/// Create a copy of CsvImportState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = freezed,Object? error = freezed,Object? step = null,Object? ledgers = null,Object? wallets = null,Object? categories = null,Object? contacts = null,Object? defaultLedgerId = freezed,Object? defaultWalletId = freezed,Object? fileName = freezed,Object? parseResult = freezed,Object? importableRows = null,Object? rowErrors = null,Object? missingLedgers = null,Object? missingWallets = null,Object? missingCategories = null,Object? missingSubcategories = null,Object? missingContacts = null,Object? ledgerResolutions = null,Object? walletResolutions = null,Object? categoryResolutions = null,Object? subcategoryResolutions = null,Object? contactResolutions = null,Object? importedCount = null,Object? createdEntitiesCount = null,}) {
  return _then(_CsvImportState(
status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as CsvImportStep,ledgers: null == ledgers ? _self._ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,wallets: null == wallets ? _self._wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,defaultLedgerId: freezed == defaultLedgerId ? _self.defaultLedgerId : defaultLedgerId // ignore: cast_nullable_to_non_nullable
as String?,defaultWalletId: freezed == defaultWalletId ? _self.defaultWalletId : defaultWalletId // ignore: cast_nullable_to_non_nullable
as String?,fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,parseResult: freezed == parseResult ? _self.parseResult : parseResult // ignore: cast_nullable_to_non_nullable
as CsvImportParseResult?,importableRows: null == importableRows ? _self._importableRows : importableRows // ignore: cast_nullable_to_non_nullable
as List<CsvImportRawRow>,rowErrors: null == rowErrors ? _self._rowErrors : rowErrors // ignore: cast_nullable_to_non_nullable
as List<CsvImportRowError>,missingLedgers: null == missingLedgers ? _self._missingLedgers : missingLedgers // ignore: cast_nullable_to_non_nullable
as List<CsvMissingLedger>,missingWallets: null == missingWallets ? _self._missingWallets : missingWallets // ignore: cast_nullable_to_non_nullable
as List<CsvMissingWallet>,missingCategories: null == missingCategories ? _self._missingCategories : missingCategories // ignore: cast_nullable_to_non_nullable
as List<CsvMissingCategory>,missingSubcategories: null == missingSubcategories ? _self._missingSubcategories : missingSubcategories // ignore: cast_nullable_to_non_nullable
as List<CsvMissingSubcategory>,missingContacts: null == missingContacts ? _self._missingContacts : missingContacts // ignore: cast_nullable_to_non_nullable
as List<CsvMissingContact>,ledgerResolutions: null == ledgerResolutions ? _self._ledgerResolutions : ledgerResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,walletResolutions: null == walletResolutions ? _self._walletResolutions : walletResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,categoryResolutions: null == categoryResolutions ? _self._categoryResolutions : categoryResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,subcategoryResolutions: null == subcategoryResolutions ? _self._subcategoryResolutions : subcategoryResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,contactResolutions: null == contactResolutions ? _self._contactResolutions : contactResolutions // ignore: cast_nullable_to_non_nullable
as Map<String, CsvEntityResolution>,importedCount: null == importedCount ? _self.importedCount : importedCount // ignore: cast_nullable_to_non_nullable
as int,createdEntitiesCount: null == createdEntitiesCount ? _self.createdEntitiesCount : createdEntitiesCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
