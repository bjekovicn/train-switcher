import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/common/common_plate.dart';
import '/ui/junction/state/junction_menu/junction_menu_state.dart';
import '/ui/junction/widgets/menu/daily_level_row.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';
import '/ui/shared/widgets/gifts/stash_slots.dart';

/// Over the map: back, the title with all the stars, and one sign with today's daily level and the stash the levels
/// fill (built like the sign on home).
class JunctionHeader extends StatelessWidget {
  const JunctionHeader({required this.state, required this.onPlay, super.key});

  static const double height = 46 + 10 + 108;

  /// Down to here the header lies on the dark of the menus: the middle of its sign.
  static const double edge = 46 + 10 + 54;

  final JunctionMenuState state;
  final ValueChanged<JunctionLevel> onPlay;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Column(
      children: [
        SizedBox(
          height: 46,
          child: Row(
            children: [
              RoundIconButton(
                icon: Icons.arrow_back_rounded,
                label: context.l10n.back,
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(context.l10n.junctionTitle, style: context.textTheme.headlineSmall),
                ),
              ),
              const SizedBox(width: 10),
              Icon(Icons.star_rounded, color: context.colors.accent, size: 24),
              const SizedBox(width: 4),
              CommonFlap.number(state.totalStars, style: context.textTheme.titleMedium!),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 108,
          child: CommonPlate(
            radius: 18,
            child: Column(
              children: [
                Expanded(
                  child: DailyLevelRow(
                    level: state.daily,
                    stars: state.dailyStars,
                    streak: state.streak,
                    onPlay: () => onPlay(state.daily),
                  ),
                ),
                Divider(height: 2, thickness: 2, color: context.colors.line),
                SizedBox(height: 38, child: StashSlots(stash: state.stash)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
