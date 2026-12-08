import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/garage/widgets/yard_badge.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One parking spot in the depot yard: the locomotive on its siding. The one on the stage stands in a pool of lamp
/// light with a marker above it; the one that drives has a green tick, a locked one is dimmed with a padlock and a
/// new one has a red dot.
class YardSpot extends StatelessWidget {
  const YardSpot({
    required this.loco,
    required this.scale,
    required this.current,
    required this.selected,
    required this.owned,
    required this.fresh,
    required this.onTap,
    super.key,
  });

  final Locomotive loco;
  final double scale;
  final bool current;
  final bool selected;
  final bool owned;
  final bool fresh;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double lw = 52 * scale;
    final Color accent = context.colors.accent;
    return Semantics(
      button: true,
      selected: current,
      label: owned ? loco.name(context.l10n) : '${loco.name(context.l10n)}, ${context.l10n.garageLocked}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          child: SizedBox(
            width: lw + 10,
            height: 42 * scale,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // a pool of lamp light on the ballast under the one on the stage
                AnimatedOpacity(
                  opacity: current ? 1 : 0,
                  duration: const Duration(milliseconds: 220),
                  child: OverflowBox(
                    maxWidth: lw * 2,
                    maxHeight: lw * 1.4,
                    child: Container(
                      width: lw * 2,
                      height: lw * 1.4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withValues(alpha: 0.6),
                            accent.withValues(alpha: 0.22),
                            accent.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.45, 1],
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedScale(
                  scale: current ? 1.12 : 1,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  child: LocoView(
                    loco: loco,
                    width: lw + 6,
                    height: 32 * scale,
                    scale: scale,
                    bare: true,
                    locked: !owned,
                    lights: owned ? 1 : 0,
                    animate: current,
                  ),
                ),
                if (current)
                  Positioned(
                    top: -16 * scale,
                    child: Icon(Icons.arrow_drop_down_rounded, size: 22 * scale, color: accent),
                  ),
                if (selected)
                  Positioned(
                    left: -4,
                    top: -4,
                    child: YardBadge(color: context.colors.success, icon: Icons.check_rounded, scale: scale),
                  ),
                if (!owned)
                  Positioned(
                    right: -4,
                    bottom: -4,
                    child: YardBadge(color: context.colors.panel, icon: Icons.lock_rounded, scale: scale),
                  ),
                if (fresh)
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      width: 10 * scale,
                      height: 10 * scale,
                      decoration: BoxDecoration(color: context.colors.danger, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
