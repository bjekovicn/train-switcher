import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// Big yellow words with a dark outline, readable over any scene (banners, the tutorial).
class OutlinedTitle extends StatelessWidget {
  const OutlinedTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: context.textTheme.headlineMedium?.copyWith(
        color: context.colors.accent,
        shadows: [
          for (final Offset o in const [Offset(2, 0), Offset(-2, 0), Offset(0, -2), Offset(0, 2), Offset(0, 5)])
            Shadow(color: context.colors.ink, offset: o),
        ],
      ),
    );
  }
}
