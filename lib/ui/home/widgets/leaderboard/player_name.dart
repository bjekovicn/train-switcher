import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A nickname that is always shown whole: on one line when it fits, else on two, broken where a new word starts in it
/// (DistressingRestraint, mia.switch) or in the middle of a very long word, and smaller only when that is still too
/// wide.
class PlayerName extends StatelessWidget {
  const PlayerName(this.name, {required this.style, this.alignment = Alignment.center, super.key});

  final String name;
  final TextStyle? style;
  final AlignmentGeometry alignment;

  static final RegExp _wordStart = RegExp(
    r'(?<=\p{Ll})(?=\p{Lu})|(?<=\p{L})(?=\p{N})|(?<=[\s._-])(?=[^\s._-])',
    unicode: true,
  );

  /// A single word is made this much smaller before it is broken.
  static const double _shrink = 1.3;

  /// [name] on two lines, as even as its words allow; one word stays whole unless it is [long].
  static String _broken(String name, {required bool long}) {
    int? best;
    for (final Match m in _wordStart.allMatches(name)) {
      if (best == null || (m.start * 2 - name.length).abs() < (best * 2 - name.length).abs()) {
        best = m.start;
      }
    }
    if (best == null && long) {
      best = name.characters.take((name.characters.length / 2).ceil()).string.length;
    }
    return best == null ? name : '${name.substring(0, best).trimRight()}\n${name.substring(best)}';
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final TextPainter line = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final bool fits = line.width <= math.max(0, box.maxWidth);
      final bool long = line.width > box.maxWidth * _shrink;
      line.dispose();
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignment,
        child: Text(
          fits ? name : _broken(name, long: long),
          semanticsLabel: name,
          textAlign: alignment == Alignment.center ? TextAlign.center : TextAlign.start,
          style: style,
        ),
      );
    },
  );
}
