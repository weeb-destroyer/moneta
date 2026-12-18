import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../layout/layout.dart';

/// Square size of the compact brand badge in the login header bar.
const _compactBadgeSize = 32.0;

/// Wallet glyph size inside the compact brand badge.
const _compactIconSize = 18.0;

/// Square size of the prominent brand badge above the sign-in card heading.
const _regularBadgeSize = 44.0;

/// Wallet glyph size inside the prominent brand badge.
const _regularIconSize = 24.0;

/// Rounded-square Moneta wallet brand mark rendered in the login header and sign-in card.
class LoginBrandBadge extends StatelessWidget {
  /// Creates the Moneta brand badge.
  const LoginBrandBadge({this.compact = false, super.key});

  /// Whether to render the smaller header-bar size instead of the sign-in card size.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final badgeSize = compact ? _compactBadgeSize : _regularBadgeSize;
    final iconSize = compact ? _compactIconSize : _regularIconSize;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: badgeSize,
        child: DecoratedBox(
          decoration: BoxDecoration(color: colors.primary, borderRadius: AppCorner.badge),
          child: Center(
            child: Icon(LucideIcons.wallet, size: iconSize, color: colors.onPrimary),
          ),
        ),
      ),
    );
  }
}
