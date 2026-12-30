import 'package:material_ui/material_ui.dart';

import '/ui/shared/widgets/game/outlined_title.dart';

/// A few big words of the tutorial that pop in and stay. A new [key] pops again.
class TutorialPhrase extends StatelessWidget {
  const TutorialPhrase({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduce ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
        builder: (context, k, child) => Opacity(
          opacity: k.clamp(0, 1),
          child: Transform.scale(scale: 0.7 + 0.3 * k, child: child),
        ),
        child: OutlinedTitle(text),
      ),
    );
  }
}
