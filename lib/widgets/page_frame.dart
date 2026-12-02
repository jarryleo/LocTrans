import 'package:flutter/material.dart';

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
