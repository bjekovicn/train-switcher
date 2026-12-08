import 'package:material_ui/material_ui.dart';

/// One line of text that shrinks to fit instead of wrapping.
class FitLine extends StatelessWidget {
  const FitLine(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, style: style),
    );
  }
}
