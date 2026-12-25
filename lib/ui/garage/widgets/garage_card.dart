import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/core/theme/app_typography.dart';
import '/ui/garage/widgets/card_badge.dart';
import '/ui/garage/widgets/flag_icon.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One locomotive in the garage list: on a short track, its name under it with a small flag for a national one. The
/// one on the stage is framed in yellow; the one that drives has a green tick, a locked one is dimmed with a padlock,
/// a new one has a red dot.
class GarageCard extends StatelessWidget {
  const GarageCard({
    required this.loco,
    required this.current,
    required this.selected,
    required this.owned,
    required this.fresh,
    required this.onTap,
    super.key,
  });

  final Locomotive loco;
  final bool current;
  final bool selected;
  final bool owned;
  final bool fresh;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String name = loco.name(context.l10n);
    final String? country = loco.country;
    return Semantics(
      button: true,
      selected: current,
      label: owned ? name : '$name, ${context.l10n.garageLocked}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: current ? context.colors.button : context.colors.panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: current ? context.colors.accent : context.colors.line, width: current ? 2 : 1),
          ),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LocoView(
                    loco: loco,
                    width: 104,
                    height: 44,
                    scale: 1.25,
                    locked: !owned,
                    lights: 1,
                    animate: current,
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (country != null) ...[FlagIcon(code: country, width: 14), const SizedBox(width: 5)],
                          Text(
                            name,
                            maxLines: 1,
                            style: AppTypography.tight(context.textTheme.labelSmall)?.copyWith(
                              color: current
                                  ? context.colors.accent
                                  : owned
                                  ? context.colors.text
                                  : context.colors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (selected)
                Positioned(
                  left: 6,
                  top: 6,
                  child: CardBadge(color: context.colors.success, icon: Icons.check_rounded, scale: 1),
                ),
              if (!owned)
                Positioned(
                  right: 6,
                  top: 6,
                  child: CardBadge(color: context.colors.background, icon: Icons.lock_rounded, scale: 1),
                ),
              if (fresh)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: context.colors.danger, shape: BoxShape.circle),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
