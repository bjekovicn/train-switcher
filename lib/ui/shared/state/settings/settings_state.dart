import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.musicOn,
    required this.effectsOn,
    this.vibrationOn = true,
    this.reminderOn = true,
    this.languageCode,
  });

  final bool musicOn;
  final bool effectsOn;
  final bool vibrationOn;

  /// One notification at 6 PM on days without a game.
  final bool reminderOn;

  /// Null follows the phone's language.
  final String? languageCode;

  SettingsState copyWith({
    bool? musicOn,
    bool? effectsOn,
    bool? vibrationOn,
    bool? reminderOn,
    String? Function()? languageCode,
  }) => SettingsState(
    musicOn: musicOn ?? this.musicOn,
    effectsOn: effectsOn ?? this.effectsOn,
    vibrationOn: vibrationOn ?? this.vibrationOn,
    reminderOn: reminderOn ?? this.reminderOn,
    languageCode: languageCode == null ? this.languageCode : languageCode(),
  );

  @override
  List<Object?> get props => [musicOn, effectsOn, vibrationOn, reminderOn, languageCode];
}
