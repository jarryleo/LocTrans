import 'package:flutter/material.dart';

/// Shared frame for the pages: a soft wash of the accent color behind the
/// top of the content.
class PageFrame extends StatelessWidget {
  const PageFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 360,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    scheme.primary.withValues(alpha: dark ? 0.17 : 0.12),
                    scheme.tertiary.withValues(alpha: dark ? 0.07 : 0.05),
                    theme.scaffoldBackgroundColor.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Scrolls the page when its content is taller than the viewport, keeps it
/// to a readable width on wide windows, and fills the viewport otherwise.
class ContentColumn extends StatelessWidget {
  const ContentColumn({super.key, required this.builder, this.maxWidth = maxContentWidth});

  /// Width pages are kept to on wide windows, past which text gets hard to
  /// follow.
  static const double maxContentWidth = 760;

  /// Builds the page content. [viewportHeight] is the height available to it
  /// before the page has to scroll.
  final Widget Function(BuildContext context, double viewportHeight) builder;

  final double maxWidth;

  static const EdgeInsets _padding = EdgeInsets.fromLTRB(16, 4, 16, 24);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: _padding,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxWidth,
              minHeight: constraints.maxHeight - _padding.vertical,
            ),
            child: builder(
              context,
              (constraints.maxHeight - _padding.vertical).clamp(0.0, double.infinity),
            ),
          ),
        ),
      ),
    );
  }
}
