import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A column title above the leaderboard; a long one shrinks to its column instead of breaking the line.
class LeaderboardTitle extends StatelessWidget {
  const LeaderboardTitle(this.text, {required this.width, this.end = false, super.key});

  final String text;
  final double width;

  /// Aligned to the right (numbers) instead of centred.
  final bool end;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: end ? AlignmentDirectional.centerEnd : Alignment.center,
        child: Text(text, maxLines: 1, style: context.textTheme.labelSmall?.copyWith(color: context.colors.textMuted)),
      ),
    );
  }
}
