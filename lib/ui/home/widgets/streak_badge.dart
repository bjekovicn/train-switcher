import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The days in a row of the daily reward ("Day 3/7"); day 7 is the chest.
class StreakBadge extends StatelessWidget {
  const StreakBadge({required this.day, super.key});

  final int day;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(color: context.colors.panel, borderRadius: BorderRadius.circular(13)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 20,
            color: day > 0 ? context.colors.accent : context.colors.lifeOff,
          ),
          const SizedBox(width: 4),
          Text(context.l10n.streakDay(day), style: context.textTheme.titleSmall),
        ],
      ),
    );
  }
}
