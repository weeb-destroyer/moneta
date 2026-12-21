import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../base/base.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import 'bloc/workspace_settings_bloc.dart';
import 'widgets/settings_categories_card.dart';
import 'widgets/settings_ledgers_card.dart';
import 'widgets/settings_wallets_card.dart';

/// Workspace settings view displaying ledgers, categories, and wallets from Supabase.
class WorkspaceSettingsView extends StatelessWidget {
  /// Creates the workspace settings view.
  const WorkspaceSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WorkspaceSettingsBloc>()..add(const WorkspaceSettingsEvent.started()),
      child: BlocErrorListener<WorkspaceSettingsBloc, WorkspaceSettingsState>(
        messageBuilder: (context, error, state) {
          if (error.type == FailureType.network) return null;
          if (error.code == LedgerBaseCurrencyLockedFailure.failureCode) {
            return context.l10n.settings_ledgers_error_currencyLocked;
          }
          if (error.code == LedgerLastRemainingFailure.failureCode) {
            return context.l10n.settings_ledgers_error_lastRemaining;
          }
          if (error.code == CategoryTypeLockedFailure.failureCode) {
            return context.l10n.settings_categories_error_typeLocked;
          }
          if (error.code == CategoryHasChildrenFailure.failureCode) {
            return context.l10n.settings_categories_error_hasChildren;
          }
          if (error.code == CategoryInUseFailure.failureCode) {
            return context.l10n.settings_categories_error_inUse;
          }
          if (error.code == CategoryInvalidParentFailure.failureCode) {
            return context.l10n.settings_categories_error_invalidParent;
          }
          if (error.code == CategorySystemProtectedFailure.failureCode) {
            return context.l10n.settings_categories_error_systemProtected;
          }
          if (error.code == WalletCurrencyLockedFailure.failureCode) {
            return context.l10n.settings_wallets_error_currencyLocked;
          }
          if (error.code == WalletInUseFailure.failureCode) {
            return context.l10n.settings_wallets_error_inUse;
          }
          return switch (state.activeOperation) {
            null ||
            WorkspaceSettingsOperation.load ||
            WorkspaceSettingsOperation.selectLedger => context.l10n.settings_loadError,
            WorkspaceSettingsOperation.createCategory ||
            WorkspaceSettingsOperation.updateCategory ||
            WorkspaceSettingsOperation.deleteCategory => context.l10n.settings_categories_saveError,
            WorkspaceSettingsOperation.createWallet ||
            WorkspaceSettingsOperation.updateWallet ||
            WorkspaceSettingsOperation.deleteWallet => context.l10n.settings_wallets_saveError,
            WorkspaceSettingsOperation.createLedger ||
            WorkspaceSettingsOperation.updateLedger ||
            WorkspaceSettingsOperation.duplicateLedger ||
            WorkspaceSettingsOperation.deleteLedger => context.l10n.settings_ledgers_saveError,
          };
        },
        child: AppAdaptiveLayout.builder(
          builder: (context, windowSize) {
            final padding = windowSize.isExpanded ? AppInsets.desktopPage : AppInsets.mobilePage;

            return BlocBuilder<WorkspaceSettingsBloc, WorkspaceSettingsState>(
              buildWhen: (previous, current) =>
                  previous.status != current.status || previous.ledgers.isEmpty != current.ledgers.isEmpty,
              builder: (context, state) {
                if ((state.isInitial || state.isLoading) && state.ledgers.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isFailure && state.ledgers.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: padding,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.settings_loadError,
                            textAlign: TextAlign.center,
                            style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
                          ),
                          AppGaps.contentBlock,
                          AppButton(
                            label: context.l10n.common_retry,
                            onPressed: () => context.read<WorkspaceSettingsBloc>().add(
                              const WorkspaceSettingsEvent.retryRequested(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: padding,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: AppContentWidth.reading),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SettingsLedgersCard(),
                          AppGaps.sections,
                          SettingsCategoriesCard(),
                          AppGaps.sections,
                          SettingsWalletsCard(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
