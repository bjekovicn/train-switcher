import 'package:flutter/services.dart';

import '/core/diagnostics/frame_watch.dart';

/// Turns the screen without stopping the app.
///
/// Flutter asks Android on the main thread, where Dart also runs, and that call returns only when Android has done its
/// part of the turn: half a second on a fast phone, seconds on a slow or busy one, and nothing in the app moves
/// meanwhile (Crashlytics showed it as a stall of 2 to 3 s when a ride starts or ends). `MainActivity` makes the same
/// call on a thread of its own. Where it is missing (not Android), Flutter's own call is used.
abstract final class ScreenOrientation {
  static const MethodChannel _channel = MethodChannel('trainswitcher/screen');
  static const Duration _longest = Duration(seconds: 6);

  /// Completes when Android has taken the request; the screen itself turns a moment later.
  static Future<void> set({required bool landscape}) async {
    FrameWatch.screenTurns(turning: true);
    try {
      // an answer that never comes must not keep a screen waiting for good
      await _channel.invokeMethod<void>('orientation', landscape).timeout(_longest, onTimeout: () {});
    } catch (_) {
      await SystemChrome.setPreferredOrientations(
        landscape
            ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
            : [DeviceOrientation.portraitUp],
      );
    } finally {
      FrameWatch.screenTurns(turning: false);
    }
  }
}
