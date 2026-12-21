import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/entities/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/widgets/stars_row.dart';
import '/ui/shared/extensions/junction_texts.dart';

/// One level on the menu: its number, its stars and its twist; the next one to play is marked, later ones are locked.
class LevelTile extends StatelessWidget {
  const LevelTile({
    required this.level,
    required this.stars,
    required this.isNext,
    required this.locked,
    required this.onTap,
    super.key,
  });

  final JunctionLevel level;

  /// Stars won, null while not cleared.
  final int? stars;
  final bool isNext;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final Color border = isNext ? context.colors.accent : (level.boss ? context.colors.danger : context.colors.line);
    return Semantics(
      button: !locked,
      label:
          '${context.l10n.junctionLevelTitle(level)}, ${context.l10n.junctionTag(level)}'
          '${locked ? ', ${context.l10n.junctionLocked}' : ''}',
      excludeSemantics: true,
      child: Opacity(
        opacity: locked ? 0.4 : 1,
        child: Material(
          color: context.colors.panel,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: locked ? null : onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border, width: isNext ? 2.5 : 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (level.boss)
                        Padding(
                          padding: const EdgeInsets.only(right: 2),
                          child: Icon(Icons.local_fire_department_rounded, size: 14, color: context.colors.danger),
                        ),
                      if (locked)
                        Icon(Icons.lock_rounded, size: 16, color: context.colors.textMuted)
                      else
                        Text('${level.number}', style: t.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 2),
                  StarsRow(count: stars ?? 0, size: 12),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.junctionTag(level),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelSmall?.copyWith(color: context.colors.textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
