import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// How much rocket time is left, under the score.
class RocketBar extends StatelessWidget {
  const RocketBar({required this.left, super.key});

  /// 0..1.
  final double left;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: context.l10n.bannerRocket,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          width: 120,
          height: 6,
          child: LinearProgressIndicator(
            value: left,
            backgroundColor: context.colors.text.withValues(alpha: 0.15),
            color: context.colors.accent,
          ),
        ),
      ),
    ),
  );
}
