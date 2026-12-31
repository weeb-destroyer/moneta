// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ledger_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LedgerEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LedgerEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LedgerEvent()';
}


}

/// @nodoc
class $LedgerEventCopyWith<$Res>  {
$LedgerEventCopyWith(LedgerEvent _, $Res Function(LedgerEvent) __);
}


/// Adds pattern-matching-related methods to [LedgerEvent].
extension LedgerEventPatterns on LedgerEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _LedgerStarted value)?  started,TResult Function( _LedgerRetryRequested value)?  retryRequested,TResult Function( _LedgerRefreshed value)?  refreshed,TResult Function( _LedgerSelected value)?  ledgerSelected,TResult Function( _LedgerMonthChanged value)?  monthChanged,TResult Function( _LedgerDateBasisChanged value)?  dateBasisChanged,TResult Function( _LedgerSearchQueryChanged value)?  searchQueryChanged,TResult Function( _LedgerWalletFilterChanged value)?  walletFilterChanged,TResult Function( _LedgerCategoryFilterChanged value)?  categoryFilterChanged,TResult Function( _LedgerFiltersCleared value)?  filtersCleared,TResult Function( _LedgerTransactionCreated value)?  transactionCreated,TResult Function( _LedgerTransactionUpdated value)?  transactionUpdated,TResult Function( _LedgerTransactionDeleted value)?  transactionDeleted,TResult Function( _LedgerTransactionMovedToTopOfDay value)?  transactionMovedToTopOfDay,TResult Function( _LedgerContactCreated value)?  contactCreated,TResult Function( _LedgerSplitParticipantsRequested value)?  splitParticipantsRequested,TResult Function( _LedgerSplitExpenseCreated value)?  splitExpenseCreated,TResult Function( _LedgerSplitExpenseUpdated value)?  splitExpenseUpdated,TResult Function( _LedgerSplitExpenseDeleted value)?  splitExpenseDeleted,TResult Function( _LedgerLendingDebtCreated value)?  lendingDebtCreated,TResult Function( _LedgerRecentTransactionsRequested value)?  recentTransactionsRequested,TResult Function( _LedgerOverviewLedgerSelected value)?  overviewLedgerSelected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LedgerStarted() when started != null:
return started(_that);case _LedgerRetryRequested() when retryRequested != null:
return retryRequested(_that);case _LedgerRefreshed() when refreshed != null:
return refreshed(_that);case _LedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that);case _LedgerMonthChanged() when monthChanged != null:
return monthChanged(_that);case _LedgerDateBasisChanged() when dateBasisChanged != null:
return dateBasisChanged(_that);case _LedgerSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case _LedgerWalletFilterChanged() when walletFilterChanged != null:
return walletFilterChanged(_that);case _LedgerCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that);case _LedgerFiltersCleared() when filtersCleared != null:
return filtersCleared(_that);case _LedgerTransactionCreated() when transactionCreated != null:
return transactionCreated(_that);case _LedgerTransactionUpdated() when transactionUpdated != null:
return transactionUpdated(_that);case _LedgerTransactionDeleted() when transactionDeleted != null:
return transactionDeleted(_that);case _LedgerTransactionMovedToTopOfDay() when transactionMovedToTopOfDay != null:
return transactionMovedToTopOfDay(_that);case _LedgerContactCreated() when contactCreated != null:
return contactCreated(_that);case _LedgerSplitParticipantsRequested() when splitParticipantsRequested != null:
return splitParticipantsRequested(_that);case _LedgerSplitExpenseCreated() when splitExpenseCreated != null:
return splitExpenseCreated(_that);case _LedgerSplitExpenseUpdated() when splitExpenseUpdated != null:
return splitExpenseUpdated(_that);case _LedgerSplitExpenseDeleted() when splitExpenseDeleted != null:
return splitExpenseDeleted(_that);case _LedgerLendingDebtCreated() when lendingDebtCreated != null:
return lendingDebtCreated(_that);case _LedgerRecentTransactionsRequested() when recentTransactionsRequested != null:
return recentTransactionsRequested(_that);case _LedgerOverviewLedgerSelected() when overviewLedgerSelected != null:
return overviewLedgerSelected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _LedgerStarted value)  started,required TResult Function( _LedgerRetryRequested value)  retryRequested,required TResult Function( _LedgerRefreshed value)  refreshed,required TResult Function( _LedgerSelected value)  ledgerSelected,required TResult Function( _LedgerMonthChanged value)  monthChanged,required TResult Function( _LedgerDateBasisChanged value)  dateBasisChanged,required TResult Function( _LedgerSearchQueryChanged value)  searchQueryChanged,required TResult Function( _LedgerWalletFilterChanged value)  walletFilterChanged,required TResult Function( _LedgerCategoryFilterChanged value)  categoryFilterChanged,required TResult Function( _LedgerFiltersCleared value)  filtersCleared,required TResult Function( _LedgerTransactionCreated value)  transactionCreated,required TResult Function( _LedgerTransactionUpdated value)  transactionUpdated,required TResult Function( _LedgerTransactionDeleted value)  transactionDeleted,required TResult Function( _LedgerTransactionMovedToTopOfDay value)  transactionMovedToTopOfDay,required TResult Function( _LedgerContactCreated value)  contactCreated,required TResult Function( _LedgerSplitParticipantsRequested value)  splitParticipantsRequested,required TResult Function( _LedgerSplitExpenseCreated value)  splitExpenseCreated,required TResult Function( _LedgerSplitExpenseUpdated value)  splitExpenseUpdated,required TResult Function( _LedgerSplitExpenseDeleted value)  splitExpenseDeleted,required TResult Function( _LedgerLendingDebtCreated value)  lendingDebtCreated,required TResult Function( _LedgerRecentTransactionsRequested value)  recentTransactionsRequested,required TResult Function( _LedgerOverviewLedgerSelected value)  overviewLedgerSelected,}){
final _that = this;
switch (_that) {
case _LedgerStarted():
return started(_that);case _LedgerRetryRequested():
return retryRequested(_that);case _LedgerRefreshed():
return refreshed(_that);case _LedgerSelected():
return ledgerSelected(_that);case _LedgerMonthChanged():
return monthChanged(_that);case _LedgerDateBasisChanged():
return dateBasisChanged(_that);case _LedgerSearchQueryChanged():
return searchQueryChanged(_that);case _LedgerWalletFilterChanged():
return walletFilterChanged(_that);case _LedgerCategoryFilterChanged():
return categoryFilterChanged(_that);case _LedgerFiltersCleared():
return filtersCleared(_that);case _LedgerTransactionCreated():
return transactionCreated(_that);case _LedgerTransactionUpdated():
return transactionUpdated(_that);case _LedgerTransactionDeleted():
return transactionDeleted(_that);case _LedgerTransactionMovedToTopOfDay():
return transactionMovedToTopOfDay(_that);case _LedgerContactCreated():
return contactCreated(_that);case _LedgerSplitParticipantsRequested():
return splitParticipantsRequested(_that);case _LedgerSplitExpenseCreated():
return splitExpenseCreated(_that);case _LedgerSplitExpenseUpdated():
return splitExpenseUpdated(_that);case _LedgerSplitExpenseDeleted():
return splitExpenseDeleted(_that);case _LedgerLendingDebtCreated():
return lendingDebtCreated(_that);case _LedgerRecentTransactionsRequested():
return recentTransactionsRequested(_that);case _LedgerOverviewLedgerSelected():
return overviewLedgerSelected(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _LedgerStarted value)?  started,TResult? Function( _LedgerRetryRequested value)?  retryRequested,TResult? Function( _LedgerRefreshed value)?  refreshed,TResult? Function( _LedgerSelected value)?  ledgerSelected,TResult? Function( _LedgerMonthChanged value)?  monthChanged,TResult? Function( _LedgerDateBasisChanged value)?  dateBasisChanged,TResult? Function( _LedgerSearchQueryChanged value)?  searchQueryChanged,TResult? Function( _LedgerWalletFilterChanged value)?  walletFilterChanged,TResult? Function( _LedgerCategoryFilterChanged value)?  categoryFilterChanged,TResult? Function( _LedgerFiltersCleared value)?  filtersCleared,TResult? Function( _LedgerTransactionCreated value)?  transactionCreated,TResult? Function( _LedgerTransactionUpdated value)?  transactionUpdated,TResult? Function( _LedgerTransactionDeleted value)?  transactionDeleted,TResult? Function( _LedgerTransactionMovedToTopOfDay value)?  transactionMovedToTopOfDay,TResult? Function( _LedgerContactCreated value)?  contactCreated,TResult? Function( _LedgerSplitParticipantsRequested value)?  splitParticipantsRequested,TResult? Function( _LedgerSplitExpenseCreated value)?  splitExpenseCreated,TResult? Function( _LedgerSplitExpenseUpdated value)?  splitExpenseUpdated,TResult? Function( _LedgerSplitExpenseDeleted value)?  splitExpenseDeleted,TResult? Function( _LedgerLendingDebtCreated value)?  lendingDebtCreated,TResult? Function( _LedgerRecentTransactionsRequested value)?  recentTransactionsRequested,TResult? Function( _LedgerOverviewLedgerSelected value)?  overviewLedgerSelected,}){
final _that = this;
switch (_that) {
case _LedgerStarted() when started != null:
return started(_that);case _LedgerRetryRequested() when retryRequested != null:
return retryRequested(_that);case _LedgerRefreshed() when refreshed != null:
return refreshed(_that);case _LedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that);case _LedgerMonthChanged() when monthChanged != null:
return monthChanged(_that);case _LedgerDateBasisChanged() when dateBasisChanged != null:
return dateBasisChanged(_that);case _LedgerSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that);case _LedgerWalletFilterChanged() when walletFilterChanged != null:
return walletFilterChanged(_that);case _LedgerCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that);case _LedgerFiltersCleared() when filtersCleared != null:
return filtersCleared(_that);case _LedgerTransactionCreated() when transactionCreated != null:
return transactionCreated(_that);case _LedgerTransactionUpdated() when transactionUpdated != null:
return transactionUpdated(_that);case _LedgerTransactionDeleted() when transactionDeleted != null:
return transactionDeleted(_that);case _LedgerTransactionMovedToTopOfDay() when transactionMovedToTopOfDay != null:
return transactionMovedToTopOfDay(_that);case _LedgerContactCreated() when contactCreated != null:
return contactCreated(_that);case _LedgerSplitParticipantsRequested() when splitParticipantsRequested != null:
return splitParticipantsRequested(_that);case _LedgerSplitExpenseCreated() when splitExpenseCreated != null:
return splitExpenseCreated(_that);case _LedgerSplitExpenseUpdated() when splitExpenseUpdated != null:
return splitExpenseUpdated(_that);case _LedgerSplitExpenseDeleted() when splitExpenseDeleted != null:
return splitExpenseDeleted(_that);case _LedgerLendingDebtCreated() when lendingDebtCreated != null:
return lendingDebtCreated(_that);case _LedgerRecentTransactionsRequested() when recentTransactionsRequested != null:
return recentTransactionsRequested(_that);case _LedgerOverviewLedgerSelected() when overviewLedgerSelected != null:
return overviewLedgerSelected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( LedgerMonth? initialMonth)?  started,TResult Function()?  retryRequested,TResult Function()?  refreshed,TResult Function( String? ledgerId)?  ledgerSelected,TResult Function( LedgerMonth month)?  monthChanged,TResult Function( TransactionDateBasis dateBasis)?  dateBasisChanged,TResult Function( String query)?  searchQueryChanged,TResult Function( String? walletId)?  walletFilterChanged,TResult Function( String? categoryId)?  categoryFilterChanged,TResult Function()?  filtersCleared,TResult Function( String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  transactionCreated,TResult Function( String id,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  transactionUpdated,TResult Function( String id)?  transactionDeleted,TResult Function( Transaction transaction)?  transactionMovedToTopOfDay,TResult Function( String name)?  contactCreated,TResult Function( String transactionId)?  splitParticipantsRequested,TResult Function( String ledgerId,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  String categoryId,  int myAmountMinor,  String currencyCode,  double exchangeRate,  int baseMyAmountMinor,  String title,  List<SplitExpenseShareInput> splits,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  splitExpenseCreated,TResult Function( String id,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  String categoryId,  int myAmountMinor,  String currencyCode,  double exchangeRate,  int baseMyAmountMinor,  List<SplitExpenseShareInput> splits,  String? title,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  splitExpenseUpdated,TResult Function( String transactionId)?  splitExpenseDeleted,TResult Function( String ledgerId,  String walletId,  DateTime transactedAt,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String title,  String? contactId,  String? note)?  lendingDebtCreated,TResult Function()?  recentTransactionsRequested,TResult Function( String? ledgerId)?  overviewLedgerSelected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LedgerStarted() when started != null:
return started(_that.initialMonth);case _LedgerRetryRequested() when retryRequested != null:
return retryRequested();case _LedgerRefreshed() when refreshed != null:
return refreshed();case _LedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that.ledgerId);case _LedgerMonthChanged() when monthChanged != null:
return monthChanged(_that.month);case _LedgerDateBasisChanged() when dateBasisChanged != null:
return dateBasisChanged(_that.dateBasis);case _LedgerSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case _LedgerWalletFilterChanged() when walletFilterChanged != null:
return walletFilterChanged(_that.walletId);case _LedgerCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that.categoryId);case _LedgerFiltersCleared() when filtersCleared != null:
return filtersCleared();case _LedgerTransactionCreated() when transactionCreated != null:
return transactionCreated(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerTransactionUpdated() when transactionUpdated != null:
return transactionUpdated(_that.id,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerTransactionDeleted() when transactionDeleted != null:
return transactionDeleted(_that.id);case _LedgerTransactionMovedToTopOfDay() when transactionMovedToTopOfDay != null:
return transactionMovedToTopOfDay(_that.transaction);case _LedgerContactCreated() when contactCreated != null:
return contactCreated(_that.name);case _LedgerSplitParticipantsRequested() when splitParticipantsRequested != null:
return splitParticipantsRequested(_that.transactionId);case _LedgerSplitExpenseCreated() when splitExpenseCreated != null:
return splitExpenseCreated(_that.ledgerId,_that.transactedAt,_that.incurredAt,_that.walletId,_that.categoryId,_that.myAmountMinor,_that.currencyCode,_that.exchangeRate,_that.baseMyAmountMinor,_that.title,_that.splits,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerSplitExpenseUpdated() when splitExpenseUpdated != null:
return splitExpenseUpdated(_that.id,_that.transactedAt,_that.incurredAt,_that.walletId,_that.categoryId,_that.myAmountMinor,_that.currencyCode,_that.exchangeRate,_that.baseMyAmountMinor,_that.splits,_that.title,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerSplitExpenseDeleted() when splitExpenseDeleted != null:
return splitExpenseDeleted(_that.transactionId);case _LedgerLendingDebtCreated() when lendingDebtCreated != null:
return lendingDebtCreated(_that.ledgerId,_that.walletId,_that.transactedAt,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.title,_that.contactId,_that.note);case _LedgerRecentTransactionsRequested() when recentTransactionsRequested != null:
return recentTransactionsRequested();case _LedgerOverviewLedgerSelected() when overviewLedgerSelected != null:
return overviewLedgerSelected(_that.ledgerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( LedgerMonth? initialMonth)  started,required TResult Function()  retryRequested,required TResult Function()  refreshed,required TResult Function( String? ledgerId)  ledgerSelected,required TResult Function( LedgerMonth month)  monthChanged,required TResult Function( TransactionDateBasis dateBasis)  dateBasisChanged,required TResult Function( String query)  searchQueryChanged,required TResult Function( String? walletId)  walletFilterChanged,required TResult Function( String? categoryId)  categoryFilterChanged,required TResult Function()  filtersCleared,required TResult Function( String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)  transactionCreated,required TResult Function( String id,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)  transactionUpdated,required TResult Function( String id)  transactionDeleted,required TResult Function( Transaction transaction)  transactionMovedToTopOfDay,required TResult Function( String name)  contactCreated,required TResult Function( String transactionId)  splitParticipantsRequested,required TResult Function( String ledgerId,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  String categoryId,  int myAmountMinor,  String currencyCode,  double exchangeRate,  int baseMyAmountMinor,  String title,  List<SplitExpenseShareInput> splits,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)  splitExpenseCreated,required TResult Function( String id,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  String categoryId,  int myAmountMinor,  String currencyCode,  double exchangeRate,  int baseMyAmountMinor,  List<SplitExpenseShareInput> splits,  String? title,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)  splitExpenseUpdated,required TResult Function( String transactionId)  splitExpenseDeleted,required TResult Function( String ledgerId,  String walletId,  DateTime transactedAt,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String title,  String? contactId,  String? note)  lendingDebtCreated,required TResult Function()  recentTransactionsRequested,required TResult Function( String? ledgerId)  overviewLedgerSelected,}) {final _that = this;
switch (_that) {
case _LedgerStarted():
return started(_that.initialMonth);case _LedgerRetryRequested():
return retryRequested();case _LedgerRefreshed():
return refreshed();case _LedgerSelected():
return ledgerSelected(_that.ledgerId);case _LedgerMonthChanged():
return monthChanged(_that.month);case _LedgerDateBasisChanged():
return dateBasisChanged(_that.dateBasis);case _LedgerSearchQueryChanged():
return searchQueryChanged(_that.query);case _LedgerWalletFilterChanged():
return walletFilterChanged(_that.walletId);case _LedgerCategoryFilterChanged():
return categoryFilterChanged(_that.categoryId);case _LedgerFiltersCleared():
return filtersCleared();case _LedgerTransactionCreated():
return transactionCreated(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerTransactionUpdated():
return transactionUpdated(_that.id,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerTransactionDeleted():
return transactionDeleted(_that.id);case _LedgerTransactionMovedToTopOfDay():
return transactionMovedToTopOfDay(_that.transaction);case _LedgerContactCreated():
return contactCreated(_that.name);case _LedgerSplitParticipantsRequested():
return splitParticipantsRequested(_that.transactionId);case _LedgerSplitExpenseCreated():
return splitExpenseCreated(_that.ledgerId,_that.transactedAt,_that.incurredAt,_that.walletId,_that.categoryId,_that.myAmountMinor,_that.currencyCode,_that.exchangeRate,_that.baseMyAmountMinor,_that.title,_that.splits,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerSplitExpenseUpdated():
return splitExpenseUpdated(_that.id,_that.transactedAt,_that.incurredAt,_that.walletId,_that.categoryId,_that.myAmountMinor,_that.currencyCode,_that.exchangeRate,_that.baseMyAmountMinor,_that.splits,_that.title,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerSplitExpenseDeleted():
return splitExpenseDeleted(_that.transactionId);case _LedgerLendingDebtCreated():
return lendingDebtCreated(_that.ledgerId,_that.walletId,_that.transactedAt,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.title,_that.contactId,_that.note);case _LedgerRecentTransactionsRequested():
return recentTransactionsRequested();case _LedgerOverviewLedgerSelected():
return overviewLedgerSelected(_that.ledgerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( LedgerMonth? initialMonth)?  started,TResult? Function()?  retryRequested,TResult? Function()?  refreshed,TResult? Function( String? ledgerId)?  ledgerSelected,TResult? Function( LedgerMonth month)?  monthChanged,TResult? Function( TransactionDateBasis dateBasis)?  dateBasisChanged,TResult? Function( String query)?  searchQueryChanged,TResult? Function( String? walletId)?  walletFilterChanged,TResult? Function( String? categoryId)?  categoryFilterChanged,TResult? Function()?  filtersCleared,TResult? Function( String ledgerId,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  transactionCreated,TResult? Function( String id,  TransactionType type,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String? categoryId,  String? destinationWalletId,  int? destinationAmountMinor,  String? destinationCurrencyCode,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  transactionUpdated,TResult? Function( String id)?  transactionDeleted,TResult? Function( Transaction transaction)?  transactionMovedToTopOfDay,TResult? Function( String name)?  contactCreated,TResult? Function( String transactionId)?  splitParticipantsRequested,TResult? Function( String ledgerId,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  String categoryId,  int myAmountMinor,  String currencyCode,  double exchangeRate,  int baseMyAmountMinor,  String title,  List<SplitExpenseShareInput> splits,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  splitExpenseCreated,TResult? Function( String id,  DateTime transactedAt,  DateTime incurredAt,  String walletId,  String categoryId,  int myAmountMinor,  String currencyCode,  double exchangeRate,  int baseMyAmountMinor,  List<SplitExpenseShareInput> splits,  String? title,  String? description,  String? note,  List<String> contactIds,  DateTime? reminderAt,  String? reminderTitle)?  splitExpenseUpdated,TResult? Function( String transactionId)?  splitExpenseDeleted,TResult? Function( String ledgerId,  String walletId,  DateTime transactedAt,  int amountMinor,  String currencyCode,  double exchangeRate,  int baseAmountMinor,  String title,  String? contactId,  String? note)?  lendingDebtCreated,TResult? Function()?  recentTransactionsRequested,TResult? Function( String? ledgerId)?  overviewLedgerSelected,}) {final _that = this;
switch (_that) {
case _LedgerStarted() when started != null:
return started(_that.initialMonth);case _LedgerRetryRequested() when retryRequested != null:
return retryRequested();case _LedgerRefreshed() when refreshed != null:
return refreshed();case _LedgerSelected() when ledgerSelected != null:
return ledgerSelected(_that.ledgerId);case _LedgerMonthChanged() when monthChanged != null:
return monthChanged(_that.month);case _LedgerDateBasisChanged() when dateBasisChanged != null:
return dateBasisChanged(_that.dateBasis);case _LedgerSearchQueryChanged() when searchQueryChanged != null:
return searchQueryChanged(_that.query);case _LedgerWalletFilterChanged() when walletFilterChanged != null:
return walletFilterChanged(_that.walletId);case _LedgerCategoryFilterChanged() when categoryFilterChanged != null:
return categoryFilterChanged(_that.categoryId);case _LedgerFiltersCleared() when filtersCleared != null:
return filtersCleared();case _LedgerTransactionCreated() when transactionCreated != null:
return transactionCreated(_that.ledgerId,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerTransactionUpdated() when transactionUpdated != null:
return transactionUpdated(_that.id,_that.type,_that.transactedAt,_that.incurredAt,_that.walletId,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.categoryId,_that.destinationWalletId,_that.destinationAmountMinor,_that.destinationCurrencyCode,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerTransactionDeleted() when transactionDeleted != null:
return transactionDeleted(_that.id);case _LedgerTransactionMovedToTopOfDay() when transactionMovedToTopOfDay != null:
return transactionMovedToTopOfDay(_that.transaction);case _LedgerContactCreated() when contactCreated != null:
return contactCreated(_that.name);case _LedgerSplitParticipantsRequested() when splitParticipantsRequested != null:
return splitParticipantsRequested(_that.transactionId);case _LedgerSplitExpenseCreated() when splitExpenseCreated != null:
return splitExpenseCreated(_that.ledgerId,_that.transactedAt,_that.incurredAt,_that.walletId,_that.categoryId,_that.myAmountMinor,_that.currencyCode,_that.exchangeRate,_that.baseMyAmountMinor,_that.title,_that.splits,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerSplitExpenseUpdated() when splitExpenseUpdated != null:
return splitExpenseUpdated(_that.id,_that.transactedAt,_that.incurredAt,_that.walletId,_that.categoryId,_that.myAmountMinor,_that.currencyCode,_that.exchangeRate,_that.baseMyAmountMinor,_that.splits,_that.title,_that.description,_that.note,_that.contactIds,_that.reminderAt,_that.reminderTitle);case _LedgerSplitExpenseDeleted() when splitExpenseDeleted != null:
return splitExpenseDeleted(_that.transactionId);case _LedgerLendingDebtCreated() when lendingDebtCreated != null:
return lendingDebtCreated(_that.ledgerId,_that.walletId,_that.transactedAt,_that.amountMinor,_that.currencyCode,_that.exchangeRate,_that.baseAmountMinor,_that.title,_that.contactId,_that.note);case _LedgerRecentTransactionsRequested() when recentTransactionsRequested != null:
return recentTransactionsRequested();case _LedgerOverviewLedgerSelected() when overviewLedgerSelected != null:
return overviewLedgerSelected(_that.ledgerId);case _:
  return null;

}
}

}

/// @nodoc


class _LedgerStarted implements LedgerEvent {
  const _LedgerStarted({this.initialMonth});
  

 final  LedgerMonth? initialMonth;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerStartedCopyWith<_LedgerStarted> get copyWith => __$LedgerStartedCopyWithImpl<_LedgerStarted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerStarted&&(identical(other.initialMonth, initialMonth) || other.initialMonth == initialMonth));
}


@override
int get hashCode => Object.hash(runtimeType,initialMonth);

@override
String toString() {
  return 'LedgerEvent.started(initialMonth: $initialMonth)';
}


}

/// @nodoc
abstract mixin class _$LedgerStartedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerStartedCopyWith(_LedgerStarted value, $Res Function(_LedgerStarted) _then) = __$LedgerStartedCopyWithImpl;
@useResult
$Res call({
 LedgerMonth? initialMonth
});




}
/// @nodoc
class __$LedgerStartedCopyWithImpl<$Res>
    implements _$LedgerStartedCopyWith<$Res> {
  __$LedgerStartedCopyWithImpl(this._self, this._then);

  final _LedgerStarted _self;
  final $Res Function(_LedgerStarted) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? initialMonth = freezed,}) {
  return _then(_LedgerStarted(
initialMonth: freezed == initialMonth ? _self.initialMonth : initialMonth // ignore: cast_nullable_to_non_nullable
as LedgerMonth?,
  ));
}


}

/// @nodoc


class _LedgerRetryRequested implements LedgerEvent {
  const _LedgerRetryRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerRetryRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LedgerEvent.retryRequested()';
}


}




/// @nodoc


class _LedgerRefreshed implements LedgerEvent {
  const _LedgerRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LedgerEvent.refreshed()';
}


}




/// @nodoc


class _LedgerSelected implements LedgerEvent {
  const _LedgerSelected(this.ledgerId);
  

 final  String? ledgerId;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerSelectedCopyWith<_LedgerSelected> get copyWith => __$LedgerSelectedCopyWithImpl<_LedgerSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerSelected&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId);

@override
String toString() {
  return 'LedgerEvent.ledgerSelected(ledgerId: $ledgerId)';
}


}

/// @nodoc
abstract mixin class _$LedgerSelectedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerSelectedCopyWith(_LedgerSelected value, $Res Function(_LedgerSelected) _then) = __$LedgerSelectedCopyWithImpl;
@useResult
$Res call({
 String? ledgerId
});




}
/// @nodoc
class __$LedgerSelectedCopyWithImpl<$Res>
    implements _$LedgerSelectedCopyWith<$Res> {
  __$LedgerSelectedCopyWithImpl(this._self, this._then);

  final _LedgerSelected _self;
  final $Res Function(_LedgerSelected) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = freezed,}) {
  return _then(_LedgerSelected(
freezed == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerMonthChanged implements LedgerEvent {
  const _LedgerMonthChanged(this.month);
  

 final  LedgerMonth month;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerMonthChangedCopyWith<_LedgerMonthChanged> get copyWith => __$LedgerMonthChangedCopyWithImpl<_LedgerMonthChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerMonthChanged&&(identical(other.month, month) || other.month == month));
}


@override
int get hashCode => Object.hash(runtimeType,month);

@override
String toString() {
  return 'LedgerEvent.monthChanged(month: $month)';
}


}

/// @nodoc
abstract mixin class _$LedgerMonthChangedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerMonthChangedCopyWith(_LedgerMonthChanged value, $Res Function(_LedgerMonthChanged) _then) = __$LedgerMonthChangedCopyWithImpl;
@useResult
$Res call({
 LedgerMonth month
});




}
/// @nodoc
class __$LedgerMonthChangedCopyWithImpl<$Res>
    implements _$LedgerMonthChangedCopyWith<$Res> {
  __$LedgerMonthChangedCopyWithImpl(this._self, this._then);

  final _LedgerMonthChanged _self;
  final $Res Function(_LedgerMonthChanged) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? month = null,}) {
  return _then(_LedgerMonthChanged(
null == month ? _self.month : month // ignore: cast_nullable_to_non_nullable
as LedgerMonth,
  ));
}


}

/// @nodoc


class _LedgerDateBasisChanged implements LedgerEvent {
  const _LedgerDateBasisChanged(this.dateBasis);
  

 final  TransactionDateBasis dateBasis;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerDateBasisChangedCopyWith<_LedgerDateBasisChanged> get copyWith => __$LedgerDateBasisChangedCopyWithImpl<_LedgerDateBasisChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerDateBasisChanged&&(identical(other.dateBasis, dateBasis) || other.dateBasis == dateBasis));
}


@override
int get hashCode => Object.hash(runtimeType,dateBasis);

@override
String toString() {
  return 'LedgerEvent.dateBasisChanged(dateBasis: $dateBasis)';
}


}

/// @nodoc
abstract mixin class _$LedgerDateBasisChangedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerDateBasisChangedCopyWith(_LedgerDateBasisChanged value, $Res Function(_LedgerDateBasisChanged) _then) = __$LedgerDateBasisChangedCopyWithImpl;
@useResult
$Res call({
 TransactionDateBasis dateBasis
});




}
/// @nodoc
class __$LedgerDateBasisChangedCopyWithImpl<$Res>
    implements _$LedgerDateBasisChangedCopyWith<$Res> {
  __$LedgerDateBasisChangedCopyWithImpl(this._self, this._then);

  final _LedgerDateBasisChanged _self;
  final $Res Function(_LedgerDateBasisChanged) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dateBasis = null,}) {
  return _then(_LedgerDateBasisChanged(
null == dateBasis ? _self.dateBasis : dateBasis // ignore: cast_nullable_to_non_nullable
as TransactionDateBasis,
  ));
}


}

/// @nodoc


class _LedgerSearchQueryChanged implements LedgerEvent {
  const _LedgerSearchQueryChanged(this.query);
  

 final  String query;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerSearchQueryChangedCopyWith<_LedgerSearchQueryChanged> get copyWith => __$LedgerSearchQueryChangedCopyWithImpl<_LedgerSearchQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString() {
  return 'LedgerEvent.searchQueryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class _$LedgerSearchQueryChangedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerSearchQueryChangedCopyWith(_LedgerSearchQueryChanged value, $Res Function(_LedgerSearchQueryChanged) _then) = __$LedgerSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class __$LedgerSearchQueryChangedCopyWithImpl<$Res>
    implements _$LedgerSearchQueryChangedCopyWith<$Res> {
  __$LedgerSearchQueryChangedCopyWithImpl(this._self, this._then);

  final _LedgerSearchQueryChanged _self;
  final $Res Function(_LedgerSearchQueryChanged) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(_LedgerSearchQueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LedgerWalletFilterChanged implements LedgerEvent {
  const _LedgerWalletFilterChanged(this.walletId);
  

 final  String? walletId;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerWalletFilterChangedCopyWith<_LedgerWalletFilterChanged> get copyWith => __$LedgerWalletFilterChangedCopyWithImpl<_LedgerWalletFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerWalletFilterChanged&&(identical(other.walletId, walletId) || other.walletId == walletId));
}


@override
int get hashCode => Object.hash(runtimeType,walletId);

@override
String toString() {
  return 'LedgerEvent.walletFilterChanged(walletId: $walletId)';
}


}

/// @nodoc
abstract mixin class _$LedgerWalletFilterChangedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerWalletFilterChangedCopyWith(_LedgerWalletFilterChanged value, $Res Function(_LedgerWalletFilterChanged) _then) = __$LedgerWalletFilterChangedCopyWithImpl;
@useResult
$Res call({
 String? walletId
});




}
/// @nodoc
class __$LedgerWalletFilterChangedCopyWithImpl<$Res>
    implements _$LedgerWalletFilterChangedCopyWith<$Res> {
  __$LedgerWalletFilterChangedCopyWithImpl(this._self, this._then);

  final _LedgerWalletFilterChanged _self;
  final $Res Function(_LedgerWalletFilterChanged) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? walletId = freezed,}) {
  return _then(_LedgerWalletFilterChanged(
freezed == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerCategoryFilterChanged implements LedgerEvent {
  const _LedgerCategoryFilterChanged(this.categoryId);
  

 final  String? categoryId;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerCategoryFilterChangedCopyWith<_LedgerCategoryFilterChanged> get copyWith => __$LedgerCategoryFilterChangedCopyWithImpl<_LedgerCategoryFilterChanged>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerCategoryFilterChanged&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId);

@override
String toString() {
  return 'LedgerEvent.categoryFilterChanged(categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class _$LedgerCategoryFilterChangedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerCategoryFilterChangedCopyWith(_LedgerCategoryFilterChanged value, $Res Function(_LedgerCategoryFilterChanged) _then) = __$LedgerCategoryFilterChangedCopyWithImpl;
@useResult
$Res call({
 String? categoryId
});




}
/// @nodoc
class __$LedgerCategoryFilterChangedCopyWithImpl<$Res>
    implements _$LedgerCategoryFilterChangedCopyWith<$Res> {
  __$LedgerCategoryFilterChangedCopyWithImpl(this._self, this._then);

  final _LedgerCategoryFilterChanged _self;
  final $Res Function(_LedgerCategoryFilterChanged) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = freezed,}) {
  return _then(_LedgerCategoryFilterChanged(
freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerFiltersCleared implements LedgerEvent {
  const _LedgerFiltersCleared();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerFiltersCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LedgerEvent.filtersCleared()';
}


}




/// @nodoc


class _LedgerTransactionCreated implements LedgerEvent {
  const _LedgerTransactionCreated({required this.ledgerId, required this.type, required this.transactedAt, required this.incurredAt, required this.walletId, required this.amountMinor, required this.currencyCode, required this.exchangeRate, required this.baseAmountMinor, this.categoryId, this.destinationWalletId, this.destinationAmountMinor, this.destinationCurrencyCode, this.description, this.note, final  List<String> contactIds = const <String>[], this.reminderAt, this.reminderTitle}): _contactIds = contactIds;
  

 final  String ledgerId;
 final  TransactionType type;
 final  DateTime transactedAt;
 final  DateTime incurredAt;
 final  String walletId;
 final  int amountMinor;
 final  String currencyCode;
 final  double exchangeRate;
 final  int baseAmountMinor;
 final  String? categoryId;
 final  String? destinationWalletId;
 final  int? destinationAmountMinor;
 final  String? destinationCurrencyCode;
 final  String? description;
 final  String? note;
 final  List<String> _contactIds;
@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

 final  DateTime? reminderAt;
 final  String? reminderTitle;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerTransactionCreatedCopyWith<_LedgerTransactionCreated> get copyWith => __$LedgerTransactionCreatedCopyWithImpl<_LedgerTransactionCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerTransactionCreated&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderTitle, reminderTitle) || other.reminderTitle == reminderTitle));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,const DeepCollectionEquality().hash(_contactIds),reminderAt,reminderTitle);

@override
String toString() {
  return 'LedgerEvent.transactionCreated(ledgerId: $ledgerId, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, contactIds: $contactIds, reminderAt: $reminderAt, reminderTitle: $reminderTitle)';
}


}

/// @nodoc
abstract mixin class _$LedgerTransactionCreatedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerTransactionCreatedCopyWith(_LedgerTransactionCreated value, $Res Function(_LedgerTransactionCreated) _then) = __$LedgerTransactionCreatedCopyWithImpl;
@useResult
$Res call({
 String ledgerId, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String? categoryId, String? destinationWalletId, int? destinationAmountMinor, String? destinationCurrencyCode, String? description, String? note, List<String> contactIds, DateTime? reminderAt, String? reminderTitle
});




}
/// @nodoc
class __$LedgerTransactionCreatedCopyWithImpl<$Res>
    implements _$LedgerTransactionCreatedCopyWith<$Res> {
  __$LedgerTransactionCreatedCopyWithImpl(this._self, this._then);

  final _LedgerTransactionCreated _self;
  final $Res Function(_LedgerTransactionCreated) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? contactIds = null,Object? reminderAt = freezed,Object? reminderTitle = freezed,}) {
  return _then(_LedgerTransactionCreated(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTitle: freezed == reminderTitle ? _self.reminderTitle : reminderTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerTransactionUpdated implements LedgerEvent {
  const _LedgerTransactionUpdated({required this.id, required this.type, required this.transactedAt, required this.incurredAt, required this.walletId, required this.amountMinor, required this.currencyCode, required this.exchangeRate, required this.baseAmountMinor, this.categoryId, this.destinationWalletId, this.destinationAmountMinor, this.destinationCurrencyCode, this.description, this.note, final  List<String> contactIds = const <String>[], this.reminderAt, this.reminderTitle}): _contactIds = contactIds;
  

 final  String id;
 final  TransactionType type;
 final  DateTime transactedAt;
 final  DateTime incurredAt;
 final  String walletId;
 final  int amountMinor;
 final  String currencyCode;
 final  double exchangeRate;
 final  int baseAmountMinor;
 final  String? categoryId;
 final  String? destinationWalletId;
 final  int? destinationAmountMinor;
 final  String? destinationCurrencyCode;
 final  String? description;
 final  String? note;
 final  List<String> _contactIds;
@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

 final  DateTime? reminderAt;
 final  String? reminderTitle;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerTransactionUpdatedCopyWith<_LedgerTransactionUpdated> get copyWith => __$LedgerTransactionUpdatedCopyWithImpl<_LedgerTransactionUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerTransactionUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.destinationWalletId, destinationWalletId) || other.destinationWalletId == destinationWalletId)&&(identical(other.destinationAmountMinor, destinationAmountMinor) || other.destinationAmountMinor == destinationAmountMinor)&&(identical(other.destinationCurrencyCode, destinationCurrencyCode) || other.destinationCurrencyCode == destinationCurrencyCode)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderTitle, reminderTitle) || other.reminderTitle == reminderTitle));
}


@override
int get hashCode => Object.hash(runtimeType,id,type,transactedAt,incurredAt,walletId,amountMinor,currencyCode,exchangeRate,baseAmountMinor,categoryId,destinationWalletId,destinationAmountMinor,destinationCurrencyCode,description,note,const DeepCollectionEquality().hash(_contactIds),reminderAt,reminderTitle);

@override
String toString() {
  return 'LedgerEvent.transactionUpdated(id: $id, type: $type, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, categoryId: $categoryId, destinationWalletId: $destinationWalletId, destinationAmountMinor: $destinationAmountMinor, destinationCurrencyCode: $destinationCurrencyCode, description: $description, note: $note, contactIds: $contactIds, reminderAt: $reminderAt, reminderTitle: $reminderTitle)';
}


}

/// @nodoc
abstract mixin class _$LedgerTransactionUpdatedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerTransactionUpdatedCopyWith(_LedgerTransactionUpdated value, $Res Function(_LedgerTransactionUpdated) _then) = __$LedgerTransactionUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, TransactionType type, DateTime transactedAt, DateTime incurredAt, String walletId, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String? categoryId, String? destinationWalletId, int? destinationAmountMinor, String? destinationCurrencyCode, String? description, String? note, List<String> contactIds, DateTime? reminderAt, String? reminderTitle
});




}
/// @nodoc
class __$LedgerTransactionUpdatedCopyWithImpl<$Res>
    implements _$LedgerTransactionUpdatedCopyWith<$Res> {
  __$LedgerTransactionUpdatedCopyWithImpl(this._self, this._then);

  final _LedgerTransactionUpdated _self;
  final $Res Function(_LedgerTransactionUpdated) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? categoryId = freezed,Object? destinationWalletId = freezed,Object? destinationAmountMinor = freezed,Object? destinationCurrencyCode = freezed,Object? description = freezed,Object? note = freezed,Object? contactIds = null,Object? reminderAt = freezed,Object? reminderTitle = freezed,}) {
  return _then(_LedgerTransactionUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransactionType,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,destinationWalletId: freezed == destinationWalletId ? _self.destinationWalletId : destinationWalletId // ignore: cast_nullable_to_non_nullable
as String?,destinationAmountMinor: freezed == destinationAmountMinor ? _self.destinationAmountMinor : destinationAmountMinor // ignore: cast_nullable_to_non_nullable
as int?,destinationCurrencyCode: freezed == destinationCurrencyCode ? _self.destinationCurrencyCode : destinationCurrencyCode // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTitle: freezed == reminderTitle ? _self.reminderTitle : reminderTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerTransactionDeleted implements LedgerEvent {
  const _LedgerTransactionDeleted(this.id);
  

 final  String id;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerTransactionDeletedCopyWith<_LedgerTransactionDeleted> get copyWith => __$LedgerTransactionDeletedCopyWithImpl<_LedgerTransactionDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerTransactionDeleted&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'LedgerEvent.transactionDeleted(id: $id)';
}


}

/// @nodoc
abstract mixin class _$LedgerTransactionDeletedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerTransactionDeletedCopyWith(_LedgerTransactionDeleted value, $Res Function(_LedgerTransactionDeleted) _then) = __$LedgerTransactionDeletedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class __$LedgerTransactionDeletedCopyWithImpl<$Res>
    implements _$LedgerTransactionDeletedCopyWith<$Res> {
  __$LedgerTransactionDeletedCopyWithImpl(this._self, this._then);

  final _LedgerTransactionDeleted _self;
  final $Res Function(_LedgerTransactionDeleted) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(_LedgerTransactionDeleted(
null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LedgerTransactionMovedToTopOfDay implements LedgerEvent {
  const _LedgerTransactionMovedToTopOfDay(this.transaction);
  

 final  Transaction transaction;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerTransactionMovedToTopOfDayCopyWith<_LedgerTransactionMovedToTopOfDay> get copyWith => __$LedgerTransactionMovedToTopOfDayCopyWithImpl<_LedgerTransactionMovedToTopOfDay>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerTransactionMovedToTopOfDay&&(identical(other.transaction, transaction) || other.transaction == transaction));
}


@override
int get hashCode => Object.hash(runtimeType,transaction);

@override
String toString() {
  return 'LedgerEvent.transactionMovedToTopOfDay(transaction: $transaction)';
}


}

/// @nodoc
abstract mixin class _$LedgerTransactionMovedToTopOfDayCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerTransactionMovedToTopOfDayCopyWith(_LedgerTransactionMovedToTopOfDay value, $Res Function(_LedgerTransactionMovedToTopOfDay) _then) = __$LedgerTransactionMovedToTopOfDayCopyWithImpl;
@useResult
$Res call({
 Transaction transaction
});


$TransactionCopyWith<$Res> get transaction;

}
/// @nodoc
class __$LedgerTransactionMovedToTopOfDayCopyWithImpl<$Res>
    implements _$LedgerTransactionMovedToTopOfDayCopyWith<$Res> {
  __$LedgerTransactionMovedToTopOfDayCopyWithImpl(this._self, this._then);

  final _LedgerTransactionMovedToTopOfDay _self;
  final $Res Function(_LedgerTransactionMovedToTopOfDay) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? transaction = null,}) {
  return _then(_LedgerTransactionMovedToTopOfDay(
null == transaction ? _self.transaction : transaction // ignore: cast_nullable_to_non_nullable
as Transaction,
  ));
}

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransactionCopyWith<$Res> get transaction {
  
  return $TransactionCopyWith<$Res>(_self.transaction, (value) {
    return _then(_self.copyWith(transaction: value));
  });
}
}

/// @nodoc


class _LedgerContactCreated implements LedgerEvent {
  const _LedgerContactCreated({required this.name});
  

 final  String name;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerContactCreatedCopyWith<_LedgerContactCreated> get copyWith => __$LedgerContactCreatedCopyWithImpl<_LedgerContactCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerContactCreated&&(identical(other.name, name) || other.name == name));
}


@override
int get hashCode => Object.hash(runtimeType,name);

@override
String toString() {
  return 'LedgerEvent.contactCreated(name: $name)';
}


}

/// @nodoc
abstract mixin class _$LedgerContactCreatedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerContactCreatedCopyWith(_LedgerContactCreated value, $Res Function(_LedgerContactCreated) _then) = __$LedgerContactCreatedCopyWithImpl;
@useResult
$Res call({
 String name
});




}
/// @nodoc
class __$LedgerContactCreatedCopyWithImpl<$Res>
    implements _$LedgerContactCreatedCopyWith<$Res> {
  __$LedgerContactCreatedCopyWithImpl(this._self, this._then);

  final _LedgerContactCreated _self;
  final $Res Function(_LedgerContactCreated) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,}) {
  return _then(_LedgerContactCreated(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LedgerSplitParticipantsRequested implements LedgerEvent {
  const _LedgerSplitParticipantsRequested(this.transactionId);
  

 final  String transactionId;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerSplitParticipantsRequestedCopyWith<_LedgerSplitParticipantsRequested> get copyWith => __$LedgerSplitParticipantsRequestedCopyWithImpl<_LedgerSplitParticipantsRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerSplitParticipantsRequested&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId));
}


@override
int get hashCode => Object.hash(runtimeType,transactionId);

@override
String toString() {
  return 'LedgerEvent.splitParticipantsRequested(transactionId: $transactionId)';
}


}

/// @nodoc
abstract mixin class _$LedgerSplitParticipantsRequestedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerSplitParticipantsRequestedCopyWith(_LedgerSplitParticipantsRequested value, $Res Function(_LedgerSplitParticipantsRequested) _then) = __$LedgerSplitParticipantsRequestedCopyWithImpl;
@useResult
$Res call({
 String transactionId
});




}
/// @nodoc
class __$LedgerSplitParticipantsRequestedCopyWithImpl<$Res>
    implements _$LedgerSplitParticipantsRequestedCopyWith<$Res> {
  __$LedgerSplitParticipantsRequestedCopyWithImpl(this._self, this._then);

  final _LedgerSplitParticipantsRequested _self;
  final $Res Function(_LedgerSplitParticipantsRequested) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? transactionId = null,}) {
  return _then(_LedgerSplitParticipantsRequested(
null == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LedgerSplitExpenseCreated implements LedgerEvent {
  const _LedgerSplitExpenseCreated({required this.ledgerId, required this.transactedAt, required this.incurredAt, required this.walletId, required this.categoryId, required this.myAmountMinor, required this.currencyCode, required this.exchangeRate, required this.baseMyAmountMinor, required this.title, required final  List<SplitExpenseShareInput> splits, this.description, this.note, final  List<String> contactIds = const <String>[], this.reminderAt, this.reminderTitle}): _splits = splits,_contactIds = contactIds;
  

 final  String ledgerId;
 final  DateTime transactedAt;
 final  DateTime incurredAt;
 final  String walletId;
 final  String categoryId;
 final  int myAmountMinor;
 final  String currencyCode;
 final  double exchangeRate;
 final  int baseMyAmountMinor;
 final  String title;
 final  List<SplitExpenseShareInput> _splits;
 List<SplitExpenseShareInput> get splits {
  if (_splits is EqualUnmodifiableListView) return _splits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_splits);
}

 final  String? description;
 final  String? note;
 final  List<String> _contactIds;
@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

 final  DateTime? reminderAt;
 final  String? reminderTitle;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerSplitExpenseCreatedCopyWith<_LedgerSplitExpenseCreated> get copyWith => __$LedgerSplitExpenseCreatedCopyWithImpl<_LedgerSplitExpenseCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerSplitExpenseCreated&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.myAmountMinor, myAmountMinor) || other.myAmountMinor == myAmountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseMyAmountMinor, baseMyAmountMinor) || other.baseMyAmountMinor == baseMyAmountMinor)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other._splits, _splits)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderTitle, reminderTitle) || other.reminderTitle == reminderTitle));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId,transactedAt,incurredAt,walletId,categoryId,myAmountMinor,currencyCode,exchangeRate,baseMyAmountMinor,title,const DeepCollectionEquality().hash(_splits),description,note,const DeepCollectionEquality().hash(_contactIds),reminderAt,reminderTitle);

@override
String toString() {
  return 'LedgerEvent.splitExpenseCreated(ledgerId: $ledgerId, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, categoryId: $categoryId, myAmountMinor: $myAmountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseMyAmountMinor: $baseMyAmountMinor, title: $title, splits: $splits, description: $description, note: $note, contactIds: $contactIds, reminderAt: $reminderAt, reminderTitle: $reminderTitle)';
}


}

/// @nodoc
abstract mixin class _$LedgerSplitExpenseCreatedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerSplitExpenseCreatedCopyWith(_LedgerSplitExpenseCreated value, $Res Function(_LedgerSplitExpenseCreated) _then) = __$LedgerSplitExpenseCreatedCopyWithImpl;
@useResult
$Res call({
 String ledgerId, DateTime transactedAt, DateTime incurredAt, String walletId, String categoryId, int myAmountMinor, String currencyCode, double exchangeRate, int baseMyAmountMinor, String title, List<SplitExpenseShareInput> splits, String? description, String? note, List<String> contactIds, DateTime? reminderAt, String? reminderTitle
});




}
/// @nodoc
class __$LedgerSplitExpenseCreatedCopyWithImpl<$Res>
    implements _$LedgerSplitExpenseCreatedCopyWith<$Res> {
  __$LedgerSplitExpenseCreatedCopyWithImpl(this._self, this._then);

  final _LedgerSplitExpenseCreated _self;
  final $Res Function(_LedgerSplitExpenseCreated) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? categoryId = null,Object? myAmountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseMyAmountMinor = null,Object? title = null,Object? splits = null,Object? description = freezed,Object? note = freezed,Object? contactIds = null,Object? reminderAt = freezed,Object? reminderTitle = freezed,}) {
  return _then(_LedgerSplitExpenseCreated(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,myAmountMinor: null == myAmountMinor ? _self.myAmountMinor : myAmountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseMyAmountMinor: null == baseMyAmountMinor ? _self.baseMyAmountMinor : baseMyAmountMinor // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,splits: null == splits ? _self._splits : splits // ignore: cast_nullable_to_non_nullable
as List<SplitExpenseShareInput>,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTitle: freezed == reminderTitle ? _self.reminderTitle : reminderTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerSplitExpenseUpdated implements LedgerEvent {
  const _LedgerSplitExpenseUpdated({required this.id, required this.transactedAt, required this.incurredAt, required this.walletId, required this.categoryId, required this.myAmountMinor, required this.currencyCode, required this.exchangeRate, required this.baseMyAmountMinor, required final  List<SplitExpenseShareInput> splits, this.title, this.description, this.note, final  List<String> contactIds = const <String>[], this.reminderAt, this.reminderTitle}): _splits = splits,_contactIds = contactIds;
  

 final  String id;
 final  DateTime transactedAt;
 final  DateTime incurredAt;
 final  String walletId;
 final  String categoryId;
 final  int myAmountMinor;
 final  String currencyCode;
 final  double exchangeRate;
 final  int baseMyAmountMinor;
 final  List<SplitExpenseShareInput> _splits;
 List<SplitExpenseShareInput> get splits {
  if (_splits is EqualUnmodifiableListView) return _splits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_splits);
}

 final  String? title;
 final  String? description;
 final  String? note;
 final  List<String> _contactIds;
@JsonKey() List<String> get contactIds {
  if (_contactIds is EqualUnmodifiableListView) return _contactIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contactIds);
}

 final  DateTime? reminderAt;
 final  String? reminderTitle;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerSplitExpenseUpdatedCopyWith<_LedgerSplitExpenseUpdated> get copyWith => __$LedgerSplitExpenseUpdatedCopyWithImpl<_LedgerSplitExpenseUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerSplitExpenseUpdated&&(identical(other.id, id) || other.id == id)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.incurredAt, incurredAt) || other.incurredAt == incurredAt)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.myAmountMinor, myAmountMinor) || other.myAmountMinor == myAmountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseMyAmountMinor, baseMyAmountMinor) || other.baseMyAmountMinor == baseMyAmountMinor)&&const DeepCollectionEquality().equals(other._splits, _splits)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other._contactIds, _contactIds)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderTitle, reminderTitle) || other.reminderTitle == reminderTitle));
}


@override
int get hashCode => Object.hash(runtimeType,id,transactedAt,incurredAt,walletId,categoryId,myAmountMinor,currencyCode,exchangeRate,baseMyAmountMinor,const DeepCollectionEquality().hash(_splits),title,description,note,const DeepCollectionEquality().hash(_contactIds),reminderAt,reminderTitle);

@override
String toString() {
  return 'LedgerEvent.splitExpenseUpdated(id: $id, transactedAt: $transactedAt, incurredAt: $incurredAt, walletId: $walletId, categoryId: $categoryId, myAmountMinor: $myAmountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseMyAmountMinor: $baseMyAmountMinor, splits: $splits, title: $title, description: $description, note: $note, contactIds: $contactIds, reminderAt: $reminderAt, reminderTitle: $reminderTitle)';
}


}

/// @nodoc
abstract mixin class _$LedgerSplitExpenseUpdatedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerSplitExpenseUpdatedCopyWith(_LedgerSplitExpenseUpdated value, $Res Function(_LedgerSplitExpenseUpdated) _then) = __$LedgerSplitExpenseUpdatedCopyWithImpl;
@useResult
$Res call({
 String id, DateTime transactedAt, DateTime incurredAt, String walletId, String categoryId, int myAmountMinor, String currencyCode, double exchangeRate, int baseMyAmountMinor, List<SplitExpenseShareInput> splits, String? title, String? description, String? note, List<String> contactIds, DateTime? reminderAt, String? reminderTitle
});




}
/// @nodoc
class __$LedgerSplitExpenseUpdatedCopyWithImpl<$Res>
    implements _$LedgerSplitExpenseUpdatedCopyWith<$Res> {
  __$LedgerSplitExpenseUpdatedCopyWithImpl(this._self, this._then);

  final _LedgerSplitExpenseUpdated _self;
  final $Res Function(_LedgerSplitExpenseUpdated) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? transactedAt = null,Object? incurredAt = null,Object? walletId = null,Object? categoryId = null,Object? myAmountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseMyAmountMinor = null,Object? splits = null,Object? title = freezed,Object? description = freezed,Object? note = freezed,Object? contactIds = null,Object? reminderAt = freezed,Object? reminderTitle = freezed,}) {
  return _then(_LedgerSplitExpenseUpdated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,incurredAt: null == incurredAt ? _self.incurredAt : incurredAt // ignore: cast_nullable_to_non_nullable
as DateTime,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,myAmountMinor: null == myAmountMinor ? _self.myAmountMinor : myAmountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseMyAmountMinor: null == baseMyAmountMinor ? _self.baseMyAmountMinor : baseMyAmountMinor // ignore: cast_nullable_to_non_nullable
as int,splits: null == splits ? _self._splits : splits // ignore: cast_nullable_to_non_nullable
as List<SplitExpenseShareInput>,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,contactIds: null == contactIds ? _self._contactIds : contactIds // ignore: cast_nullable_to_non_nullable
as List<String>,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderTitle: freezed == reminderTitle ? _self.reminderTitle : reminderTitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerSplitExpenseDeleted implements LedgerEvent {
  const _LedgerSplitExpenseDeleted(this.transactionId);
  

 final  String transactionId;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerSplitExpenseDeletedCopyWith<_LedgerSplitExpenseDeleted> get copyWith => __$LedgerSplitExpenseDeletedCopyWithImpl<_LedgerSplitExpenseDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerSplitExpenseDeleted&&(identical(other.transactionId, transactionId) || other.transactionId == transactionId));
}


@override
int get hashCode => Object.hash(runtimeType,transactionId);

@override
String toString() {
  return 'LedgerEvent.splitExpenseDeleted(transactionId: $transactionId)';
}


}

/// @nodoc
abstract mixin class _$LedgerSplitExpenseDeletedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerSplitExpenseDeletedCopyWith(_LedgerSplitExpenseDeleted value, $Res Function(_LedgerSplitExpenseDeleted) _then) = __$LedgerSplitExpenseDeletedCopyWithImpl;
@useResult
$Res call({
 String transactionId
});




}
/// @nodoc
class __$LedgerSplitExpenseDeletedCopyWithImpl<$Res>
    implements _$LedgerSplitExpenseDeletedCopyWith<$Res> {
  __$LedgerSplitExpenseDeletedCopyWithImpl(this._self, this._then);

  final _LedgerSplitExpenseDeleted _self;
  final $Res Function(_LedgerSplitExpenseDeleted) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? transactionId = null,}) {
  return _then(_LedgerSplitExpenseDeleted(
null == transactionId ? _self.transactionId : transactionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _LedgerLendingDebtCreated implements LedgerEvent {
  const _LedgerLendingDebtCreated({required this.ledgerId, required this.walletId, required this.transactedAt, required this.amountMinor, required this.currencyCode, required this.exchangeRate, required this.baseAmountMinor, required this.title, this.contactId, this.note});
  

 final  String ledgerId;
 final  String walletId;
 final  DateTime transactedAt;
 final  int amountMinor;
 final  String currencyCode;
 final  double exchangeRate;
 final  int baseAmountMinor;
 final  String title;
 final  String? contactId;
 final  String? note;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerLendingDebtCreatedCopyWith<_LedgerLendingDebtCreated> get copyWith => __$LedgerLendingDebtCreatedCopyWithImpl<_LedgerLendingDebtCreated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerLendingDebtCreated&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId)&&(identical(other.walletId, walletId) || other.walletId == walletId)&&(identical(other.transactedAt, transactedAt) || other.transactedAt == transactedAt)&&(identical(other.amountMinor, amountMinor) || other.amountMinor == amountMinor)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.exchangeRate, exchangeRate) || other.exchangeRate == exchangeRate)&&(identical(other.baseAmountMinor, baseAmountMinor) || other.baseAmountMinor == baseAmountMinor)&&(identical(other.title, title) || other.title == title)&&(identical(other.contactId, contactId) || other.contactId == contactId)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId,walletId,transactedAt,amountMinor,currencyCode,exchangeRate,baseAmountMinor,title,contactId,note);

@override
String toString() {
  return 'LedgerEvent.lendingDebtCreated(ledgerId: $ledgerId, walletId: $walletId, transactedAt: $transactedAt, amountMinor: $amountMinor, currencyCode: $currencyCode, exchangeRate: $exchangeRate, baseAmountMinor: $baseAmountMinor, title: $title, contactId: $contactId, note: $note)';
}


}

/// @nodoc
abstract mixin class _$LedgerLendingDebtCreatedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerLendingDebtCreatedCopyWith(_LedgerLendingDebtCreated value, $Res Function(_LedgerLendingDebtCreated) _then) = __$LedgerLendingDebtCreatedCopyWithImpl;
@useResult
$Res call({
 String ledgerId, String walletId, DateTime transactedAt, int amountMinor, String currencyCode, double exchangeRate, int baseAmountMinor, String title, String? contactId, String? note
});




}
/// @nodoc
class __$LedgerLendingDebtCreatedCopyWithImpl<$Res>
    implements _$LedgerLendingDebtCreatedCopyWith<$Res> {
  __$LedgerLendingDebtCreatedCopyWithImpl(this._self, this._then);

  final _LedgerLendingDebtCreated _self;
  final $Res Function(_LedgerLendingDebtCreated) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = null,Object? walletId = null,Object? transactedAt = null,Object? amountMinor = null,Object? currencyCode = null,Object? exchangeRate = null,Object? baseAmountMinor = null,Object? title = null,Object? contactId = freezed,Object? note = freezed,}) {
  return _then(_LedgerLendingDebtCreated(
ledgerId: null == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String,walletId: null == walletId ? _self.walletId : walletId // ignore: cast_nullable_to_non_nullable
as String,transactedAt: null == transactedAt ? _self.transactedAt : transactedAt // ignore: cast_nullable_to_non_nullable
as DateTime,amountMinor: null == amountMinor ? _self.amountMinor : amountMinor // ignore: cast_nullable_to_non_nullable
as int,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,exchangeRate: null == exchangeRate ? _self.exchangeRate : exchangeRate // ignore: cast_nullable_to_non_nullable
as double,baseAmountMinor: null == baseAmountMinor ? _self.baseAmountMinor : baseAmountMinor // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,contactId: freezed == contactId ? _self.contactId : contactId // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _LedgerRecentTransactionsRequested implements LedgerEvent {
  const _LedgerRecentTransactionsRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerRecentTransactionsRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'LedgerEvent.recentTransactionsRequested()';
}


}




/// @nodoc


class _LedgerOverviewLedgerSelected implements LedgerEvent {
  const _LedgerOverviewLedgerSelected(this.ledgerId);
  

 final  String? ledgerId;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerOverviewLedgerSelectedCopyWith<_LedgerOverviewLedgerSelected> get copyWith => __$LedgerOverviewLedgerSelectedCopyWithImpl<_LedgerOverviewLedgerSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerOverviewLedgerSelected&&(identical(other.ledgerId, ledgerId) || other.ledgerId == ledgerId));
}


@override
int get hashCode => Object.hash(runtimeType,ledgerId);

@override
String toString() {
  return 'LedgerEvent.overviewLedgerSelected(ledgerId: $ledgerId)';
}


}

/// @nodoc
abstract mixin class _$LedgerOverviewLedgerSelectedCopyWith<$Res> implements $LedgerEventCopyWith<$Res> {
  factory _$LedgerOverviewLedgerSelectedCopyWith(_LedgerOverviewLedgerSelected value, $Res Function(_LedgerOverviewLedgerSelected) _then) = __$LedgerOverviewLedgerSelectedCopyWithImpl;
@useResult
$Res call({
 String? ledgerId
});




}
/// @nodoc
class __$LedgerOverviewLedgerSelectedCopyWithImpl<$Res>
    implements _$LedgerOverviewLedgerSelectedCopyWith<$Res> {
  __$LedgerOverviewLedgerSelectedCopyWithImpl(this._self, this._then);

  final _LedgerOverviewLedgerSelected _self;
  final $Res Function(_LedgerOverviewLedgerSelected) _then;

/// Create a copy of LedgerEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ledgerId = freezed,}) {
  return _then(_LedgerOverviewLedgerSelected(
freezed == ledgerId ? _self.ledgerId : ledgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$LedgerState {

/// Status of the most recent asynchronous operation.
 AppStatus get status;/// Presentation error emitted by the most recent failed operation.
 AppError? get error;/// Operation associated with the current loading/error/success transition.
 LedgerOperation? get activeOperation;/// Calendar month currently displayed in the ledger view.
 LedgerMonth get selectedMonth;/// Timestamp basis used to filter and group transactions in [selectedMonth].
 TransactionDateBasis get dateBasis;/// All ledgers owned by the signed-in user.
 List<Ledger> get ledgers;/// Identifier of the currently active ledger.
 String? get selectedLedgerId;/// Whether transactions are aggregated across all user ledgers instead of a single ledger.
 bool get showAllLedgers;/// Active categories belonging to [selectedLedgerId].
 List<Category> get categories;/// Active wallets belonging to [selectedLedgerId].
 List<Wallet> get wallets;/// Transactions belonging to [selectedLedgerId] within [selectedMonth].
 List<Transaction> get transactions;/// Trimmed search query filtering monthly transactions by description and note content.
 String get searchQuery;/// Optional wallet ID filtering monthly transactions (matches source or destination wallet).
 String? get selectedWalletId;/// Optional category ID filtering monthly transactions (parent selection also includes its subcategories).
 String? get selectedCategoryId;/// Active counterparty contacts available for split-bill forms.
 List<Contact> get contacts;/// Identifier of the expense whose split participants were most recently requested.
 String? get activeSplitTransactionId;/// Split-bill participants loaded for [activeSplitTransactionId].
 List<SplitExpenseParticipant> get activeSplitParticipants;/// Whether split-bill participants are currently being fetched for [activeSplitTransactionId].
 bool get isLoadingSplitParticipants;/// Last-used category ID keyed by [lastCategoryKey] for prefilling newly created transactions in this session.
 Map<String, String> get lastCategoryIds;/// Cash-basis date of the most recently created transaction in this session for prefilling new transactions.
 DateTime? get lastTransactedAt;/// Source wallet ID of the most recently created transaction in this session for prefilling new transactions.
 String? get lastWalletId;/// Transactions across the most recent 6 calendar months for the overview cash-flow bar chart.
 List<Transaction> get recentTransactions;/// Whether [recentTransactions] is currently being loaded.
 bool get isLoadingRecentTransactions;/// Active categories across all user ledgers used by Overview reports.
 List<Category> get allCategories;/// Independent ledger filter for Overview income/expense reports (`null` means all ledgers).
 String? get overviewLedgerId;
/// Create a copy of LedgerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LedgerStateCopyWith<LedgerState> get copyWith => _$LedgerStateCopyWithImpl<LedgerState>(this as LedgerState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LedgerState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.selectedMonth, selectedMonth) || other.selectedMonth == selectedMonth)&&(identical(other.dateBasis, dateBasis) || other.dateBasis == dateBasis)&&const DeepCollectionEquality().equals(other.ledgers, ledgers)&&(identical(other.selectedLedgerId, selectedLedgerId) || other.selectedLedgerId == selectedLedgerId)&&(identical(other.showAllLedgers, showAllLedgers) || other.showAllLedgers == showAllLedgers)&&const DeepCollectionEquality().equals(other.categories, categories)&&const DeepCollectionEquality().equals(other.wallets, wallets)&&const DeepCollectionEquality().equals(other.transactions, transactions)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.selectedWalletId, selectedWalletId) || other.selectedWalletId == selectedWalletId)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other.contacts, contacts)&&(identical(other.activeSplitTransactionId, activeSplitTransactionId) || other.activeSplitTransactionId == activeSplitTransactionId)&&const DeepCollectionEquality().equals(other.activeSplitParticipants, activeSplitParticipants)&&(identical(other.isLoadingSplitParticipants, isLoadingSplitParticipants) || other.isLoadingSplitParticipants == isLoadingSplitParticipants)&&const DeepCollectionEquality().equals(other.lastCategoryIds, lastCategoryIds)&&(identical(other.lastTransactedAt, lastTransactedAt) || other.lastTransactedAt == lastTransactedAt)&&(identical(other.lastWalletId, lastWalletId) || other.lastWalletId == lastWalletId)&&const DeepCollectionEquality().equals(other.recentTransactions, recentTransactions)&&(identical(other.isLoadingRecentTransactions, isLoadingRecentTransactions) || other.isLoadingRecentTransactions == isLoadingRecentTransactions)&&const DeepCollectionEquality().equals(other.allCategories, allCategories)&&(identical(other.overviewLedgerId, overviewLedgerId) || other.overviewLedgerId == overviewLedgerId));
}


@override
int get hashCode => Object.hashAll([runtimeType,status,error,activeOperation,selectedMonth,dateBasis,const DeepCollectionEquality().hash(ledgers),selectedLedgerId,showAllLedgers,const DeepCollectionEquality().hash(categories),const DeepCollectionEquality().hash(wallets),const DeepCollectionEquality().hash(transactions),searchQuery,selectedWalletId,selectedCategoryId,const DeepCollectionEquality().hash(contacts),activeSplitTransactionId,const DeepCollectionEquality().hash(activeSplitParticipants),isLoadingSplitParticipants,const DeepCollectionEquality().hash(lastCategoryIds),lastTransactedAt,lastWalletId,const DeepCollectionEquality().hash(recentTransactions),isLoadingRecentTransactions,const DeepCollectionEquality().hash(allCategories),overviewLedgerId]);

@override
String toString() {
  return 'LedgerState(status: $status, error: $error, activeOperation: $activeOperation, selectedMonth: $selectedMonth, dateBasis: $dateBasis, ledgers: $ledgers, selectedLedgerId: $selectedLedgerId, showAllLedgers: $showAllLedgers, categories: $categories, wallets: $wallets, transactions: $transactions, searchQuery: $searchQuery, selectedWalletId: $selectedWalletId, selectedCategoryId: $selectedCategoryId, contacts: $contacts, activeSplitTransactionId: $activeSplitTransactionId, activeSplitParticipants: $activeSplitParticipants, isLoadingSplitParticipants: $isLoadingSplitParticipants, lastCategoryIds: $lastCategoryIds, lastTransactedAt: $lastTransactedAt, lastWalletId: $lastWalletId, recentTransactions: $recentTransactions, isLoadingRecentTransactions: $isLoadingRecentTransactions, allCategories: $allCategories, overviewLedgerId: $overviewLedgerId)';
}


}

/// @nodoc
abstract mixin class $LedgerStateCopyWith<$Res>  {
  factory $LedgerStateCopyWith(LedgerState value, $Res Function(LedgerState) _then) = _$LedgerStateCopyWithImpl;
@useResult
$Res call({
 AppStatus status, AppError? error, LedgerOperation? activeOperation, LedgerMonth selectedMonth, TransactionDateBasis dateBasis, List<Ledger> ledgers, String? selectedLedgerId, bool showAllLedgers, List<Category> categories, List<Wallet> wallets, List<Transaction> transactions, String searchQuery, String? selectedWalletId, String? selectedCategoryId, List<Contact> contacts, String? activeSplitTransactionId, List<SplitExpenseParticipant> activeSplitParticipants, bool isLoadingSplitParticipants, Map<String, String> lastCategoryIds, DateTime? lastTransactedAt, String? lastWalletId, List<Transaction> recentTransactions, bool isLoadingRecentTransactions, List<Category> allCategories, String? overviewLedgerId
});




}
/// @nodoc
class _$LedgerStateCopyWithImpl<$Res>
    implements $LedgerStateCopyWith<$Res> {
  _$LedgerStateCopyWithImpl(this._self, this._then);

  final LedgerState _self;
  final $Res Function(LedgerState) _then;

/// Create a copy of LedgerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? error = freezed,Object? activeOperation = freezed,Object? selectedMonth = null,Object? dateBasis = null,Object? ledgers = null,Object? selectedLedgerId = freezed,Object? showAllLedgers = null,Object? categories = null,Object? wallets = null,Object? transactions = null,Object? searchQuery = null,Object? selectedWalletId = freezed,Object? selectedCategoryId = freezed,Object? contacts = null,Object? activeSplitTransactionId = freezed,Object? activeSplitParticipants = null,Object? isLoadingSplitParticipants = null,Object? lastCategoryIds = null,Object? lastTransactedAt = freezed,Object? lastWalletId = freezed,Object? recentTransactions = null,Object? isLoadingRecentTransactions = null,Object? allCategories = null,Object? overviewLedgerId = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as LedgerOperation?,selectedMonth: null == selectedMonth ? _self.selectedMonth : selectedMonth // ignore: cast_nullable_to_non_nullable
as LedgerMonth,dateBasis: null == dateBasis ? _self.dateBasis : dateBasis // ignore: cast_nullable_to_non_nullable
as TransactionDateBasis,ledgers: null == ledgers ? _self.ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,selectedLedgerId: freezed == selectedLedgerId ? _self.selectedLedgerId : selectedLedgerId // ignore: cast_nullable_to_non_nullable
as String?,showAllLedgers: null == showAllLedgers ? _self.showAllLedgers : showAllLedgers // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,wallets: null == wallets ? _self.wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,transactions: null == transactions ? _self.transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<Transaction>,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,selectedWalletId: freezed == selectedWalletId ? _self.selectedWalletId : selectedWalletId // ignore: cast_nullable_to_non_nullable
as String?,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,contacts: null == contacts ? _self.contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,activeSplitTransactionId: freezed == activeSplitTransactionId ? _self.activeSplitTransactionId : activeSplitTransactionId // ignore: cast_nullable_to_non_nullable
as String?,activeSplitParticipants: null == activeSplitParticipants ? _self.activeSplitParticipants : activeSplitParticipants // ignore: cast_nullable_to_non_nullable
as List<SplitExpenseParticipant>,isLoadingSplitParticipants: null == isLoadingSplitParticipants ? _self.isLoadingSplitParticipants : isLoadingSplitParticipants // ignore: cast_nullable_to_non_nullable
as bool,lastCategoryIds: null == lastCategoryIds ? _self.lastCategoryIds : lastCategoryIds // ignore: cast_nullable_to_non_nullable
as Map<String, String>,lastTransactedAt: freezed == lastTransactedAt ? _self.lastTransactedAt : lastTransactedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastWalletId: freezed == lastWalletId ? _self.lastWalletId : lastWalletId // ignore: cast_nullable_to_non_nullable
as String?,recentTransactions: null == recentTransactions ? _self.recentTransactions : recentTransactions // ignore: cast_nullable_to_non_nullable
as List<Transaction>,isLoadingRecentTransactions: null == isLoadingRecentTransactions ? _self.isLoadingRecentTransactions : isLoadingRecentTransactions // ignore: cast_nullable_to_non_nullable
as bool,allCategories: null == allCategories ? _self.allCategories : allCategories // ignore: cast_nullable_to_non_nullable
as List<Category>,overviewLedgerId: freezed == overviewLedgerId ? _self.overviewLedgerId : overviewLedgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LedgerState].
extension LedgerStatePatterns on LedgerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LedgerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LedgerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LedgerState value)  $default,){
final _that = this;
switch (_that) {
case _LedgerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LedgerState value)?  $default,){
final _that = this;
switch (_that) {
case _LedgerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  LedgerOperation? activeOperation,  LedgerMonth selectedMonth,  TransactionDateBasis dateBasis,  List<Ledger> ledgers,  String? selectedLedgerId,  bool showAllLedgers,  List<Category> categories,  List<Wallet> wallets,  List<Transaction> transactions,  String searchQuery,  String? selectedWalletId,  String? selectedCategoryId,  List<Contact> contacts,  String? activeSplitTransactionId,  List<SplitExpenseParticipant> activeSplitParticipants,  bool isLoadingSplitParticipants,  Map<String, String> lastCategoryIds,  DateTime? lastTransactedAt,  String? lastWalletId,  List<Transaction> recentTransactions,  bool isLoadingRecentTransactions,  List<Category> allCategories,  String? overviewLedgerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LedgerState() when $default != null:
return $default(_that.status,_that.error,_that.activeOperation,_that.selectedMonth,_that.dateBasis,_that.ledgers,_that.selectedLedgerId,_that.showAllLedgers,_that.categories,_that.wallets,_that.transactions,_that.searchQuery,_that.selectedWalletId,_that.selectedCategoryId,_that.contacts,_that.activeSplitTransactionId,_that.activeSplitParticipants,_that.isLoadingSplitParticipants,_that.lastCategoryIds,_that.lastTransactedAt,_that.lastWalletId,_that.recentTransactions,_that.isLoadingRecentTransactions,_that.allCategories,_that.overviewLedgerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppStatus status,  AppError? error,  LedgerOperation? activeOperation,  LedgerMonth selectedMonth,  TransactionDateBasis dateBasis,  List<Ledger> ledgers,  String? selectedLedgerId,  bool showAllLedgers,  List<Category> categories,  List<Wallet> wallets,  List<Transaction> transactions,  String searchQuery,  String? selectedWalletId,  String? selectedCategoryId,  List<Contact> contacts,  String? activeSplitTransactionId,  List<SplitExpenseParticipant> activeSplitParticipants,  bool isLoadingSplitParticipants,  Map<String, String> lastCategoryIds,  DateTime? lastTransactedAt,  String? lastWalletId,  List<Transaction> recentTransactions,  bool isLoadingRecentTransactions,  List<Category> allCategories,  String? overviewLedgerId)  $default,) {final _that = this;
switch (_that) {
case _LedgerState():
return $default(_that.status,_that.error,_that.activeOperation,_that.selectedMonth,_that.dateBasis,_that.ledgers,_that.selectedLedgerId,_that.showAllLedgers,_that.categories,_that.wallets,_that.transactions,_that.searchQuery,_that.selectedWalletId,_that.selectedCategoryId,_that.contacts,_that.activeSplitTransactionId,_that.activeSplitParticipants,_that.isLoadingSplitParticipants,_that.lastCategoryIds,_that.lastTransactedAt,_that.lastWalletId,_that.recentTransactions,_that.isLoadingRecentTransactions,_that.allCategories,_that.overviewLedgerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppStatus status,  AppError? error,  LedgerOperation? activeOperation,  LedgerMonth selectedMonth,  TransactionDateBasis dateBasis,  List<Ledger> ledgers,  String? selectedLedgerId,  bool showAllLedgers,  List<Category> categories,  List<Wallet> wallets,  List<Transaction> transactions,  String searchQuery,  String? selectedWalletId,  String? selectedCategoryId,  List<Contact> contacts,  String? activeSplitTransactionId,  List<SplitExpenseParticipant> activeSplitParticipants,  bool isLoadingSplitParticipants,  Map<String, String> lastCategoryIds,  DateTime? lastTransactedAt,  String? lastWalletId,  List<Transaction> recentTransactions,  bool isLoadingRecentTransactions,  List<Category> allCategories,  String? overviewLedgerId)?  $default,) {final _that = this;
switch (_that) {
case _LedgerState() when $default != null:
return $default(_that.status,_that.error,_that.activeOperation,_that.selectedMonth,_that.dateBasis,_that.ledgers,_that.selectedLedgerId,_that.showAllLedgers,_that.categories,_that.wallets,_that.transactions,_that.searchQuery,_that.selectedWalletId,_that.selectedCategoryId,_that.contacts,_that.activeSplitTransactionId,_that.activeSplitParticipants,_that.isLoadingSplitParticipants,_that.lastCategoryIds,_that.lastTransactedAt,_that.lastWalletId,_that.recentTransactions,_that.isLoadingRecentTransactions,_that.allCategories,_that.overviewLedgerId);case _:
  return null;

}
}

}

/// @nodoc


class _LedgerState extends LedgerState {
  const _LedgerState({this.status = AppStatus.initial, this.error, this.activeOperation, required this.selectedMonth, this.dateBasis = TransactionDateBasis.incurredAt, final  List<Ledger> ledgers = const <Ledger>[], this.selectedLedgerId, this.showAllLedgers = true, final  List<Category> categories = const <Category>[], final  List<Wallet> wallets = const <Wallet>[], final  List<Transaction> transactions = const <Transaction>[], this.searchQuery = '', this.selectedWalletId, this.selectedCategoryId, final  List<Contact> contacts = const <Contact>[], this.activeSplitTransactionId, final  List<SplitExpenseParticipant> activeSplitParticipants = const <SplitExpenseParticipant>[], this.isLoadingSplitParticipants = false, final  Map<String, String> lastCategoryIds = const <String, String>{}, this.lastTransactedAt, this.lastWalletId, final  List<Transaction> recentTransactions = const <Transaction>[], this.isLoadingRecentTransactions = false, final  List<Category> allCategories = const <Category>[], this.overviewLedgerId}): _ledgers = ledgers,_categories = categories,_wallets = wallets,_transactions = transactions,_contacts = contacts,_activeSplitParticipants = activeSplitParticipants,_lastCategoryIds = lastCategoryIds,_recentTransactions = recentTransactions,_allCategories = allCategories,super._();
  

/// Status of the most recent asynchronous operation.
@override@JsonKey() final  AppStatus status;
/// Presentation error emitted by the most recent failed operation.
@override final  AppError? error;
/// Operation associated with the current loading/error/success transition.
@override final  LedgerOperation? activeOperation;
/// Calendar month currently displayed in the ledger view.
@override final  LedgerMonth selectedMonth;
/// Timestamp basis used to filter and group transactions in [selectedMonth].
@override@JsonKey() final  TransactionDateBasis dateBasis;
/// All ledgers owned by the signed-in user.
 final  List<Ledger> _ledgers;
/// All ledgers owned by the signed-in user.
@override@JsonKey() List<Ledger> get ledgers {
  if (_ledgers is EqualUnmodifiableListView) return _ledgers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ledgers);
}

/// Identifier of the currently active ledger.
@override final  String? selectedLedgerId;
/// Whether transactions are aggregated across all user ledgers instead of a single ledger.
@override@JsonKey() final  bool showAllLedgers;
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

/// Transactions belonging to [selectedLedgerId] within [selectedMonth].
 final  List<Transaction> _transactions;
/// Transactions belonging to [selectedLedgerId] within [selectedMonth].
@override@JsonKey() List<Transaction> get transactions {
  if (_transactions is EqualUnmodifiableListView) return _transactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transactions);
}

/// Trimmed search query filtering monthly transactions by description and note content.
@override@JsonKey() final  String searchQuery;
/// Optional wallet ID filtering monthly transactions (matches source or destination wallet).
@override final  String? selectedWalletId;
/// Optional category ID filtering monthly transactions (parent selection also includes its subcategories).
@override final  String? selectedCategoryId;
/// Active counterparty contacts available for split-bill forms.
 final  List<Contact> _contacts;
/// Active counterparty contacts available for split-bill forms.
@override@JsonKey() List<Contact> get contacts {
  if (_contacts is EqualUnmodifiableListView) return _contacts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_contacts);
}

/// Identifier of the expense whose split participants were most recently requested.
@override final  String? activeSplitTransactionId;
/// Split-bill participants loaded for [activeSplitTransactionId].
 final  List<SplitExpenseParticipant> _activeSplitParticipants;
/// Split-bill participants loaded for [activeSplitTransactionId].
@override@JsonKey() List<SplitExpenseParticipant> get activeSplitParticipants {
  if (_activeSplitParticipants is EqualUnmodifiableListView) return _activeSplitParticipants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activeSplitParticipants);
}

/// Whether split-bill participants are currently being fetched for [activeSplitTransactionId].
@override@JsonKey() final  bool isLoadingSplitParticipants;
/// Last-used category ID keyed by [lastCategoryKey] for prefilling newly created transactions in this session.
 final  Map<String, String> _lastCategoryIds;
/// Last-used category ID keyed by [lastCategoryKey] for prefilling newly created transactions in this session.
@override@JsonKey() Map<String, String> get lastCategoryIds {
  if (_lastCategoryIds is EqualUnmodifiableMapView) return _lastCategoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_lastCategoryIds);
}

/// Cash-basis date of the most recently created transaction in this session for prefilling new transactions.
@override final  DateTime? lastTransactedAt;
/// Source wallet ID of the most recently created transaction in this session for prefilling new transactions.
@override final  String? lastWalletId;
/// Transactions across the most recent 6 calendar months for the overview cash-flow bar chart.
 final  List<Transaction> _recentTransactions;
/// Transactions across the most recent 6 calendar months for the overview cash-flow bar chart.
@override@JsonKey() List<Transaction> get recentTransactions {
  if (_recentTransactions is EqualUnmodifiableListView) return _recentTransactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentTransactions);
}

/// Whether [recentTransactions] is currently being loaded.
@override@JsonKey() final  bool isLoadingRecentTransactions;
/// Active categories across all user ledgers used by Overview reports.
 final  List<Category> _allCategories;
/// Active categories across all user ledgers used by Overview reports.
@override@JsonKey() List<Category> get allCategories {
  if (_allCategories is EqualUnmodifiableListView) return _allCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allCategories);
}

/// Independent ledger filter for Overview income/expense reports (`null` means all ledgers).
@override final  String? overviewLedgerId;

/// Create a copy of LedgerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LedgerStateCopyWith<_LedgerState> get copyWith => __$LedgerStateCopyWithImpl<_LedgerState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LedgerState&&(identical(other.status, status) || other.status == status)&&(identical(other.error, error) || other.error == error)&&(identical(other.activeOperation, activeOperation) || other.activeOperation == activeOperation)&&(identical(other.selectedMonth, selectedMonth) || other.selectedMonth == selectedMonth)&&(identical(other.dateBasis, dateBasis) || other.dateBasis == dateBasis)&&const DeepCollectionEquality().equals(other._ledgers, _ledgers)&&(identical(other.selectedLedgerId, selectedLedgerId) || other.selectedLedgerId == selectedLedgerId)&&(identical(other.showAllLedgers, showAllLedgers) || other.showAllLedgers == showAllLedgers)&&const DeepCollectionEquality().equals(other._categories, _categories)&&const DeepCollectionEquality().equals(other._wallets, _wallets)&&const DeepCollectionEquality().equals(other._transactions, _transactions)&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.selectedWalletId, selectedWalletId) || other.selectedWalletId == selectedWalletId)&&(identical(other.selectedCategoryId, selectedCategoryId) || other.selectedCategoryId == selectedCategoryId)&&const DeepCollectionEquality().equals(other._contacts, _contacts)&&(identical(other.activeSplitTransactionId, activeSplitTransactionId) || other.activeSplitTransactionId == activeSplitTransactionId)&&const DeepCollectionEquality().equals(other._activeSplitParticipants, _activeSplitParticipants)&&(identical(other.isLoadingSplitParticipants, isLoadingSplitParticipants) || other.isLoadingSplitParticipants == isLoadingSplitParticipants)&&const DeepCollectionEquality().equals(other._lastCategoryIds, _lastCategoryIds)&&(identical(other.lastTransactedAt, lastTransactedAt) || other.lastTransactedAt == lastTransactedAt)&&(identical(other.lastWalletId, lastWalletId) || other.lastWalletId == lastWalletId)&&const DeepCollectionEquality().equals(other._recentTransactions, _recentTransactions)&&(identical(other.isLoadingRecentTransactions, isLoadingRecentTransactions) || other.isLoadingRecentTransactions == isLoadingRecentTransactions)&&const DeepCollectionEquality().equals(other._allCategories, _allCategories)&&(identical(other.overviewLedgerId, overviewLedgerId) || other.overviewLedgerId == overviewLedgerId));
}


@override
int get hashCode => Object.hashAll([runtimeType,status,error,activeOperation,selectedMonth,dateBasis,const DeepCollectionEquality().hash(_ledgers),selectedLedgerId,showAllLedgers,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_wallets),const DeepCollectionEquality().hash(_transactions),searchQuery,selectedWalletId,selectedCategoryId,const DeepCollectionEquality().hash(_contacts),activeSplitTransactionId,const DeepCollectionEquality().hash(_activeSplitParticipants),isLoadingSplitParticipants,const DeepCollectionEquality().hash(_lastCategoryIds),lastTransactedAt,lastWalletId,const DeepCollectionEquality().hash(_recentTransactions),isLoadingRecentTransactions,const DeepCollectionEquality().hash(_allCategories),overviewLedgerId]);

@override
String toString() {
  return 'LedgerState(status: $status, error: $error, activeOperation: $activeOperation, selectedMonth: $selectedMonth, dateBasis: $dateBasis, ledgers: $ledgers, selectedLedgerId: $selectedLedgerId, showAllLedgers: $showAllLedgers, categories: $categories, wallets: $wallets, transactions: $transactions, searchQuery: $searchQuery, selectedWalletId: $selectedWalletId, selectedCategoryId: $selectedCategoryId, contacts: $contacts, activeSplitTransactionId: $activeSplitTransactionId, activeSplitParticipants: $activeSplitParticipants, isLoadingSplitParticipants: $isLoadingSplitParticipants, lastCategoryIds: $lastCategoryIds, lastTransactedAt: $lastTransactedAt, lastWalletId: $lastWalletId, recentTransactions: $recentTransactions, isLoadingRecentTransactions: $isLoadingRecentTransactions, allCategories: $allCategories, overviewLedgerId: $overviewLedgerId)';
}


}

/// @nodoc
abstract mixin class _$LedgerStateCopyWith<$Res> implements $LedgerStateCopyWith<$Res> {
  factory _$LedgerStateCopyWith(_LedgerState value, $Res Function(_LedgerState) _then) = __$LedgerStateCopyWithImpl;
@override @useResult
$Res call({
 AppStatus status, AppError? error, LedgerOperation? activeOperation, LedgerMonth selectedMonth, TransactionDateBasis dateBasis, List<Ledger> ledgers, String? selectedLedgerId, bool showAllLedgers, List<Category> categories, List<Wallet> wallets, List<Transaction> transactions, String searchQuery, String? selectedWalletId, String? selectedCategoryId, List<Contact> contacts, String? activeSplitTransactionId, List<SplitExpenseParticipant> activeSplitParticipants, bool isLoadingSplitParticipants, Map<String, String> lastCategoryIds, DateTime? lastTransactedAt, String? lastWalletId, List<Transaction> recentTransactions, bool isLoadingRecentTransactions, List<Category> allCategories, String? overviewLedgerId
});




}
/// @nodoc
class __$LedgerStateCopyWithImpl<$Res>
    implements _$LedgerStateCopyWith<$Res> {
  __$LedgerStateCopyWithImpl(this._self, this._then);

  final _LedgerState _self;
  final $Res Function(_LedgerState) _then;

/// Create a copy of LedgerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? error = freezed,Object? activeOperation = freezed,Object? selectedMonth = null,Object? dateBasis = null,Object? ledgers = null,Object? selectedLedgerId = freezed,Object? showAllLedgers = null,Object? categories = null,Object? wallets = null,Object? transactions = null,Object? searchQuery = null,Object? selectedWalletId = freezed,Object? selectedCategoryId = freezed,Object? contacts = null,Object? activeSplitTransactionId = freezed,Object? activeSplitParticipants = null,Object? isLoadingSplitParticipants = null,Object? lastCategoryIds = null,Object? lastTransactedAt = freezed,Object? lastWalletId = freezed,Object? recentTransactions = null,Object? isLoadingRecentTransactions = null,Object? allCategories = null,Object? overviewLedgerId = freezed,}) {
  return _then(_LedgerState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppStatus,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as AppError?,activeOperation: freezed == activeOperation ? _self.activeOperation : activeOperation // ignore: cast_nullable_to_non_nullable
as LedgerOperation?,selectedMonth: null == selectedMonth ? _self.selectedMonth : selectedMonth // ignore: cast_nullable_to_non_nullable
as LedgerMonth,dateBasis: null == dateBasis ? _self.dateBasis : dateBasis // ignore: cast_nullable_to_non_nullable
as TransactionDateBasis,ledgers: null == ledgers ? _self._ledgers : ledgers // ignore: cast_nullable_to_non_nullable
as List<Ledger>,selectedLedgerId: freezed == selectedLedgerId ? _self.selectedLedgerId : selectedLedgerId // ignore: cast_nullable_to_non_nullable
as String?,showAllLedgers: null == showAllLedgers ? _self.showAllLedgers : showAllLedgers // ignore: cast_nullable_to_non_nullable
as bool,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<Category>,wallets: null == wallets ? _self._wallets : wallets // ignore: cast_nullable_to_non_nullable
as List<Wallet>,transactions: null == transactions ? _self._transactions : transactions // ignore: cast_nullable_to_non_nullable
as List<Transaction>,searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,selectedWalletId: freezed == selectedWalletId ? _self.selectedWalletId : selectedWalletId // ignore: cast_nullable_to_non_nullable
as String?,selectedCategoryId: freezed == selectedCategoryId ? _self.selectedCategoryId : selectedCategoryId // ignore: cast_nullable_to_non_nullable
as String?,contacts: null == contacts ? _self._contacts : contacts // ignore: cast_nullable_to_non_nullable
as List<Contact>,activeSplitTransactionId: freezed == activeSplitTransactionId ? _self.activeSplitTransactionId : activeSplitTransactionId // ignore: cast_nullable_to_non_nullable
as String?,activeSplitParticipants: null == activeSplitParticipants ? _self._activeSplitParticipants : activeSplitParticipants // ignore: cast_nullable_to_non_nullable
as List<SplitExpenseParticipant>,isLoadingSplitParticipants: null == isLoadingSplitParticipants ? _self.isLoadingSplitParticipants : isLoadingSplitParticipants // ignore: cast_nullable_to_non_nullable
as bool,lastCategoryIds: null == lastCategoryIds ? _self._lastCategoryIds : lastCategoryIds // ignore: cast_nullable_to_non_nullable
as Map<String, String>,lastTransactedAt: freezed == lastTransactedAt ? _self.lastTransactedAt : lastTransactedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastWalletId: freezed == lastWalletId ? _self.lastWalletId : lastWalletId // ignore: cast_nullable_to_non_nullable
as String?,recentTransactions: null == recentTransactions ? _self._recentTransactions : recentTransactions // ignore: cast_nullable_to_non_nullable
as List<Transaction>,isLoadingRecentTransactions: null == isLoadingRecentTransactions ? _self.isLoadingRecentTransactions : isLoadingRecentTransactions // ignore: cast_nullable_to_non_nullable
as bool,allCategories: null == allCategories ? _self._allCategories : allCategories // ignore: cast_nullable_to_non_nullable
as List<Category>,overviewLedgerId: freezed == overviewLedgerId ? _self.overviewLedgerId : overviewLedgerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
