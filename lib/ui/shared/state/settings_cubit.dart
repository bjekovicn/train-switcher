import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/audio/domain/repositories/sound_repository.dart';
import '/app/haptics/domain/entities/haptic.dart';
import '/app/haptics/domain/repositories/haptics_repository.dart';
import '/app/reminder/domain/entities/reminder_text_entity.dart';
import '/app/reminder/domain/repositories/reminder_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/ui/shared/state/settings_state.dart';

/// App-wide settings: music, sound effects, vibration, the daily reminder, language and ad privacy.
/// Created once in main.dart.
@injectable
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._settings, this._sounds, this._haptics, this._reminder, this._ads)
    : super(
        SettingsState(
          musicOn: _settings.musicOn,
          effectsOn: _settings.effectsOn,
          vibrationOn: _settings.vibrationOn,
          reminderOn: _reminder.on,
          languageCode: _settings.languageCode,
          adPrivacy: _ads.privacyOptionsRequired,
        ),
      ) {
    _adsChanged = _ads.changes.listen((_) => emit(state.copyWith(adPrivacy: _ads.privacyOptionsRequired)));
    _haptics.on = state.vibrationOn;
    _sounds
      ..musicOn = state.musicOn
      ..effectsOn = state.effectsOn
      ..init();
  }

  final SettingsRepository _settings;
  final SoundRepository _sounds;
  final HapticsRepository _haptics;
  final ReminderRepository _reminder;
  final AdsRepository _ads;
  late final StreamSubscription<void> _adsChanged;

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

  Future<void> setVibration(bool on) async {
    _haptics.on = on;
    emit(state.copyWith(vibrationOn: on));
    if (on) {
      _haptics.play(Haptic.gift);
    }
    await _settings.setVibrationOn(on);
  }

  /// The daily reminder at 6 PM ([text] in the player's language).
  Future<void> setReminder(bool on, ReminderTextEntity text) async {
    emit(state.copyWith(reminderOn: on));
    await _reminder.setOn(on, text);
  }

  /// The next game starts with the guided junctions again.
  Future<void> replayTutorial() => _settings.setTutorialDone(false);

  /// The consent form again, to change the ad choices.
  Future<void> showAdPrivacy() => _ads.showPrivacyOptions();

  @override
  Future<void> close() async {
    await _adsChanged.cancel();
    return super.close();
  }

  /// Null goes back to the phone's language.
  Future<void> setLanguage(String? code) async {
    emit(state.copyWith(languageCode: () => code));
    await _settings.setLanguageCode(code);
  }
}
