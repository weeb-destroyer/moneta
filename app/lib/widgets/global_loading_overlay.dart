import 'package:flutter/material.dart';

import '../base/base.dart';
import 'progress_indicator.dart';

/// Alpha applied to the modal barrier scrim while global loading is active.
const _overlayOpacity = 0.32;

/// Displays an interaction-blocking overlay while global loading is active.
///
/// This widget only observes [GlobalLoadingController]. Feature-level loading
/// state and indicators remain independent beneath the overlay.
class GlobalLoadingOverlay extends StatelessWidget {
  /// Creates an overlay that covers [child] when [controller] is loading.
  const GlobalLoadingOverlay({required this.controller, required this.child, super.key});

  /// The controller that determines whether the overlay is visible.
  final GlobalLoadingController controller;

  /// The application content displayed beneath the overlay.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isLoading) {
          return child;
        }

        return Stack(
          children: [
            child,
            Positioned.fill(
              child: ModalBarrier(
                dismissible: false,
                color: Theme.of(context).colorScheme.scrim.withValues(alpha: _overlayOpacity),
              ),
            ),
            const Center(child: AppProgressIndicator()),
          ],
        );
      },
    );
  }
}
