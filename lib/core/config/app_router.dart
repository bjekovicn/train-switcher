import 'package:material_ui/material_ui.dart';

import '/ui/garage/screens/garage_screen.dart';
import '/ui/home/screens/home_screen.dart';
import '/ui/info/screens/info_screen.dart';
import '/ui/junction/screens/junction_menu_screen.dart';
import '/ui/junction/screens/junction_screen.dart';
import '/ui/ride/screens/ride_screen.dart';
import '/ui/settings/screens/settings_screen.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/layout/orientation_lock.dart';
import '/ui/stats/screens/stats_screen.dart';
import '/ui/suggestions/screens/suggestions_screen.dart';

/// The route table: builds the screen of an [AppRoute] (a screen creates its own Cubit). Part of the composition root,
/// so it may know every feature.
abstract final class AppRouter {
  /// The first screen; it is opened by its name only, without an [AppRoute].
  static const AppRoute first = HomeRoute();

  /// For `MaterialApp.onGenerateRoute`.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final AppRoute? route = switch (settings.arguments) {
      final AppRoute r => r,
      _ => settings.name == first.name ? first : null,
    };
    return route == null ? null : MaterialPageRoute<dynamic>(settings: settings, builder: (_) => _screen(route));
  }

  // The menus are portrait, the games landscape.
  static Widget _screen(AppRoute route) => switch (route) {
    HomeRoute() => const HomeScreen(),
    // the ride turns the phone itself: its first words are read in portrait
    RideRoute(:final bonus) => RideScreen(bonus: bonus),
    InfoRoute() => const InfoScreen(),
    SuggestionsRoute() => const SuggestionsScreen(),
    SettingsRoute() => const SettingsScreen(),
    StatsRoute() => const StatsScreen(),
    // portrait also when it opens from the end of a ride
    GarageRoute(:final show) => OrientationLock(landscape: false, child: GarageScreen(show: show)),
    JunctionMenuRoute() => const OrientationLock(landscape: false, child: JunctionMenuScreen()),
    JunctionRoute(:final level) => OrientationLock(landscape: true, child: JunctionScreen(level: level)),
    // The endless mode is hidden for the first release; its code stays in the repo.
    // EndlessRoute() => const OrientationLock(landscape: true, child: EndlessScreen()),
  };
}
