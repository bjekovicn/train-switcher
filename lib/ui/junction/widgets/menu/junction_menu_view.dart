import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/core/ads/ad_banner.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/state/junction_menu/junction_menu_cubit.dart';
import '/ui/junction/state/junction_menu/junction_menu_state.dart';
import '/ui/junction/widgets/menu/junction_header.dart';
import '/ui/junction/widgets/menu/map/junction_map.dart';
import '/ui/junction/widgets/menu/map/land/map_land_paint.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/buttons/big_button.dart';
import '/ui/shared/widgets/layout/menu_stage.dart';

/// The Junction menu: the map of the levels, over it today's daily level and the stash the levels fill, and under it
/// the button for the next level and the banner.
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
    return BlocBuilder<JunctionMenuCubit, JunctionMenuState>(
      builder: (context, s) => MenuStage(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: JunctionMap(
                      state: s,
                      covered: 12 + JunctionHeader.height,
                      onPlay: (level) => _play(context, level),
                    ),
                  ),
                  // the header stands on the dark of the menus; its sign hangs over the edge
                  Positioned(
                    left: -mapOverscan,
                    right: -mapOverscan,
                    top: -mapOverscan,
                    height: mapOverscan + 12 + JunctionHeader.edge,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.colors.background,
                        border: Border(bottom: BorderSide(color: context.colors.ink, width: 3)),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 12,
                    child: JunctionHeader(state: s, onPlay: (level) => _play(context, level)),
                  ),
                ],
              ),
            ),
            // opaque, also past the sides and the bottom of the stage: the map ends here
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.background,
                boxShadow: [
                  BoxShadow(
                    color: context.colors.ink,
                    spreadRadius: mapOverscan,
                    offset: const Offset(0, mapOverscan - 3),
                  ),
                  BoxShadow(
                    color: context.colors.background,
                    spreadRadius: mapOverscan,
                    offset: const Offset(0, mapOverscan),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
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
            ),
          ],
        ),
      ),
    );
  }
}
