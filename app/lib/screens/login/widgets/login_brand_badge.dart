import 'package:flutter/material.dart';

import '../../../layout/layout.dart';

/// Square size of the compact brand badge in the login header bar.
const _compactBadgeSize = 32.0;

/// Square size of the prominent brand badge above the sign-in card heading.
const _regularBadgeSize = 44.0;

/// Rounded-square Moneta wallet brand mark rendered in the login header, sign-in card, and sidebar.
class LoginBrandBadge extends StatelessWidget {
  /// Creates the Moneta brand badge.
  const LoginBrandBadge({this.compact = false, super.key});

  /// Bundled asset path for the Moneta brand icon.
  static const _brandIconAsset = 'assets/branding/app_icon.png';

  /// Whether to render the smaller header-bar size instead of the sign-in card size.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badgeSize = compact ? _compactBadgeSize : _regularBadgeSize;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: badgeSize,
        child: ClipRRect(
          borderRadius: AppCorner.badge,
          child: Image.asset(_brandIconAsset, width: badgeSize, height: badgeSize, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
