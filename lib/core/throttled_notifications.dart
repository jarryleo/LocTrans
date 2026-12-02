import 'dart:async';

import 'package:flutter/foundation.dart';

/// Coalesces a burst of changes into one notification, so listeners are not
/// rebuilt for every token a model produces.
mixin ThrottledNotifications on ChangeNotifier {
  static const Duration _interval = Duration(milliseconds: 32);

  Timer? _timer;
  bool _disposed = false;

  /// Notifies listeners shortly, unless a notification is already due.
  void notifyThrottled() {
    if (_disposed) return;
    _timer ??= Timer(_interval, () {
      _timer = null;
      notifyListeners();
    });
  }

  /// Delivers a pending notification now.
  void notifyNow() {
    _timer?.cancel();
    _timer = null;
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
