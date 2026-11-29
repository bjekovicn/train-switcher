import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/audio/domain/sound_repository.dart';
import '/app/settings/domain/settings_repository.dart';
import '/ui/shared/state/settings/settings_state.dart';

/// App-wide settings: music, sound effects and language. Created once in main.dart.
@injectable
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._settings, this._sounds)
    : super(
        SettingsState(musicOn: _settings.musicOn, effectsOn: _settings.effectsOn, languageCode: _settings.languageCode),
      ) {
    _sounds
      ..musicOn = state.musicOn
      ..effectsOn = state.effectsOn
      ..init();
  }

  final SettingsRepository _settings;
  final SoundRepository _sounds;

  Future<void> setMusic(bool on) async {
    _sounds.musicOn = on;
    emit(state.copyWith(musicOn: on));
    await _settings.setMusicOn(on);
  }

  Future<void> setEffects(bool on) async {
    _sounds.effectsOn = on;
    emit(state.copyWith(effectsOn: on));
    await _settings.setEffectsOn(on);
  }

  /// Null goes back to the phone's language.
  Future<void> setLanguage(String? code) async {
    emit(state.copyWith(languageCode: () => code));
    await _settings.setLanguageCode(code);
  }
}
