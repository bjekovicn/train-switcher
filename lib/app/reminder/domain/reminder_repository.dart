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

/// One local notification at 6 PM, only on days without a finished game. Never more than one a day.
abstract interface class ReminderRepository {
  /// Switched on in the settings (on by default).
  bool get on;

  Future<Either<Failure, Unit>> setOn(bool on, ReminderText text);

  /// Plans the next reminder: today at 6 PM when the player has not played today, else tomorrow.
  /// Asks for the notification permission once (Android 13+), after the player's first game.
  Future<Either<Failure, Unit>> plan(ReminderText text, {required bool playedToday, required bool askPermission});

  /// Once per app start: logs `app_open_source` (opened from the reminder or not), and again for every tap on the
  /// reminder while the app is running. Never fails.
  Future<void> logLaunch();
}
