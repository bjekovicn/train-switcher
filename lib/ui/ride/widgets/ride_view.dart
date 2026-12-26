import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/events/ride_event.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/core/ads/ad_banner.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/ride/state/ride_cubit.dart';
import '/ui/ride/state/ride_state.dart';
import '/ui/ride/state/ride_tip.dart';
import '/ui/ride/widgets/end/end_gift_offer.dart';
import '/ui/ride/widgets/end/record_overlay.dart';
import '/ui/ride/widgets/hud/lever_button.dart';
import '/ui/ride/widgets/hud/ride_hud.dart';
import '/ui/ride/widgets/hud/speedometer.dart';
import '/ui/ride/widgets/hud/stash_bar.dart';
import '/ui/ride/widgets/missions/mission_bars.dart';
import '/ui/ride/widgets/missions/mission_note.dart';
import '/ui/ride/widgets/scene/ride_painter.dart';
import '/ui/ride/widgets/scene/ride_scene.dart';
import '/ui/ride/widgets/tip_line.dart';
import '/ui/ride/widgets/tutorial/tutorial_intro.dart';
import '/ui/ride/widgets/tutorial/tutorial_layer.dart';
import '/ui/shared/extensions/game_texts.dart';
import '/ui/shared/navigation/app_navigation.dart';
import '/ui/shared/navigation/app_route.dart';
import '/ui/shared/widgets/game/banner_pop.dart';
import '/ui/shared/widgets/game/game_loop.dart';
import '/ui/shared/widgets/game/hint_line.dart';
import '/ui/shared/widgets/game/wide_stage.dart';
import '/ui/shared/widgets/overlays/continue_offer.dart';
import '/ui/shared/widgets/overlays/game_over_overlay.dart';
import '/ui/shared/widgets/overlays/new_loco_card.dart';
import '/ui/shared/widgets/overlays/pause_overlay.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/world.dart';

class RideView extends StatefulWidget {
  const RideView({super.key});

  @override
  State<RideView> createState() => _RideViewState();
}

class _RideViewState extends State<RideView> {
  final ValueNotifier<int> _frame = ValueNotifier(0);
  final RideScene _scene = RideScene();

  /// The world the train has just come to, shown as a banner; [_worldId] plays it again.
  World? _world;
  int _worldId = 0;

  @override
  void initState() {
    super.initState();
    _scene.onWorld = (world) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _world = world;
          _worldId++;
        });
      }
    });
  }

  void _tick(RideCubit cubit, ArtPalette art, double dt, double now) {
    cubit.tick(dt, now);
    if (!cubit.state.paused && !cubit.state.intro) {
      _scene.update(dt, cubit.game, colors: art, loco: cubit.loco, served: cubit.served, hurtAt: cubit.hurtAt);
    }
  }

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

  /// On a higher screen the line stays near the middle.
  static double _top(Size stage) => (stage.height - 400) * 0.45;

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
    final ArtPalette art = ArtPalette.of(context);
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
                child: WideStage(
                  builder: (context, size, view) => GameLoop(
                    repaint: _frame,
                    onTick: (dt, now) => _tick(cubit, art, dt, now),
                    onBackground: () {
                      cubit.pause();
                      RidePainter.forgetPictures();
                    },
                    child: BlocBuilder<RideCubit, RideState>(
                      builder: (context, state) => Stack(
                        children: [
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTapDown: (d) =>
                                  cubit.tapAt(d.localPosition.dx, d.localPosition.dy - _top(size) - _scene.tilt),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  painter: RidePainter(
                                    game: cubit.game,
                                    scene: _scene,
                                    colors: art,
                                    loco: cubit.loco,
                                    view: view.translate(0, -_top(size)),
                                    top: _top(size),
                                    scoreStyle: context.textTheme.titleMedium!,
                                    words: (
                                      extraCar: context.l10n.extraCar,
                                      extraLife: context.l10n.extraLife,
                                      trap: context.l10n.trap,
                                      shield: context.l10n.shieldSaved,
                                    ),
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
                            child: RideHud(
                              state: state,
                              comboEvery: cubit.game.cfg.comboEvery,
                              comboMax: cubit.game.cfg.comboMax,
                              light: () => _scene.goal,
                              repaint: _frame,
                              onPause: cubit.pause,
                            ),
                          ),
                          Positioned(
                            right: 20,
                            top: 16,
                            child: Speedometer(
                              kmh: state.kmh,
                              max: cubit.game.cfg.speed.limit.round(),
                              canBoost: state.canBoost,
                              onTap: cubit.boost,
                            ),
                          ),
                          if (!state.over && !state.offer)
                            Positioned(
                              right: 14,
                              bottom: 8,
                              child: LeverButton(position: () => _scene.handle, repaint: _frame, onTap: cubit.tap),
                            ),
                          Positioned(
                            // between the stash and the lever, never under them
                            left: 200,
                            right: 120,
                            bottom: 12,
                            child: HintLine(
                              text: context.l10n.rideHint,
                              visible: state.showHint && state.missionNote == null,
                            ),
                          ),
                          if (state.stash.isNotEmpty && !state.over && !state.offer)
                            Positioned(
                              left: 14,
                              bottom: 16,
                              child: StashBar(slots: state.stash, onUse: cubit.useStash),
                            ),
                          if (state.missionNote != null && !state.over)
                            Positioned(
                              // at the bottom, so it never covers a sign
                              left: 210,
                              right: 110,
                              bottom: 14,
                              child: MissionNote(key: ValueKey(state.missionNoteId), progress: state.missionNote!),
                            ),
                          if (_world != null && !state.over)
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 118,
                              child: BannerPop(
                                key: ValueKey(('world', _worldId)),
                                text: context.l10n.worldName(_world!),
                              ),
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
                              left: 200,
                              right: 110,
                              bottom: 14,
                              child: TipLine(key: ValueKey(state.tipId), text: _tipText(context, state.tip!)),
                            ),
                          if (state.tutorialStep > 0 && !state.paused && !state.over)
                            Positioned.fill(
                              child: TutorialLayer(
                                step: state.tutorialStep,
                                ring: cubit.tutorialRing()?.translate(0, _top(size) + _scene.tilt),
                                finger: state.tutorialStep == 1
                                    ? cubit
                                          .tutorialFinger(size.width, size.height)
                                          ?.translate(0, _top(size) + _scene.tilt)
                                    : cubit.tutorialFinger(size.width, size.height),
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
                                header: state.newLocos.isEmpty
                                    ? null
                                    : NewLocoCard(
                                        locos: state.newLocos,
                                        onSee: () => context.nav.go(GarageRoute(show: state.newLocos.first)),
                                      ),
                                onFlip: cubit.flipSound,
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
                                header: state.newLocos.isEmpty
                                    ? null
                                    : NewLocoCard(
                                        locos: state.newLocos,
                                        onSee: () => context.nav.go(GarageRoute(show: state.newLocos.first)),
                                      ),
                                onFlip: cubit.flipSound,
                                onAgain: () => cubit.leave(cubit.restart),
                                onMenu: () => cubit.leave(Navigator.of(context).pop),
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
                        : (context) => Column(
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
