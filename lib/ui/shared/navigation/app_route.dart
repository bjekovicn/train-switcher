import '/app/garage/domain/entities/locomotive.dart';
import '/app/junction/domain/entities/junction_level.dart';
import '/app/ride/domain/entities/ride_bonus.dart';

/// Where a screen wants to go. A screen names the destination and its data; the composition root
/// (`core/config/app_router.dart`) builds the screen, so a feature never imports another feature's screens.
sealed class AppRoute {
  const AppRoute(this.name);

  /// The screen's name in Analytics (screen views) and in the crash breadcrumbs: never change it.
  final String name;
}

class HomeRoute extends AppRoute {
  const HomeRoute() : super('/');
}

/// A ride; [bonus] is for its first game (a shield from a rewarded ad on home).
class RideRoute extends AppRoute {
  const RideRoute({this.bonus}) : super('/ride');

  final List<RideBonus>? bonus;
}

/// How to play.
class InfoRoute extends AppRoute {
  const InfoRoute() : super('/info');
}

class SuggestionsRoute extends AppRoute {
  const SuggestionsRoute() : super('/suggestions');
}

class SettingsRoute extends AppRoute {
  const SettingsRoute() : super('/settings');
}

class StatsRoute extends AppRoute {
  const StatsRoute() : super('/stats');
}

/// The garage; [show] is the locomotive to show first (a new one from the end screen).
class GarageRoute extends AppRoute {
  const GarageRoute({this.show}) : super('/garage');

  final Locomotive? show;
}

/// The Junction menu: the daily level, the chapters and their levels.
class JunctionMenuRoute extends AppRoute {
  const JunctionMenuRoute() : super('/junction');
}

/// One Junction level.
class JunctionRoute extends AppRoute {
  const JunctionRoute(this.level) : super('/junction/play');

  final JunctionLevel level;
}

// The endless mode is hidden for the first release; its code stays in the repo.
// class EndlessRoute extends AppRoute {
//   const EndlessRoute() : super('/endless');
// }
