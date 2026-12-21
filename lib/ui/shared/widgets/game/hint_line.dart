import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A short how-to line at the bottom of the screen during the first seconds of a game.
class HintLine extends StatelessWidget {
  const HintLine({required this.text, required this.visible, super.key});

  final String text;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 600),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
          ),
        ),
      ),
    );
  }
}
