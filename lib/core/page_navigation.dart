import 'package:flutter/foundation.dart';

/// Which page the shell shows.
///
/// The shell keeps every page alive, so a draft or a conversation survives a
/// switch. Pages use this to send the user somewhere else, such as the model
/// banner pointing at settings.
class PageNavigation extends ChangeNotifier {
  static const int translate = 0;
  static const int chat = 1;
  static const int settings = 2;

  int _page = translate;

  /// The page currently shown.
  int get page => _page;

  /// Shows [page]. It does nothing when that page is already showing.
  void show(int page) {
    if (page == _page) return;
    _page = page;
    notifyListeners();
  }

  /// Sends the user to settings, where models and appearance are configured.
  void showSettings() => show(settings);
}
