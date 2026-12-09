import 'package:flutter/widgets.dart';

import '/core/diagnostics/diagnostics.dart';

/// Keeps the current screen in the Crashlytics keys and every screen change in the breadcrumbs.
class DiagnosticsObserver extends NavigatorObserver {
  static String _name(Route<dynamic>? r) => r?.settings.name ?? r?.runtimeType.toString() ?? '-';

  void _now(String what, Route<dynamic>? shown) {
    final String name = _name(shown);
    Diagnostics.setKey('screen', name);
    Diagnostics.log('screen', '$what → $name');
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => _now('push', route);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _now('pop ${_name(route)}', previousRoute);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) => _now('replace', newRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _now('remove ${_name(route)}', previousRoute);
}
