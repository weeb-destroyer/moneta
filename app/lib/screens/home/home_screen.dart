import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../base/base.dart';
import '../../di/injection.dart';
import '../../l10n/l10n.dart';
import '../../layout/layout.dart';
import '../../widgets/widgets.dart';
import '../workspace_settings/workspace_settings_view.dart';
import 'bloc/home_bloc.dart';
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

    return BlocProvider(
      create: (_) => getIt<HomeBloc>()..add(const HomeEvent.started()),
      child: BlocErrorListener<HomeBloc, HomeState>(
        messageBuilder: (context, error, _) =>
            error.type == FailureType.network ? null : context.l10n.home_signOutError,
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
    );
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
          HomeSection.settings => const WorkspaceSettingsView(),
          HomeSection.overview ||
          HomeSection.ledger ||
          HomeSection.budgets ||
          HomeSection.loans => const SizedBox.shrink(),
        };
      },
    );
  }
}
