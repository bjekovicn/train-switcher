import 'package:fpdart/fpdart.dart';

import '/core/error_handling/failure.dart';

/// The text of the daily reminder, in the player's language.
class ReminderText {
  const ReminderText({required this.title, required this.body, required this.channel});

  final String title;
  final String body;

  /// Name of the notification channel in the phone's settings.
  final String channel;
}

/// A local notification at 6 PM only for a player who stays away (Nick, 8.12.: never nag an active player): after a
/// few days without opening the game, then less often, then never until the player is back.
abstract interface class ReminderRepository {
  /// Switched on in the settings (on by default).
  bool get on;

  Future<Either<Failure, Unit>> setOn(bool on, ReminderText text);

  /// Called on every visit: cancels the planned reminders and plans one at 6 PM on each of [afterDays] days from today
  /// (for example 3, 7 and 14). Asks for the notification permission once (Android 13+), after the player's first game.
  Future<Either<Failure, Unit>> plan(ReminderText text, {required List<int> afterDays, required bool askPermission});

  /// Once per app start: logs `app_open_source` (opened from the reminder or not), and again for every tap on the
  /// reminder while the app is running. Never fails.
  Future<void> logLaunch();
}
