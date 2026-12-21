import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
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
    return Semantics(
      button: true,
      child: Material(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _open(context),
          child: Container(
            height: 58,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: context.colors.accent.withValues(alpha: 0.6), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(Icons.alt_route_rounded, color: context.colors.accent, size: 30),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.junctionTitle.toUpperCase(), style: t.titleMedium),
                      Text(
                        daily ? context.l10n.junctionDailyReady : context.l10n.junctionHomeHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelMedium?.copyWith(color: daily ? context.colors.accent : context.colors.textMuted),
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
      ),
    );
  }
}
