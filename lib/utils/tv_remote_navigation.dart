import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Provides predictable DPAD traversal and OK/Center activation on Android TV.
class TvRemoteNavigationScope extends StatelessWidget {
  const TvRemoteNavigationScope({
    super.key,
    required this.child,
    this.autofocus = true,
  });

  final Widget child;
  final bool autofocus;

  static final Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        const SingleActivator(LogicalKeyboardKey.arrowUp):
            const DirectionalFocusIntent(TraversalDirection.up),
        const SingleActivator(LogicalKeyboardKey.arrowDown):
            const DirectionalFocusIntent(TraversalDirection.down),
        const SingleActivator(LogicalKeyboardKey.arrowLeft):
            const DirectionalFocusIntent(TraversalDirection.left),
        const SingleActivator(LogicalKeyboardKey.arrowRight):
            const DirectionalFocusIntent(TraversalDirection.right),
        const SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
        const SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        const SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        const SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
      };

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ReadingOrderTraversalPolicy(),
      child: Shortcuts(
        shortcuts: _shortcuts,
        child: Focus(autofocus: autofocus, child: child),
      ),
    );
  }
}
