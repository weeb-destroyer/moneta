import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../base/base.dart';
import '../../constants/constants.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import '../ledger/bloc/ledger_bloc.dart';
import '../ledger/ledger_view.dart';
import '../loans/loans_view.dart';
import '../reminders/reminders_view.dart';
import '../workspace_settings/workspace_settings_view.dart';
import 'bloc/home_bloc.dart';
import 'widgets/home_overview_view.dart';
import 'widgets/home_sidebar.dart';

/// Hairline thickness for dividers separating the shell chrome from page content.
const _hairlineWidth = 1.0;

/// Single-line cap for breadcrumb titles.
const _singleLine = 1;

/// Authenticated workspace shell hosting the navigation sidebar, breadcrumb header, and active section.
@RoutePage()
class HomeScreen extends StatelessWidget {
  /// Creates the authenticated workspace shell screen.
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<HomeBloc>()..add(const HomeEvent.started())),
        BlocProvider(create: (_) => getIt<LedgerBloc>()),
      ],
      child: BlocErrorListener<HomeBloc, HomeState>(
        messageBuilder: (context, error, _) =>
            error.type == FailureType.network ? null : context.l10n.home_signOutError,
        child: BlocErrorListener<LedgerBloc, LedgerState>(
          messageBuilder: _ledgerErrorMessage,
          child: AppAdaptiveLayout.builder(
            builder: (context, windowSize) {
              final isExpanded = windowSize.isExpanded;

              return Scaffold(
                backgroundColor: colors.surface,
                drawer: isExpanded
                    ? null
                    : Drawer(
                        width: AppSize.sidebarWidth,
                        child: HomeSidebar(onDestinationSelected: () => Navigator.of(context).pop()),
                      ),
                body: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isExpanded) ...[
                      const SizedBox(width: AppSize.sidebarWidth, child: HomeSidebar()),
                      VerticalDivider(width: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _HomeBreadcrumbBar(showMenuButton: !isExpanded),
                          const Expanded(child: SafeArea(top: false, child: _HomeSectionBody())),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Resolves a localized error message for [LedgerBloc] failures, returning `null` for shared network errors.
  String? _ledgerErrorMessage(BuildContext context, AppError error, LedgerState state) {
    if (error.type == FailureType.network) return null;
    if (error.code == TransactionArchivedWalletFailure.failureCode) {
      return context.l10n.ledger_error_archivedWallet;
    }
    if (error.code == TransactionArchivedCategoryFailure.failureCode) {
      return context.l10n.ledger_error_archivedCategory;
    }
    if (error.code == TransactionInvalidReferenceFailure.failureCode) {
      return context.l10n.ledger_error_invalidReference;
    }
    if (error.code == TransactionInvalidAmountFailure.failureCode) {
      return context.l10n.ledger_error_invalidAmount;
    }
    if (error.code == TransactionSplitSettledFailure.failureCode) {
      return context.l10n.ledger_error_splitSettled;
    }
    return switch (state.activeOperation) {
      LedgerOperation.createTransaction ||
      LedgerOperation.updateTransaction ||
      LedgerOperation.createSplitExpense ||
      LedgerOperation.updateSplitExpense ||
      LedgerOperation.createLendingDebt ||
      LedgerOperation.createContact => context.l10n.ledger_saveError,
      LedgerOperation.deleteTransaction || LedgerOperation.deleteSplitExpense => context.l10n.ledger_deleteError,
      null ||
      LedgerOperation.load ||
      LedgerOperation.refresh ||
      LedgerOperation.selectLedger ||
      LedgerOperation.changeMonth ||
      LedgerOperation.changeDateBasis ||
      LedgerOperation.searchTransactions ||
      LedgerOperation.filterTransactions ||
      LedgerOperation.loadSplitParticipants => context.l10n.ledger_loadError,
    };
  }
}

/// Top bar displaying the workspace breadcrumb and, on narrow viewports, the drawer toggle button.
class _HomeBreadcrumbBar extends StatelessWidget {
  /// Creates the top breadcrumb bar.
  const _HomeBreadcrumbBar({required this.showMenuButton});

  /// Whether a leading drawer toggle button should be shown.
  final bool showMenuButton;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final l10n = context.l10n;

    return Material(
      color: colors.surfaceContainerLow,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            bottom: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSize.topBarHeight),
              child: Padding(
                padding: showMenuButton ? AppInsets.topBar : AppInsets.wideTopBar,
                child: Row(
                  children: [
                    if (showMenuButton) ...[
                      IconButton(
                        tooltip: l10n.home_openNavigation,
                        onPressed: () => Scaffold.of(context).openDrawer(),
                        icon: Icon(LucideIcons.menu, size: AppSize.navIconSize, color: colors.onSurface),
                      ),
                      AppGaps.inlineItems,
                    ],
                    Text(
                      l10n.app_name,
                      maxLines: _singleLine,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    AppGaps.inlineItems,
                    Text('/', style: context.textTheme.bodyMedium?.copyWith(color: colors.outline)),
                    AppGaps.inlineItems,
                    Expanded(
                      child: BlocSelector<HomeBloc, HomeState, HomeSection>(
                        selector: (state) => state.activeSection,
                        builder: (context, activeSection) {
                          return Text(
                            homeSectionLabel(context, activeSection),
                            maxLines: _singleLine,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.bodyMedium?.semiBold.copyWith(color: colors.primary),
                          );
                        },
                      ),
                    ),
                    AppGaps.inlineControl,
                    BlocSelector<LedgerBloc, LedgerState, bool>(
                      selector: (state) => state.isCreatingTransaction,
                      builder: (context, isCreating) {
                        return AppButton(
                          key: Key(AppKeys.home.createTransactionButton),
                          size: AppButtonSize.small,
                          icon: const Icon(LucideIcons.plus, size: AppSize.smallIconSize),
                          label: l10n.home_createTransaction,
                          isLoading: isCreating,
                          onPressed: isCreating ? null : () => openCreateTransactionDialog(context),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Divider(height: _hairlineWidth, thickness: _hairlineWidth, color: colors.outlineVariant),
        ],
      ),
    );
  }
}

/// Renders the active navigation section body; non-settings sections remain empty placeholders.
class _HomeSectionBody extends StatelessWidget {
  /// Creates the active section body switcher.
  const _HomeSectionBody();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<HomeBloc, HomeState, HomeSection>(
      selector: (state) => state.activeSection,
      builder: (context, activeSection) {
        return switch (activeSection) {
          HomeSection.overview => const HomeOverviewView(),
          HomeSection.ledger => const LedgerView(),
          HomeSection.loans => const LoansView(),
          HomeSection.reminders => const RemindersView(),
          HomeSection.settings => const WorkspaceSettingsView(),
          HomeSection.budgets => const SizedBox.shrink(),
        };
      },
    );
  }
}
