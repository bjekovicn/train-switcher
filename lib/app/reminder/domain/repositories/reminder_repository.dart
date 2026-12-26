import 'package:fpdart/fpdart.dart';

import '/app/reminder/domain/entities/reminder_text_entity.dart';
import '/core/error_handling/failure.dart';

/// A local notification at 6 PM only for a player who stays away (Nick, 8.12.: never nag an active player): after a
/// few days without opening the game, then less often, then never until the player is back.
abstract interface class ReminderRepository {
  /// Switched on in the settings (on by default).
  bool get on;

  Future<Either<Failure, Unit>> setOn(bool on, ReminderTextEntity text);

  /// Called on every visit: cancels the planned reminders and plans one at 6 PM on each of [afterDays] days from today
  /// (for example 3, 7 and 14). Asks for the notification permission once (Android 13+), after the player's first game.
  Future<Either<Failure, Unit>> plan(
    ReminderTextEntity text, {
    required List<int> afterDays,
    required bool askPermission,
  });

  /// Every time the app is opened, for Analytics (`LogAppOpens`): true from the reminder, false from anywhere else.
  /// Delivered at once.
  Stream<bool> get opens;

  /// Once per app start: tells [opens] whether the app was opened from the reminder; every tap on the reminder while
  /// the app is running comes there too. Never fails.
  Future<void> checkLaunch();
}
