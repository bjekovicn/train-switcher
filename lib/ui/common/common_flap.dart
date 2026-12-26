import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap_card.dart';

/// A split-flap counter: every digit of [text] is a card that flips when it changes. Anything else (a slash, a unit)
/// stands between the cards as plain text.
class CommonFlap extends StatelessWidget {
  const CommonFlap(this.text, {required this.style, this.digits = 0, this.color, super.key});

  /// [value] with at least [digits] cards.
  const CommonFlap.number(int value, {required this.style, this.digits = 0, this.color, super.key}) : text = '$value';

  final String text;
  final TextStyle style;

  /// At least this many characters, filled with zeros on the left.
  final int digits;

  /// Colour of what stands between the cards.
  final Color? color;

  static final RegExp _digit = RegExp('[0-9]');

  Widget _number(String word, double size, TextStyle plain) => Row(
    mainAxisSize: MainAxisSize.min,
    textDirection: TextDirection.ltr,
    children: [
      for (int i = 0; i < word.length; i++)
        Padding(
          // counted from the right, so a card keeps its place when the number gets longer
          key: ValueKey(word.length - i),
          padding: EdgeInsets.symmetric(horizontal: size * 0.045),
          child: _digit.hasMatch(word[i]) ? CommonFlapCard(text: word[i], style: style) : Text(word[i], style: plain),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final String all = text.padLeft(digits, '0');
    final double size = style.fontSize ?? 16;
    final TextStyle plain = style.copyWith(color: color ?? context.colors.onFlap, height: 1);
    final List<String> words = all.split(' ');
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: context.colors.ink, borderRadius: BorderRadius.circular(size * 0.28)),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.09, vertical: size * 0.13),
          // words follow the language (a unit stands left of its number in Arabic and Hebrew), digits always read
          // left to right
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (int i, String word) in words.indexed) ...[
                if (i > 0) Text(' ', style: plain),
                if (word.contains(_digit)) _number(word, size, plain) else Text(word, style: plain),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
