import 'package:material_ui/material_ui.dart';

import '/ui/shared/navigation/app_route.dart';

extension AppNavigationContext on BuildContext {
  NavigatorState get nav => Navigator.of(this);
}

/// Navigation to another screen, by [AppRoute].
extension AppNavigation on NavigatorState {
  /// Opens [route] on top; completes when the player comes back.
  Future<T?> go<T extends Object?>(AppRoute route) => pushNamed<T>(route.name, arguments: route);

  /// Opens [route] in place of the current screen.
  Future<T?> replaceWith<T extends Object?>(AppRoute route) =>
      pushReplacementNamed<T, Object?>(route.name, arguments: route);

  /// Opens [route] and closes every other screen.
  Future<T?> resetTo<T extends Object?>(AppRoute route) =>
      pushNamedAndRemoveUntil<T>(route.name, (_) => false, arguments: route);
}
