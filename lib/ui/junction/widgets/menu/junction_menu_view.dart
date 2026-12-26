import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/garage/domain/entities/locomotive.dart';
import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_levels.dart';
import '/core/ads/ad_banner.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/junction/state/junction_menu/junction_menu_cubit.dart';
import '/ui/junction/state/junction_menu/junction_menu_state.dart';
import '/ui/junction/widgets/menu/chapter_rewards.dart';
import '/ui/junction/widgets/menu/chapter_tabs.dart';
import '/ui/junction/widgets/menu/daily_level_card.dart';
import '/ui/junction/widgets/menu/level_tile.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/buttons/round_icon_button.dart';
import '/ui/shared/widgets/gifts/stash_row.dart';
import '/ui/shared/widgets/layout/menu_stage.dart';

/// The Junction menu: today's daily level, the stash the levels fill, the chapters with their levels and rewards, and
/// the next level to play.
class JunctionMenuView extends StatelessWidget {
  const JunctionMenuView({super.key});

  Future<void> _play(BuildContext context, JunctionLevel level) async {
    final JunctionMenuCubit cubit = context.read<JunctionMenuCubit>();
    await context.nav.go(JunctionRoute(level));
    cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final JunctionMenuCubit cubit = context.read<JunctionMenuCubit>();
    final List<Locomotive> locos = Locomotive.values.where((l) => l.fromJunction).toList();
    return BlocBuilder<JunctionMenuCubit, JunctionMenuState>(
      builder: (context, s) {
        final bool extraLocked = s.tab == JunctionLevels.chapters && s.next.number <= JunctionLevels.fixed.length;
        final Locomotive? loco = s.tab < locos.length ? locos[s.tab] : null;
        return MenuStage(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      label: context.l10n.back,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(context.l10n.junctionTitle, style: context.textTheme.headlineSmall)),
                    Icon(Icons.star_rounded, color: context.colors.accent, size: 24),
                    const SizedBox(width: 4),
                    CommonFlap.number(s.totalStars, style: context.textTheme.titleMedium!),
                  ],
                ),
                const SizedBox(height: 14),
                DailyLevelCard(
                  level: s.daily,
                  stars: s.dailyStars,
                  streak: s.streak,
                  onPlay: () => _play(context, s.daily),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text(
                      context.l10n.junctionStash,
                      style: context.textTheme.labelLarge?.copyWith(color: context.colors.textMuted),
                    ),
                    const SizedBox(width: 8),
                    StashRow(stash: s.stash),
                  ],
                ),
                const SizedBox(height: 14),
                ChapterTabs(tab: s.tab, onTab: cubit.showTab),
                const SizedBox(height: 10),
                ChapterRewards(loco: loco, owned: loco != null && s.owned.contains(loco)),
                const SizedBox(height: 10),
                Expanded(
                  child: extraLocked
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded, color: context.colors.textMuted, size: 36),
                              const SizedBox(height: 6),
                              Text(
                                context.l10n.junctionExtraLocked,
                                style: context.textTheme.titleSmall?.copyWith(color: context.colors.textMuted),
                              ),
                            ],
                          ),
                        )
                      : GridView.count(
                          crossAxisCount: 5,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 0.82,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (final JunctionLevel l in cubit.tabLevels)
                              LevelTile(
                                level: l,
                                stars: s.stars[l.number],
                                isNext: l.number == s.next.number,
                                locked: l.number > s.next.number,
                                onTap: () => _play(context, l),
                              ),
                          ],
                        ),
                ),
                BigButton(
                  label: context.l10n.junctionPlayLevel(s.next.number),
                  primary: true,
                  onPressed: () => _play(context, s.next),
                ),
                if (s.banner != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AdBanner(key: ValueKey(s.banner), unitId: s.banner!, onPaid: cubit.bannerPaid),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
