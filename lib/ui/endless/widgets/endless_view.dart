import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/endless/domain/events/endless_event.dart';
import '/app/endless/domain/logic/endless_config.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/endless/state/endless_cubit.dart';
import '/ui/endless/state/endless_state.dart';
import '/ui/endless/widgets/game_hud.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/game/banner_pop.dart';
import '/ui/shared/widgets/game/game_loop.dart';
import '/ui/shared/widgets/game/game_stage.dart';
import '/ui/shared/widgets/game/hint_line.dart';
import '/ui/shared/widgets/overlays/game_over_overlay.dart';
import '/ui/shared/widgets/overlays/pause_overlay.dart';
import '/ui/shared/widgets/painting/endless_painter.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';

class EndlessView extends StatefulWidget {
  const EndlessView({super.key});

  @override
  State<EndlessView> createState() => _EndlessViewState();
}

class _EndlessViewState extends State<EndlessView> {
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
    final EndlessCubit cubit = context.read<EndlessCubit>();
    final List<String> levels = [
      for (final EndlessStage s in cubit.game.cfg.stages) context.l10n.endlessLevel(s.level),
    ];
    return GameStage(
      child: GameLoop(
        repaint: _frame,
        onTick: cubit.tick,
        onBackground: cubit.pause,
        child: BlocBuilder<EndlessCubit, EndlessState>(
          builder: (context, state) => Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => cubit.tapAt(d.localPosition.dx, d.localPosition.dy),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: EndlessPainter(
                        game: cubit.game,
                        art: ArtPalette.of(context),
                        scoreStyle: context.textTheme.titleMedium!,
                        clock: () => cubit.now,
                        flips: cubit.flips,
                        repaint: _frame,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: GameHud(
                  score: state.score,
                  multiplier: state.multiplier,
                  lives: state.lives,
                  maxLives: state.maxLives,
                  level: state.stageIdx + 1,
                  levels: levels.length,
                  onPause: cubit.pause,
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 12,
                child: HintLine(text: context.l10n.endlessHint, visible: state.showHint),
              ),
              if (state.banner != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: 168,
                  child: BannerPop(key: ValueKey(state.bannerId), text: context.l10n.bannerText(state.banner!)),
                ),
              if (state.paused)
                Positioned.fill(
                  child: PauseOverlay(
                    levels: levels,
                    current: state.stageIdx,
                    onResume: cubit.resume,
                    onRestart: cubit.restart,
                    onMenu: () => Navigator.of(context).pop(),
                  ),
                ),
              if (state.over)
                Positioned.fill(
                  child: GameOverOverlay(
                    title: state.loss?.reason == LifeReason.crash
                        ? context.l10n.crashTitle
                        : context.l10n.wrongStationTitle,
                    text: _lossText(context, state.loss),
                    score: state.score,
                    countLabel: context.l10n.statTrains,
                    count: state.delivered,
                    best: state.best,
                    isRecord: state.isRecord,
                    onAgain: cubit.restart,
                    onMenu: () => Navigator.of(context).pop(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
