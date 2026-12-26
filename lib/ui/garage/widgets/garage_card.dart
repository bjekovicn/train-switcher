import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/core/theme/app_typography.dart';
import '/ui/common/common_panel.dart';
import '/ui/garage/widgets/card_badge.dart';
import '/ui/garage/widgets/flag/flag_icon.dart';
import '/ui/garage/widgets/garage_land.dart';
import '/ui/shared/extensions/locomotive_texts.dart';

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
        child: CommonPanel(
          color: current ? context.colors.button : context.colors.panel,
          frame: current ? context.colors.accent : null,
          radius: 16,
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                      child: GarageLand(loco: loco, scale: 1.3, locked: !owned),
                    ),
                  ),
                  const SizedBox(height: 5),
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
                  const SizedBox(height: 6),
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
