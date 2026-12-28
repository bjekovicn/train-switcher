import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';
import '/ui/junction/widgets/stars_row.dart';
import '/ui/shared/extensions/junction_texts.dart';

/// One level on the map: a round sign with its number on the line, and under it a small plaque with its stars and its
/// twist. The next one to play is golden and larger, a boss is red, later ones are dark and locked.
class LevelStop extends StatelessWidget {
  const LevelStop({
    required this.level,
    required this.stars,
    required this.isNext,
    required this.locked,
    required this.onTap,
    super.key,
  });

  static const double width = 104;
  static const double height = 112;

  /// The middle of the sign, from the top.
  static const double middle = 34;

  final JunctionLevel level;

  /// Stars won, null while not cleared.
  final int? stars;
  final bool isNext;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final double size = isNext ? 62 : (level.boss ? 56 : 48);
    final Color ink = isNext ? context.colors.onAccent : (locked ? context.colors.textMuted : context.colors.rim);
    return Semantics(
      button: !locked,
      label:
          '${context.l10n.junctionLevelTitle(level)}, ${context.l10n.junctionTag(level)}'
          '${locked ? ', ${context.l10n.junctionLocked}' : ''}',
      onTap: locked ? null : onTap,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          children: [
            SizedBox(
              height: middle * 2 + 3,
              child: Center(
                child: SizedBox(
                  width: size,
                  height: size + 4,
                  child: CommonPlateButton(
                    onPressed: locked ? null : onTap,
                    radius: size / 2,
                    rim: isNext ? 3 : 2.5,
                    rimColor: locked ? (level.boss ? context.colors.danger : context.colors.railOff) : null,
                    face: isNext
                        ? context.colors.playGradient
                        : [level.boss && !locked ? context.colors.danger : context.colors.plate],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (level.boss)
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 15,
                            color: locked || isNext ? context.colors.danger : ink,
                          ),
                        // a number of the extra lines can be long
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${level.number}',
                              style: (isNext && !level.boss ? t.titleLarge : t.titleMedium)?.copyWith(
                                color: ink,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(color: context.colors.ink, borderRadius: BorderRadius.circular(9)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(7, 3, 7, 3),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (stars != null) StarsRow(count: stars!, size: 13),
                    // a long word shrinks, so it is never cut
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (locked)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 3),
                              child: Icon(Icons.lock_rounded, size: 11, color: context.colors.textMuted),
                            ),
                          Text(
                            context.l10n.junctionTag(level),
                            maxLines: 1,
                            style: t.labelSmall?.copyWith(
                              color: isNext
                                  ? context.colors.accent
                                  : (locked ? context.colors.textMuted : context.colors.text),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
