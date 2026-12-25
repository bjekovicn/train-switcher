/// The text of the daily reminder, in the player's language.
class ReminderTextEntity {
  const ReminderTextEntity({required this.title, required this.body, required this.channel});

  final String title;
  final String body;

  /// Name of the notification channel in the phone's settings.
  final String channel;
}
