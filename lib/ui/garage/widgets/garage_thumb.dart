import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/locomotive.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/shared/extensions/locomotive_texts.dart';
import '/ui/shared/widgets/loco_view.dart';

/// One locomotive in the garage row: a tick on the one that drives, a padlock on a locked one, a red dot on a new one.
class GarageThumb extends StatelessWidget {
  const GarageThumb({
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
    return Semantics(
      button: true,
      selected: current,
      label: owned ? loco.name(context.l10n) : '${loco.name(context.l10n)}, ${context.l10n.garageLocked}',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: context.colors.panel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: current ? context.colors.accent : Colors.transparent, width: 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              LocoView(loco: loco, width: 66, height: 32, scale: 1.05, locked: !owned, lights: 1),
              if (selected)
                Positioned(left: 4, top: 0, child: Icon(Icons.check_rounded, size: 14, color: context.colors.success)),
              if (!owned)
                Positioned(
                  right: 4,
                  bottom: 2,
                  child: Icon(Icons.lock_rounded, size: 13, color: context.colors.textMuted),
                ),
              if (fresh)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 9,
                    height: 9,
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
