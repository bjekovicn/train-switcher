import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '/app/audio/domain/sound_repository.dart';
import '/app/settings/domain/settings_repository.dart';
import '/ui/shared/state/settings/settings_state.dart';

/// App-wide settings (sound on or off). Created once in main.dart.
@injectable
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._settings, this._sounds) : super(SettingsState(soundOn: _settings.soundOn)) {
    _sounds.muted = !state.soundOn;
    _sounds.init();
  }

  final SettingsRepository _settings;
  final SoundRepository _sounds;

  Future<void> toggleSound() async {
    final bool on = !state.soundOn;
    _sounds.muted = !on;
    emit(SettingsState(soundOn: on));
    await _settings.setSoundOn(on);
  }
}
