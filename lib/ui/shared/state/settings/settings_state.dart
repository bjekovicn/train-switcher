import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.musicOn, required this.effectsOn, this.languageCode});

  final bool musicOn;
  final bool effectsOn;

  /// Null follows the phone's language.
  final String? languageCode;

  SettingsState copyWith({bool? musicOn, bool? effectsOn, String? Function()? languageCode}) => SettingsState(
    musicOn: musicOn ?? this.musicOn,
    effectsOn: effectsOn ?? this.effectsOn,
    languageCode: languageCode == null ? this.languageCode : languageCode(),
  );

  @override
  List<Object?> get props => [musicOn, effectsOn, languageCode];
}
