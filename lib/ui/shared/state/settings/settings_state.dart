import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const SettingsState({
    required this.musicOn,
    required this.effectsOn,
    this.vibrationOn = true,
    this.reminderOn = true,
    this.languageCode,
    this.adPrivacy = false,
    this.testMode = false,
  });

  final bool musicOn;
  final bool effectsOn;
  final bool vibrationOn;

  /// One notification at 6 PM on days without a game.
  final bool reminderOn;

  /// Null follows the phone's language.
  final String? languageCode;

  /// "Ad privacy" is shown (consent rules require it, EEA/UK).
  final bool adPrivacy;

  /// Test mode for testers: no life lost, the speedometer up to the top speed, nothing recorded.
  final bool testMode;

  SettingsState copyWith({
    bool? musicOn,
    bool? effectsOn,
    bool? vibrationOn,
    bool? reminderOn,
    String? Function()? languageCode,
    bool? adPrivacy,
    bool? testMode,
  }) => SettingsState(
    musicOn: musicOn ?? this.musicOn,
    effectsOn: effectsOn ?? this.effectsOn,
    vibrationOn: vibrationOn ?? this.vibrationOn,
    reminderOn: reminderOn ?? this.reminderOn,
    languageCode: languageCode == null ? this.languageCode : languageCode(),
    adPrivacy: adPrivacy ?? this.adPrivacy,
    testMode: testMode ?? this.testMode,
  );

  @override
  List<Object?> get props => [musicOn, effectsOn, vibrationOn, reminderOn, languageCode, adPrivacy, testMode];
}
