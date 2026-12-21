import 'package:injectable/injectable.dart';
import 'package:vibration/vibration.dart';

import '/app/haptics/domain/entities/haptic.dart';
import '/app/haptics/domain/repositories/haptics_repository.dart';
import '/core/diagnostics/diagnostics.dart';

@LazySingleton(as: HapticsRepository)
class HapticsRepositoryImpl implements HapticsRepository {
  @override
  bool on = true;

  bool? _has;
  bool _failed = false;

  @override
  void play(Haptic h) {
    if (on) {
      _play(h);
    }
  }

  Future<void> _play(Haptic h) async {
    try {
      _has ??= await Vibration.hasVibrator();
      if (_has != true) {
        return;
      }
      // pattern: wait, buzz, wait, buzz… (ms)
      await switch (h) {
        Haptic.lifeLost => Vibration.vibrate(pattern: [0, 70, 60, 70]),
        Haptic.gameOver => Vibration.vibrate(duration: 400),
        Haptic.record => Vibration.vibrate(pattern: [0, 90, 80, 90, 80, 90]),
        Haptic.gift => Vibration.vibrate(duration: 25),
        Haptic.shieldSaved => Vibration.vibrate(pattern: [0, 20, 40, 20]),
        Haptic.combo => Vibration.vibrate(duration: 12),
      };
    } catch (e) {
      // a phone that cannot vibrate is no error; one breadcrumb is enough
      if (!_failed) {
        _failed = true;
        Diagnostics.log('haptics', '$e');
      }
    }
  }
}
