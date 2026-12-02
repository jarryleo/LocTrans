import 'package:flutter/material.dart';

/// Three dots that pulse in turn while the model is thinking.
class ThinkingDots extends StatefulWidget {
  const ThinkingDots({super.key, this.color});

  /// Dot color; the theme's primary color when left out.
  final Color? color;

  @override
  State<ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<ThinkingDots> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: 36,
      height: 20,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var dot = 0; dot < 3; dot++)
            ScaleTransition(
              scale: Tween<double>(begin: 0.55, end: 1).animate(
                CurvedAnimation(
                  parent: _controller,
                  curve: Interval(dot * 0.16, dot * 0.16 + 0.4, curve: Curves.easeOutBack),
                ),
              ),
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.35, end: 1).animate(
                  CurvedAnimation(
                    parent: _controller,
                    curve: Interval(dot * 0.16, dot * 0.16 + 0.4, curve: Curves.easeOut),
                  ),
                ),
                child: Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              ),
            ),
        ],
      ),
    );
  }
}
