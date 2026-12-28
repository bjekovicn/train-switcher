import 'package:material_ui/material_ui.dart';

import '/ui/common/common_plate.dart';

/// A [CommonPlate] that can be pushed: it goes down under the finger and acts when the finger is lifted.
class CommonPlateButton extends StatefulWidget {
  const CommonPlateButton({
    required this.child,
    required this.onPressed,
    this.label,
    this.face,
    this.radius = 14,
    this.rim = 2.5,
    this.rimColor,
    super.key,
  });

  final Widget child;

  /// Null: it does nothing (it keeps its look).
  final VoidCallback? onPressed;

  /// Read aloud instead of the texts inside.
  final String? label;
  final List<Color>? face;
  final double radius;
  final double rim;
  final Color? rimColor;

  @override
  State<CommonPlateButton> createState() => _CommonPlateButtonState();
}

class _CommonPlateButtonState extends State<CommonPlateButton> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) {
      setState(() => _down = down);
    }
  }

  @override
  Widget build(BuildContext context) {
    final VoidCallback? press = widget.onPressed;
    return Semantics(
      button: true,
      enabled: press != null,
      label: widget.label,
      excludeSemantics: widget.label != null,
      onTap: press,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: press == null ? null : (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: press,
        child: CommonPlate(
          face: widget.face,
          radius: widget.radius,
          rim: widget.rim,
          rimColor: widget.rimColor,
          pressed: _down,
          child: widget.child,
        ),
      ),
    );
  }
}
