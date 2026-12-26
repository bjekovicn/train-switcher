import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/home/widgets/menu/mode_disc.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';

/// Under Play and built like it, in blue: the Junction levels, with what they give, or a note while today's daily level waits.
class JunctionButton extends StatelessWidget {
  const JunctionButton({super.key});

  Future<void> _open(BuildContext context) async {
    final HomeCubit cubit = context.read<HomeCubit>();
    await context.nav.go(const JunctionMenuRoute());
    cubit.junctionClosed();
  }

  @override
  Widget build(BuildContext context) {
    final bool daily = context.select<HomeCubit, bool>((c) => c.state.junctionDaily);
    final TextTheme t = context.textTheme;
    return SizedBox(
      height: 68,
      child: CommonPlateButton(
        face: context.colors.junctionGradient,
        radius: 22,
        rim: 3,
        onPressed: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              const ModeDisc(icon: Icons.alt_route_rounded, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.junctionTitle, style: t.titleLarge?.copyWith(height: 1.15)),
                    Text(
                      daily ? context.l10n.junctionDailyReady : context.l10n.junctionHomeHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall,
                    ),
                  ],
                ),
              ),
              if (daily)
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: context.colors.danger,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.rim, width: 2),
                  ),
                ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: context.colors.rim),
            ],
          ),
        ),
      ),
    );
  }
}
