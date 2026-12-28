import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// An enamel railway sign: a coloured [face] with a white rim and a dark outline, standing [drop] above its shadow.
/// The drop is part of the size, so a plate of height 56 takes exactly 56.
class CommonPlate extends StatelessWidget {
  const CommonPlate({
    required this.child,
    this.face,
    this.radius = 14,
    this.rim = 2.5,
    this.rimColor,
    this.outline = 2.5,
    this.drop = 4,
    this.pressed = false,
    super.key,
  });

  final Widget child;

  /// One colour, or two from top to bottom. The usual enamel when null.
  final List<Color>? face;
  final double radius;
  final double rim;

  /// The white of the signs when null.
  final Color? rimColor;
  final double outline;
  final double drop;

  /// Pushed down onto its shadow.
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = face ?? [context.colors.plate];
    final double down = pressed ? drop * 0.75 : 0;
    BorderRadius round(double inset) => BorderRadius.circular((radius - inset).clamp(0, radius));
    return Padding(
      padding: EdgeInsets.only(top: down, bottom: drop - down),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.ink,
          borderRadius: round(0),
          boxShadow: [BoxShadow(color: context.colors.ink, offset: Offset(0, drop - down))],
        ),
        child: Padding(
          padding: EdgeInsets.all(outline),
          child: DecoratedBox(
            decoration: BoxDecoration(color: rimColor ?? context.colors.rim, borderRadius: round(outline)),
            child: Padding(
              padding: EdgeInsets.all(rim),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.length == 1 ? colors.first : null,
                  gradient: colors.length == 1
                      ? null
                      : LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
                  borderRadius: round(outline + rim),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
