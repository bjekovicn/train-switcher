import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/ride_config.dart';
import '/app/ride/domain/ride_event.dart';
import '/core/ads/ad_banner.dart';
import '/core/config/app_routes.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/ride/state/ride/ride_cubit.dart';
import '/ui/ride/state/ride/ride_state.dart';
import '/ui/ride/state/ride/ride_tip.dart';
import '/ui/shared/widgets/continue_offer.dart';
import '/ui/ride/widgets/effect_chips.dart';
import '/ui/ride/widgets/end_gift_offer.dart';
import '/ui/ride/widgets/mission_bars.dart';
import '/ui/ride/widgets/mission_note.dart';
import '/ui/ride/widgets/record_overlay.dart';
import '/ui/shared/widgets/new_loco_card.dart';
import '/ui/ride/widgets/ride_painter.dart';
import '/ui/ride/widgets/smoke_trail.dart';
import '/ui/ride/widgets/speedometer.dart';
import '/ui/ride/widgets/stash_bar.dart';
import '/ui/ride/widgets/tip_line.dart';
import '/ui/ride/widgets/tutorial_intro.dart';
import '/ui/ride/widgets/tutorial_layer.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/widgets/banner_pop.dart';
import '/ui/shared/widgets/game_hud.dart';
import '/ui/shared/widgets/game_loop.dart';
import '/ui/shared/widgets/game_over_overlay.dart';
import '/ui/shared/widgets/game_stage.dart';
import '/ui/shared/widgets/hint_line.dart';
import '/ui/shared/widgets/hud_layer.dart';
import '/ui/shared/widgets/pause_overlay.dart';

class RideView extends StatefulWidget {
  const RideView({super.key});

  @override
  State<RideView> createState() => _RideViewState();
}

class _RideViewState extends State<RideView> {
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final SmokeTrail _smoke = SmokeTrail();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _frame.dispose();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(RideCubit cubit, KeyEvent e) {
    if (e is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    if (e.logicalKey == LogicalKeyboardKey.space || e.logicalKey == LogicalKeyboardKey.enter) {
      cubit.tap();
    } else if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
      cubit.step(-1);
    } else if (e.logicalKey == LogicalKeyboardKey.arrowDown) {
      cubit.step(1);
    } else if (e.logicalKey == LogicalKeyboardKey.escape) {
      cubit.pause();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  String _lossText(BuildContext context, RideLoss? loss) {
    if (loss == null) {
      return '';
    }
    if (loss.reason == RideLifeReason.closedTrack) {
      return context.l10n.lossTrackClosed;
    }
    if (loss.reason == RideLifeReason.bridgeUp) {
      return context.l10n.lossBridgeUp;
    }
    return context.l10n.lossNoPassengers(loss.station == null ? '' : context.l10n.colorName(loss.station!));
  }

  String _tipText(BuildContext context, RideTip tip) => switch (tip) {
    RideTip.gift => context.l10n.tipGift,
    RideTip.bait => context.l10n.tipBait,
    RideTip.threeTracks => context.l10n.tipThreeTracks,
    RideTip.fourTracks => context.l10n.tipFourTracks,
    RideTip.roadworks => context.l10n.tipRoadworks,
    RideTip.bridge => context.l10n.tipBridge,
    RideTip.tunnel => context.l10n.tipTunnel,
    RideTip.combo => context.l10n.tipCombo,
    RideTip.tutorialMiss => context.l10n.tipTutorialMiss,
  };

  /// Below the best: how far it was; always the top speed.
  String _overNote(BuildContext context, RideState state) {
    final String speed = context.l10n.topSpeed(state.maxKmh);
    return state.best > state.score ? '$speed · ${context.l10n.shortOfBest(state.best - state.score)}' : speed;
  }

  /// "Gift for your stash" while it is offered, then the item it gave.
  EndGiftOffer? _giftAction(RideState state, RideCubit cubit) =>
      state.giftOffer || state.gift != null ? EndGiftOffer(gift: state.gift, onTake: cubit.takeGift) : null;

  @override
  Widget build(BuildContext context) {
    final RideCubit cubit = context.read<RideCubit>();
    final List<String> levels = [for (final RideStage s in cubit.game.cfg.stages) context.l10n.rideLevel(s.level)];
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: (_, e) => _onKey(cubit, e),
      // pause and the intro cover the whole screen, also the scene painted past the stage edges
      child: Stack(
        fit: StackFit.expand,
        children: [
          // the banner of the end screen sits under the stage, never scaled with it and never over a button
          Column(
            children: [
              Expanded(
                child: GameStage(
                  child: GameLoop(
                    repaint: _frame,
                    onTick: cubit.tick,
                    onBackground: cubit.pause,
                    child: BlocBuilder<RideCubit, RideState>(
                      builder: (context, state) => Stack(
                        children: [
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (d) => cubit.tapAt(d.localPosition.dx, d.localPosition.dy),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: RidePainter(
                                    game: cubit.game,
                                    colors: context.colors,
                                    locoColors: context.locoColors,
                                    loco: cubit.loco,
                                    smoke: _smoke,
                                    scoreStyle: context.textTheme.titleMedium!,
                                    extraCarText: context.l10n.extraCar,
                                    extraLifeText: context.l10n.extraLife,
                                    trapText: context.l10n.trap,
                                    shieldText: context.l10n.shieldSaved,
                                    lastFlip: () => cubit.lastFlip,
                                    carFlash: cubit.carFlash,
                                    served: cubit.served,
                                    hurtAt: () => cubit.hurtAt,
                                    repaint: _frame,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // bigger than the scene, so they are easy to read and hit on a small phone
                          HudLayer(
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                child: GameHud(
                                  score: state.score,
                                  multiplier: state.multiplier,
                                  comboSeg: state.comboSeg,
                                  comboEvery: cubit.game.cfg.comboEvery,
                                  comboMax: cubit.game.cfg.comboMax,
                                  comboUpId: state.comboUpId,
                                  comboLostId: state.comboLostId,
                                  lives: state.lives,
                                  maxLives: state.maxLives,
                                  level: state.stageIdx + 1,
                                  levels: levels.length,
                                  onPause: cubit.pause,
                                ),
                              ),
                              Positioned(
                                right: 16,
                                top: 64,
                                child: Speedometer(
                                  kmh: state.kmh,
                                  max: cubit.game.cfg.speed.limit.round(),
                                  canBoost: state.canBoost,
                                  onTap: cubit.boost,
                                ),
                              ),
                              Positioned(left: 0, right: 0, top: 74, child: EffectChips(effects: state.effects)),
                              Positioned(
                                // next to the stash, never under it
                                left: state.stash.isEmpty ? 0 : 200,
                                right: state.stash.isEmpty ? 0 : 120,
                                bottom: 12,
                                child: HintLine(text: context.l10n.rideHint, visible: state.showHint),
                              ),
                              if (state.stash.isNotEmpty && !state.over && !state.offer)
                                Positioned(
                                  left: 14,
                                  bottom: 14,
                                  child: StashBar(slots: state.stash, onUse: cubit.useStash),
                                ),
                            ],
                          ),
                          if (state.missionNote != null && !state.over)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 108,
                              child: MissionNote(key: ValueKey(state.missionNoteId), progress: state.missionNote!),
                            ),
                          if (state.banner != null || state.bannerCombo > 0)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 168,
                              child: BannerPop(
                                key: ValueKey(state.bannerId),
                                text: state.bannerCombo > 0
                                    ? context.l10n.comboBanner(state.bannerCombo)
                                    : context.l10n.bannerText(state.banner!),
                              ),
                            ),
                          if (state.tip != null)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 128,
                              child: TipLine(key: ValueKey(state.tipId), text: _tipText(context, state.tip!)),
                            ),
                          if (state.tutorialStep > 0 && !state.paused && !state.over)
                            Positioned.fill(
                              child: TutorialLayer(
                                step: state.tutorialStep,
                                ring: cubit.tutorialRing(),
                                finger: cubit.tutorialFinger(),
                                gift: cubit.tutorialGift(),
                                onSkip: cubit.skipTutorial,
                              ),
                            ),
                          if (state.offer)
                            Positioned.fill(
                              child: ContinueOffer(
                                time: cubit.continueOffer,
                                onYes: cubit.acceptContinue,
                                onNo: cubit.declineContinue,
                              ),
                            ),
                          if (state.over && state.isRecord)
                            Positioned.fill(
                              child: RecordOverlay(
                                score: state.score,
                                prevBest: state.prevBest,
                                topKmh: state.maxKmh,
                                bestStreak: state.bestStreak,
                                rank: state.rank,
                                extra: state.missionsAfter.isEmpty
                                    ? null
                                    : MissionBars(
                                        missions: state.missionsAfter,
                                        before: state.missionsBefore,
                                        bonus: state.missionBonus,
                                        row: true,
                                      ),
                                action: _giftAction(state, cubit),
                                onAgain: () => cubit.leave(cubit.restart),
                                onShare: () => cubit.share(context.l10n.shareText(state.score, state.maxKmh)),
                                onMenu: () => cubit.leave(Navigator.of(context).pop),
                              ),
                            ),
                          if (state.over && !state.isRecord)
                            Positioned.fill(
                              child: GameOverOverlay(
                                title: context.l10n.outOfLivesTitle,
                                text: _lossText(context, state.loss),
                                score: state.score,
                                countLabel: context.l10n.statJunctions,
                                count: state.junctions,
                                best: state.best,
                                isRecord: state.isRecord,
                                note: _overNote(context, state),
                                extra: state.missionsAfter.isEmpty
                                    ? null
                                    : MissionBars(
                                        missions: state.missionsAfter,
                                        before: state.missionsBefore,
                                        bonus: state.missionBonus,
                                        row: true,
                                      ),
                                action: _giftAction(state, cubit),
                                onAgain: () => cubit.leave(cubit.restart),
                                onMenu: () => cubit.leave(Navigator.of(context).pop),
                              ),
                            ),
                          if (state.over && state.newLocos.isNotEmpty)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 8,
                              child: NewLocoCard(
                                locos: state.newLocos,
                                onSee: () =>
                                    Navigator.of(context).pushNamed(AppRoutes.garage, arguments: state.newLocos.first),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              BlocSelector<RideCubit, RideState, String?>(
                selector: (s) => s.over ? s.adBanner : null,
                builder: (context, unit) => unit == null
                    ? const SizedBox.shrink()
                    : ColoredBox(
                        color: context.colors.background,
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 4),
                            child: AdBanner(
                              key: ValueKey(unit),
                              unitId: unit,
                              adaptive: false,
                              onPaid: cubit.bannerPaid,
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
          BlocBuilder<RideCubit, RideState>(
            buildWhen: (a, b) =>
                a.paused != b.paused || a.intro != b.intro || a.stageIdx != b.stageIdx || a.missions != b.missions,
            builder: (context, state) => state.intro
                ? TutorialIntro(onGo: cubit.startTutorial)
                : state.paused
                ? PauseOverlay(
                    levels: levels,
                    current: state.stageIdx,
                    onResume: cubit.resume,
                    onRestart: cubit.restart,
                    onMenu: () => Navigator.of(context).pop(),
                    side: state.missions.isEmpty
                        ? null
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                context.l10n.missionsTitle,
                                style: context.textTheme.titleSmall?.copyWith(color: context.colors.textMuted),
                              ),
                              const SizedBox(height: 8),
                              MissionBars(missions: state.missions),
                              const SizedBox(height: 8),
                              Text(
                                '${levels[state.stageIdx]} · ${state.stageIdx + 1} / ${levels.length}',
                                textAlign: TextAlign.center,
                                style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
                              ),
                            ],
                          ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
