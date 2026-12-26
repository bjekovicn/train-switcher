import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';
import '/ui/home/state/home_cubit.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';

/// Under Play: the Junction levels, with what they give, or a note while today's daily level waits.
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
      height: 62,
      child: CommonPlateButton(
        radius: 18,
        onPressed: () => _open(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Icon(Icons.alt_route_rounded, color: context.colors.accent, size: 30),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.junctionTitle, style: t.titleMedium),
                    Text(
                      daily ? context.l10n.junctionDailyReady : context.l10n.junctionHomeHint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(color: daily ? context.colors.accent : context.colors.textMuted),
                    ),
                  ],
                ),
              ),
              if (daily)
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: context.colors.danger, shape: BoxShape.circle),
                ),
              const SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, color: context.colors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}
