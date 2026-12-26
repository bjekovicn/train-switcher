import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// One card of a split-flap counter. When [text] changes, the upper half falls over the lower one, like on the
/// boards of old airports and stations.
class CommonFlapCard extends StatefulWidget {
  const CommonFlapCard({required this.text, required this.style, super.key});

  final String text;

  /// Decides the size of the card too.
  final TextStyle style;

  static double widthFor(TextStyle style) => (style.fontSize ?? 16) * 0.78;
  static double heightFor(TextStyle style) => (style.fontSize ?? 16) * 1.36;

  @override
  State<CommonFlapCard> createState() => _CommonFlapCardState();
}

class _CommonFlapCardState extends State<CommonFlapCard> with SingleTickerProviderStateMixin {
  late final AnimationController _fall = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 230),
    value: 1,
  );
  late String _old = widget.text;

  @override
  void didUpdateWidget(CommonFlapCard old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) {
      _old = old.text;
      if (MediaQuery.disableAnimationsOf(context)) {
        _fall.value = 1;
      } else {
        _fall.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  Widget _face(BuildContext context, String text) {
    final List<Color> flap = context.colors.flap;
    final double r = (widget.style.fontSize ?? 16) * 0.16;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [flap[0], flap[0], flap[1], flap[1], flap[2], flap[2]],
          stops: const [0, 0.48, 0.48, 0.53, 0.53, 1],
        ),
      ),
      child: Center(
        child: Text(
          text,
          softWrap: false,
          textScaler: TextScaler.noScaling,
          style: widget.style.copyWith(color: context.colors.onFlap, height: 1),
        ),
      ),
    );
  }

  Widget _half(Widget face, {required bool top}) => Align(
    alignment: top ? Alignment.topCenter : Alignment.bottomCenter,
    child: ClipRect(
      child: Align(alignment: top ? Alignment.topCenter : Alignment.bottomCenter, heightFactor: 0.5, child: face),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final double w = CommonFlapCard.widthFor(widget.style);
    final double h = CommonFlapCard.heightFor(widget.style);
    Widget sized(String text) => SizedBox(width: w, height: h, child: _face(context, text));
    final Widget now = sized(widget.text);
    return SizedBox(
      width: w,
      height: h,
      child: AnimatedBuilder(
        animation: _fall,
        builder: (context, _) {
          final double k = _fall.value;
          if (k >= 1) {
            return now;
          }
          final Widget old = sized(_old);
          final bool first = k < 0.5;
          return Stack(
            children: [
              _half(now, top: true),
              _half(old, top: false),
              Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(1, math.cos(k * math.pi).abs(), 1),
                child: SizedBox(
                  width: w,
                  height: h,
                  child: _half(first ? old : now, top: first),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
