import 'package:material_ui/material_ui.dart';

/// A name on up to two lines, smaller when its longest word would not fit the tile (so no word is broken).
class WholeWordsText extends StatelessWidget {
  const WholeWordsText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        double widest = 0;
        for (final String word in text.split(' ')) {
          final TextPainter p = TextPainter(
            text: TextSpan(text: word, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          widest = widest < p.width ? p.width : widest;
          p.dispose();
        }
        final double scale = widest > box.maxWidth ? box.maxWidth / widest : 1;
        return Text(
          text,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: style,
          textScaler: TextScaler.linear(MediaQuery.textScalerOf(context).scale(1) * scale * 0.98),
        );
      },
    );
  }
}
