import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/events/endless_event.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/state/junction/junction_cubit.dart';
import '/ui/junction/state/junction/junction_state.dart';
import '/ui/junction/widgets/game/junction_end_overlay.dart';
import '/ui/junction/widgets/game/junction_hud.dart';
import '/ui/junction/widgets/game/level_painter.dart';
import '/ui/junction/widgets/game/night_painter.dart';
import '/ui/junction/widgets/game/pause_info.dart';
import '/ui/junction/widgets/game/swap_painter.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/extensions/junction_texts.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/game/banner_pop.dart';
import '/ui/shared/widgets/game/game_loop.dart';
import '/ui/shared/widgets/game/game_stage.dart';
import '/ui/shared/widgets/game/wide_stage.dart';
import '/ui/shared/widgets/overlays/continue_offer.dart';
import '/ui/shared/widgets/overlays/new_loco_card.dart';
import '/ui/shared/widgets/overlays/pause_overlay.dart';
import '/ui/shared/widgets/painting/endless_painter.dart';
import '/ui/shared/widgets/painting/land/land.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

/// A Junction level: the endless map, the level's goal on top, the start banner, pause, the continue offer and the
/// end screen.
class JunctionView extends StatefulWidget {
  const JunctionView({super.key});

  @override
  State<JunctionView> createState() => _JunctionViewState();
}

class _JunctionViewState extends State<JunctionView> {
  final ValueNotifier<int> _frame = ValueNotifier(0);

  @override
  void dispose() {
    _frame.dispose();
    super.dispose();
  }

  String _lossText(BuildContext context, EndlessLoss? loss) {
    if (loss == null) {
      return '';
    }
    final l10n = context.l10n;
    final String train = loss.rainbow
        ? l10n.rainbowTrain
        : (loss.colorsOnTrain.length > 1
              ? l10n.trainColours(l10n.colorName(loss.colorsOnTrain[0]), l10n.colorName(loss.colorsOnTrain[1]))
              : l10n.colorName(loss.colorsOnTrain.first));
    return l10n.lossWrongStation(train, loss.station == null ? '' : l10n.colorName(loss.station!));
  }

  @override
  Widget build(BuildContext context) {
    final JunctionCubit cubit = context.read<JunctionCubit>();
    return Stack(
      fit: StackFit.expand,
      children: [
        WideStage(
          builder: (context, size, _) {
            final Rect board = Alignment.center.inscribe(
              const Size(GameStage.width, GameStage.height),
              Offset.zero & size,
            );
            return GameLoop(
              repaint: _frame,
              onTick: cubit.tick,
              onBackground: cubit.pause,
              child: BlocBuilder<JunctionCubit, JunctionState>(
                builder: (context, state) => Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => cubit.tapAt(d.localPosition.dx - board.left, d.localPosition.dy - board.top),
                        child: RepaintBoundary(
                          child: Center(
                            child: CustomPaint(
                              size: board.size,
                              painter: EndlessPainter(
                                game: cubit.game.sim,
                                art: ArtPalette.of(context),
                                land: Land.of(state.level),
                                scoreStyle: context.textTheme.titleMedium!,
                                clock: () => cubit.now,
                                flips: cubit.flips,
                                repaint: _frame,
                                neutralTunnels: true,
                              ),
                              foregroundPainter: NightPainter(
                                game: cubit.game.sim,
                                colors: ArtPalette.of(context),
                                amount: () => cubit.night,
                                repaint: _frame,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        // apart, so the counters over it are not drawn again every frame
                        child: RepaintBoundary(
                          child: Center(
                            child: CustomPaint(
                              size: board.size,
                              painter: SwapPainter(game: () => cubit.game, colors: context.colors, repaint: _frame),
                              foregroundPainter: LevelPainter(
                                game: () => cubit.game,
                                colors: ArtPalette.of(context),
                                clock: () => cubit.now,
                                broken: cubit.broken,
                                repaint: _frame,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      child: JunctionHud(
                        level: state.level,
                        counted: state.counted,
                        lives: state.lives,
                        onPause: cubit.pause,
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 168,
                      child: BannerPop(
                        key: ValueKey((state.bannerId, state.swapId)),
                        text: state.swapId > 0
                            ? (state.swapBack
                                  ? context.l10n.junctionChangeBack
                                  : state.swapShuffle
                                  ? context.l10n.junctionChangeShuffle
                                  : (state.swapBorrow == null
                                        ? context.l10n.junctionChangeSwap
                                        : context.l10n.junctionChangeBorrow(context.l10n.colorName(state.swapBorrow!))))
                            : (state.level.boss
                                  ? context.l10n.junctionBoss
                                  : context.l10n.junctionOpening(state.level)),
                      ),
                    ),
                    if (state.offer)
                      Positioned.fill(
                        child: ContinueOffer(
                          time: cubit.continueOffer,
                          onYes: cubit.acceptContinue,
                          onNo: cubit.retryInstead,
                          title: context.l10n.junctionMistake,
                          yesLabel: context.l10n.junctionContinueStar,
                          note: context.l10n.junctionContinueNote,
                          noLabel: context.l10n.junctionRetryStars,
                        ),
                      ),
                    if (state.over)
                      Positioned.fill(
                        child: JunctionEndOverlay(
                          key: ValueKey(state.bannerId),
                          state: state,
                          lossText: _lossText(context, state.loss),
                          adsOn: cubit.adsOn,
                          header: state.newLocos.isEmpty
                              ? null
                              : NewLocoCard(
                                  locos: state.newLocos,
                                  onSee: () => context.nav.go(GarageRoute(show: state.newLocos.first)),
                                ),
                          onDouble: cubit.doubleGifts,
                          onSkip: cubit.skip,
                          onNext: () => cubit.leave(() => cubit.play(state.next!)),
                          onAgain: () => cubit.leave(cubit.restart),
                          onLevels: () => cubit.leave(Navigator.of(context).pop),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        BlocBuilder<JunctionCubit, JunctionState>(
          buildWhen: (a, b) => a.paused != b.paused || a.level != b.level,
          builder: (context, state) => state.paused
              ? PauseOverlay(
                  levels: const [],
                  current: 0,
                  side: (_) => PauseInfo(level: state.level),
                  onResume: cubit.resume,
                  onRestart: cubit.restart,
                  onMenu: () => Navigator.of(context).pop(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
