import 'package:material_ui/material_ui.dart';

import '/ui/common/common_flap.dart';

/// A [CommonFlap] that counts up from zero to [value] when it appears.
class CommonFlapRoll extends StatefulWidget {
  const CommonFlapRoll({required this.value, required this.style, this.digits = 0, this.onFlip, super.key});

  final int value;
  final TextStyle style;
  final int digits;

  /// Called at every step of the count (a quiet click).
  final VoidCallback? onFlip;

  @override
  State<CommonFlapRoll> createState() => _CommonFlapRollState();
}

class _CommonFlapRollState extends State<CommonFlapRoll> with SingleTickerProviderStateMixin {
  static const int _steps = 14;

  late final AnimationController _roll = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _roll.addListener(() {
      final int step = (Curves.easeOut.transform(_roll.value) * _steps).floor();
      if (step != _step) {
        setState(() => _step = step);
        widget.onFlip?.call();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) || widget.value == 0) {
      _step = _steps;
    } else if (_roll.isDismissed) {
      _roll.forward();
    }
  }

  @override
  void dispose() {
    _roll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CommonFlap.number(
    widget.value * _step ~/ _steps,
    style: widget.style,
    digits: widget.digits > '${widget.value}'.length ? widget.digits : '${widget.value}'.length,
  );
}
