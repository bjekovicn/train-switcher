import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_panel.dart';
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
    final Color border = isNext ? context.colors.accent : (level.boss ? context.colors.danger : context.colors.ink);
    return Semantics(
      button: !locked,
      label:
          '${context.l10n.junctionLevelTitle(level)}, ${context.l10n.junctionTag(level)}'
          '${locked ? ', ${context.l10n.junctionLocked}' : ''}',
      excludeSemantics: true,
      child: Opacity(
        opacity: locked ? 0.4 : 1,
        child: CommonPanel(
          radius: 12,
          frame: border,
          onTap: locked ? null : onTap,
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (level.boss)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 2),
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
              // a long word shrinks, so it is never cut
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  context.l10n.junctionTag(level),
                  maxLines: 1,
                  style: t.labelSmall?.copyWith(color: context.colors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
