import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/ui/home/state/home/home_cubit.dart';
import '/ui/home/state/home/home_state.dart';
import '/ui/home/widgets/bonus_line.dart';
import '/ui/home/widgets/missions_button.dart';
import '/ui/home/widgets/missions_dialog.dart';

/// Under the Play button: today's missions and the bonus waiting for the next game.
class DailyRow extends StatelessWidget {
  const DailyRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (a, b) => a.missions != b.missions || a.bonus != b.bonus || a.stars != b.stars,
      builder: (context, s) => Row(
        children: [
          MissionsButton(
            missions: s.missions,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => MissionsDialog(missions: s.missions, stars: s.stars, rewardDay: s.rewardDay),
            ),
          ),
          const SizedBox(width: 14),
          if (s.bonus.isNotEmpty) Flexible(child: BonusLine(bonus: s.bonus)),
        ],
      ),
    );
  }
}
