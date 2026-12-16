import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/endless_event.dart';
import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/junction/state/junction/junction_cubit.dart';
import '/ui/junction/state/junction/junction_state.dart';
import '/ui/junction/widgets/game/junction_end_overlay.dart';
import '/ui/junction/widgets/game/junction_hud.dart';
import '/ui/junction/widgets/game/night_painter.dart';
import '/ui/junction/widgets/game/pause_info.dart';
import '/ui/junction/widgets/game/swap_painter.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/extensions/junction_texts.dart';
import '/ui/shared/widgets/hud_layer.dart';
import '/ui/shared/widgets/banner_pop.dart';
import '/ui/shared/widgets/continue_offer.dart';
import '/ui/shared/widgets/game_loop.dart';
import '/ui/shared/widgets/game_stage.dart';
import '/ui/shared/widgets/new_loco_card.dart';
import '/ui/shared/widgets/painting/endless_painter.dart';
import '/ui/shared/widgets/pause_overlay.dart';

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
    return GameStage(
      child: GameLoop(
        repaint: _frame,
        onTick: cubit.tick,
        onBackground: cubit.pause,
        child: BlocBuilder<JunctionCubit, JunctionState>(
          builder: (context, state) => Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => cubit.tapAt(d.localPosition.dx, d.localPosition.dy),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: EndlessPainter(
                        game: cubit.game.sim,
                        colors: context.colors,
                        scoreStyle: context.textTheme.titleMedium!,
                        clock: () => cubit.now,
                        flips: cubit.flips,
                        repaint: _frame,
                        neutralTunnels: true,
                      ),
                      foregroundPainter: NightPainter(
                        game: cubit.game.sim,
                        colors: context.colors,
                        amount: () => cubit.night,
                        repaint: _frame,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: SwapPainter(game: () => cubit.game, colors: context.colors, repaint: _frame),
                  ),
                ),
              ),
              // bigger than the scene, so it is easy to read and hit on a small phone
              HudLayer(
                children: [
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
                ],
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
                      : (state.level.boss ? context.l10n.junctionBoss : context.l10n.junctionLevelTitle(state.level)),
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
              if (state.paused)
                Positioned.fill(
                  child: PauseOverlay(
                    levels: const [],
                    current: 0,
                    side: PauseInfo(level: state.level),
                    onResume: cubit.resume,
                    onRestart: cubit.restart,
                    onMenu: () => Navigator.of(context).pop(),
                  ),
                ),
              if (state.over)
                Positioned.fill(
                  child: JunctionEndOverlay(
                    key: ValueKey(state.bannerId),
                    state: state,
                    lossText: _lossText(context, state.loss),
                    adsOn: cubit.adsOn,
                    onDouble: cubit.doubleGifts,
                    onSkip: cubit.skip,
                    onNext: () => cubit.leave(() => cubit.play(state.next!)),
                    onAgain: () => cubit.leave(cubit.restart),
                    onLevels: () => cubit.leave(Navigator.of(context).pop),
                  ),
                ),
              if (state.over && state.newLocos.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 8,
                  child: NewLocoCard(
                    locos: state.newLocos,
                    onSee: () => Navigator.of(context).pushNamed(AppRoutes.garage, arguments: state.newLocos.first),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
