import 'package:flutter/foundation.dart';

import '../widgets/screen_layout.dart';

/// Which bottom-nav tab (Home or History) the top-level shell shows.
class NavState extends ChangeNotifier {
  NavTab _tab = NavTab.home;

  NavTab get tab => _tab;

  void select(NavTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
