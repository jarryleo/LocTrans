import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Shows streamed text at a steady pace instead of in the chunks a model sends.
///
/// The model decides when tokens are ready; this decides when they become
/// visible, spreading a burst over a few frames so a reply reads as typing.
/// Only this widget rebuilds on each frame — the page still rebuilds at the
/// controller's slower pace — so the smoothing costs one text layout per
/// frame, and nothing at all while no text is arriving.
///
/// The reveal keeps roughly [_lagSeconds] of text behind the arrivals: a fast
/// model is followed faster, a burst spreads out, and the last chunk finishes
/// within [_finishSeconds] once [active] clears.
class StreamingText extends StatefulWidget {
  const StreamingText({
    super.key,
    required this.text,
    this.style,
    this.active = false,
    this.cursorColor,
    this.cursorHeight = 19,
    this.onGrow,
  });

  /// Everything received so far. More may arrive while [active] is true.
  final String text;

  final TextStyle? style;

  /// Whether the text is still streaming in. When it clears, the rest of the
  /// text appears quickly and the cursor goes away.
  final bool active;

  /// Colour of the caret at the end of the text.
  final Color? cursorColor;

  /// Height of the caret, matching the text's line height.
  final double cursorHeight;

  /// Called when more characters become visible, so a page can follow them
  /// down while the user is reading the newest lines.
  final VoidCallback? onGrow;

  @override
  State<StreamingText> createState() => _StreamingTextState();
}

class _StreamingTextState extends State<StreamingText> with SingleTickerProviderStateMixin {
  /// How much text the reveal may trail the arrivals by, in seconds of output.
  /// Larger is smoother but delays the end of a reply.
  static const double _lagSeconds = 0.45;

  /// How long the text left behind at the end of a reply takes to appear.
  static const double _finishSeconds = 0.08;

  static const double _minRate = 45;
  static const double _finishMinRate = 420;
  static const double _maxRate = 1600;

  /// A frame that arrives after the app was busy is only partly counted, so a
  /// long pause cannot dump a large block of text at once.
  static const Duration _maxStep = Duration(milliseconds: 80);

  late final Ticker _ticker;
  Duration _last = Duration.zero;
  String _shown = '';
  double _rate = _minRate;
  double _carry = 0;

  @override
  void initState() {
    super.initState();
    // Text that is already complete appears at once; text that is still
    // arriving starts empty and is revealed.
    _shown = widget.active ? '' : widget.text;
    _ticker = createTicker(_tick);
    if (widget.active && widget.text.isNotEmpty) {
      _updateRate();
      _startTicker();
    }
  }

  @override
  void didUpdateWidget(StreamingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.text.startsWith(_shown)) {
      // The text was replaced rather than extended: start the new one over.
      _ticker.stop();
      _carry = 0;
      _shown = widget.active ? '' : widget.text;
      if (widget.active && widget.text.isNotEmpty) {
        _updateRate();
        _startTicker();
      }
      return;
    }
    if (widget.text.length > _shown.length) {
      _updateRate();
      if (!_ticker.isActive) _startTicker();
    } else if (widget.text.length == _shown.length) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  /// Starts the reveal from a fresh clock, so a ticker that was stopped while
  /// the text caught up does not compare against an old elapsed time.
  void _startTicker() {
    _carry = 0;
    _last = Duration.zero;
    _ticker.start();
  }

  /// Sets the rate that drains the current backlog in about [_lagSeconds], or
  /// faster once the reply is done.
  void _updateRate() {
    final backlog = widget.text.length - _shown.length;
    final seconds = widget.active ? _lagSeconds : _finishSeconds;
    final minimum = widget.active ? _minRate : _finishMinRate;
    _rate = (backlog / seconds).clamp(minimum, _maxRate);
  }

  void _tick(Duration elapsed) {
    final step = elapsed > _last ? elapsed - _last : Duration.zero;
    _last = elapsed;
    if (step <= Duration.zero) return;

    var backlog = widget.text.length - _shown.length;
    if (backlog <= 0) {
      _ticker.stop();
      return;
    }
    // After a pause, or when a burst landed while frames were slow, pick a
    // rate that still clears the backlog in reasonable time.
    if (backlog / _rate > 0.7) _updateRate();

    final seconds = (step > _maxStep ? _maxStep : step).inMicroseconds / 1e6;
    _carry += _rate * seconds;
    final count = _carry.floor();
    if (count <= 0) return;
    _carry -= count;

    var cut = _shown.length;
    for (var i = 0; i < count && cut < widget.text.length; i++) {
      cut = _nextBoundary(widget.text, cut);
    }
    if (cut <= _shown.length) return;

    setState(() => _shown = widget.text.substring(0, cut));
    widget.onGrow?.call();
    if (_shown.length >= widget.text.length) {
      _carry = 0;
      _ticker.stop();
    }
  }

  /// Moves to the start of the next character, keeping surrogate pairs
  /// together so an emoji is never cut in half.
  static int _nextBoundary(String text, int index) {
    if (index >= text.length) return index;
    final unit = text.codeUnitAt(index);
    if (unit >= 0xD800 && unit <= 0xDBFF && index + 1 < text.length) {
      final low = text.codeUnitAt(index + 1);
      if (low >= 0xDC00 && low <= 0xDFFF) return index + 2;
    }
    return index + 1;
  }

  @override
  Widget build(BuildContext context) {
    final cursorColor = widget.cursorColor ?? Theme.of(context).colorScheme.primary;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: _shown),
          if (widget.active && widget.text.isNotEmpty)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Container(
                width: 2.5,
                height: widget.cursorHeight,
                margin: const EdgeInsets.only(left: 2),
                color: cursorColor,
              ),
            ),
        ],
      ),
      style: widget.style,
    );
  }
}
