import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The ride is played in landscape, the menus in portrait. While [child] is shown the phone turns to [landscape] or
/// portrait, and when it closes, back to what the screen under it needs (portrait at the bottom: home). [child] is
/// built once the screen has turned (or after a short wait, in case the device does not turn), so a game never starts
/// on a portrait screen.
class OrientationLock extends StatefulWidget {
  const OrientationLock({required this.landscape, required this.child, super.key});

  final bool landscape;
  final Widget child;

  // what the open locks need, the newest last
  static final List<bool> _open = [];

  static Future<void> _apply() => SystemChrome.setPreferredOrientations(
    _open.isNotEmpty && _open.last
        ? [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]
        : [DeviceOrientation.portraitUp],
  );

  @override
  State<OrientationLock> createState() => _OrientationLockState();
}

class _OrientationLockState extends State<OrientationLock> {
  bool _ready = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    OrientationLock._open.add(widget.landscape);
    OrientationLock._apply();
    _timer = Timer(const Duration(milliseconds: 900), () => mounted ? setState(() => _ready = true) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    OrientationLock._open.remove(widget.landscape);
    OrientationLock._apply();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    _ready = _ready || (size.width >= size.height) == widget.landscape;
    return _ready ? widget.child : ColoredBox(color: context.colors.background, child: const SizedBox.expand());
  }
}
