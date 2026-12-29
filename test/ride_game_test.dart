// Main functionality of the ride mode: the sign never lies, the player always gets enough time,
// nothing is built on screen, a perfect player never loses a life, and lives are lost only for a
// wrong station or a closed track. Gifts: nothing costs a life in a rocket, and the junction after a
// rocket still gets its full time. Roadworks only at a junction with two right tracks; tapping the
// speedometer, a garage locomotive's faster start or a stash item never makes the game unfair. Tunnels: the sign is never seen before the train goes in, yet the player still gets enough time, and a tunnel stays a long dark stretch at any speed.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:switchman/app/railway/domain/logic/difficulty_curve.dart';
import 'package:switchman/app/ride/domain/entities/gift_kind.dart';
import 'package:switchman/app/ride/domain/events/ride_event.dart';
import 'package:switchman/app/ride/domain/logic/ride_bonus.dart';
import 'package:switchman/app/ride/domain/logic/ride_config.dart';
import 'package:switchman/app/ride/domain/logic/ride_game.dart';
import 'package:switchman/app/ride/domain/logic/speed_curve.dart';

class RideResult {
  int junctions = 0;
  int livesLost = 0;
  int unfair = 0;
  int wrongSigns = 0;
  int builtOnScreen = 0;
  int roadworks = 0;
  int gifts = 0;
  int rockets = 0;
  int rocketsInRocket = 0;
  int magnetPulls = 0;
  int traps = 0;
  int livesLostInRocket = 0;
  int tunnels = 0;
  int signBeforeTunnel = 0;
  int shortTunnels = 0;
  int extraCars = 0;
  int crowdsRight = 0;
  int crowdsBait = 0;
  int oddCrowds = 0;
  int worksOnSingle = 0;
  int maxKmh = 0;
  Set<int> armCounts = {};
}

RideResult ride(RideConfig cfg, String player, int seeds, double seconds, {int startStage = 0, int startKmh = 0}) {
  final RideResult res = RideResult();
  for (int seed = 1; seed <= seeds; seed++) {
    final RideGame g = RideGame(
      cfg: cfg,
      seed: seed,
      autopilot: player == 'perfect' || player == 'booster',
      startStage: startStage,
      startKmh: startKmh == 0 ? 0 : startKmh + 10 * (seed % 5),
    );
    final math.Random r = math.Random(seed * 13);
    final Set<int> crowds = {};
    while (g.time < seconds && !g.over) {
      if (player == 'random' && r.nextDouble() < 0.03) {
        g.tap(r.nextBool() ? null : r.nextInt(4));
      }
      if (player == 'booster' && g.canBoost && r.nextDouble() < 0.05) {
        g.boostTap();
      }
      if (player == 'sloppy') {
        g.botStep();
        if (r.nextDouble() < 0.004) {
          g.tap();
        }
      }
      g.update(1 / 60);
      for (final RideEvent e in g.events) {
        if (e is RoadworksAppeared) {
          res.roadworks++;
        } else if (e is GiftTaken) {
          res.gifts++;
        } else if (e is TrapSprung) {
          res.traps++;
        }
      }
      g.events.clear();
      for (final Junction j in g.junctions) {
        res.armCounts.add(j.arms);
        if (j.closed != null && j.needs0.length < 2) {
          res.worksOnSingle++;
        }
        final int? crowd = j.crowd;
        if (crowd != null && crowds.add(j.index)) {
          j.needs0.contains(crowd) ? res.crowdsRight++ : res.crowdsBait++;
          if (j.gift?.arm == crowd || (j.arms < 3 && j.needs0.length < 2)) {
            res.oddCrowds++;
          }
        }
        // a tunnel is a long dark stretch at any speed, never a stub whose darkness only flashes
        final (double, double)? t = j.tunnel;
        if (t != null && t.$2 - t.$1 < j.builtSpeed * cfg.tunnelMinTime - 1) {
          res.shortTunnels++;
        }
      }
    }
    res.junctions += g.passed - g.first;
    res.livesLost += g.lifeReasons.length;
    res.unfair += g.unfair;
    res.wrongSigns += g.wrongSigns;
    res.builtOnScreen += g.builtOnScreen;
    res.rockets += g.rockets;
    res.rocketsInRocket += g.rocketsInRocket;
    res.magnetPulls += g.magnetPulls;
    res.livesLostInRocket += g.livesLostInRocket;
    res.tunnels += g.tunnels;
    res.signBeforeTunnel += g.signBeforeTunnel;
    res.extraCars += g.extraCars;
    res.maxKmh = math.max(res.maxKmh, g.maxKmh);
  }
  return res;
}

void main() {
  test('perfect player: every level reached, no life lost, always enough time, never a rocket into a rocket', () {
    final RideResult r = ride(const RideConfig(), 'perfect', 20, 900);
    expect(r.junctions, greaterThan(1500));
    expect(r.livesLost, 0);
    expect(r.unfair, 0);
    expect(r.wrongSigns, 0);
    expect(r.builtOnScreen, 0);
    expect(r.roadworks, greaterThan(0));
    expect(r.armCounts, containsAll(<int>[2, 3, 4]));
    expect(r.rockets, greaterThan(0));
    expect(r.gifts, greaterThan(r.rockets));
    expect(r.rocketsInRocket, 0);
    expect(r.traps, 0);
    expect(r.tunnels, greaterThan(0));
    expect(r.signBeforeTunnel, 0);
    expect(r.shortTunnels, 0);
    expect(r.extraCars, greaterThan(0));
    expect(r.worksOnSingle, 0);
    expect(r.magnetPulls, greaterThan(0));
    // a packed platform is rare, mostly right and sometimes bait
    expect(r.crowdsRight, greaterThan(r.crowdsBait));
    expect(r.crowdsBait, greaterThan(0));
    expect(r.crowdsRight + r.crowdsBait, lessThan(r.junctions / 10));
    expect(r.oddCrowds, 0);
  });

  test('a player who taps the speedometer: still fair, no life lost, speed capped at 400', () {
    final RideResult r = ride(const RideConfig(), 'booster', 12, 900);
    expect(r.livesLost, 0);
    expect(r.unfair, 0);
    expect(r.wrongSigns + r.builtOnScreen + r.signBeforeTunnel + r.worksOnSingle + r.rocketsInRocket, 0);
    expect(r.maxKmh, greaterThan(100));
    expect(r.maxKmh, lessThanOrEqualTo(400));
  });

  test('a garage locomotive that starts faster (20 to 100 km/h): still fair, no life lost; never in the tutorial', () {
    for (final String p in ['perfect', 'booster']) {
      final RideResult r = ride(const RideConfig(), p, 10, 600, startKmh: 20);
      expect(r.livesLost, 0, reason: p);
      expect(r.unfair, 0, reason: p);
      expect(r.wrongSigns + r.builtOnScreen + r.signBeforeTunnel + r.worksOnSingle, 0, reason: p);
    }
    final RideResult s = ride(const RideConfig(), 'sloppy', 10, 400, startKmh: 60);
    expect(s.unfair + s.wrongSigns + s.builtOnScreen, 0);
    expect(RideGame(tutorial: true, startKmh: 60).boost, const RideConfig().speed.base);
    expect(RideGame(startKmh: 60).boost, 60);
  });

  test('random and sloppy players: signs stay right and fair', () {
    for (final String p in ['random', 'sloppy']) {
      final RideResult r = ride(const RideConfig(), p, 20, 600);
      expect(r.unfair, 0, reason: p);
      expect(r.wrongSigns, 0, reason: p);
      expect(r.builtOnScreen, 0, reason: p);
      expect(r.livesLostInRocket, 0, reason: p);
      expect(r.signBeforeTunnel, 0, reason: p);
    }
  });

  test('a tap on a track or a sign row picks that track', () {
    final RideGame g = RideGame(seed: 3);
    final Junction j = g.active!;
    final double camX = g.headX - g.cfg.trainX;
    for (int a = 0; a < j.arms; a++) {
      final double x = j.split + j.length / 2;
      expect(g.armAt(x - camX, g.armY(j, a, x)), a);
    }
    expect(g.armAt(10, 390), isNull);
  });

  test('brutal settings on every level stay fair', () {
    const RideConfig hard = RideConfig(
      speed: SpeedCurve.flat(230),
      gapTime: DifficultyCurve(base: 0, step: 0, limit: 0),
      react: DifficultyCurve(base: 1.0, step: 0, limit: 1.0),
      roadworksChance: 0.9,
      revealBefore: 0,
      rushEvery: 3,
      rushLength: 2,
    );
    for (int st = 0; st < hard.stages.length; st++) {
      final RideResult perfect = ride(hard, 'perfect', 8, 300, startStage: st);
      expect(perfect.livesLost, 0, reason: 'stage $st');
      expect(perfect.unfair, 0, reason: 'stage $st');
      expect(perfect.wrongSigns + perfect.builtOnScreen + perfect.rocketsInRocket, 0, reason: 'stage $st');
      final RideResult random = ride(hard, 'random', 8, 300, startStage: st);
      expect(
        random.unfair +
            random.wrongSigns +
            random.builtOnScreen +
            random.livesLostInRocket +
            random.signBeforeTunnel +
            random.rocketsInRocket,
        0,
        reason: 'stage $st random',
      );
    }
  });

  test('tutorial: two plain tracks, no life lost, it holds until the lever is right and never gets stuck', () {
    for (final String player in ['perfect', 'random']) {
      int lost = 0, stuck = 0, odd = 0;
      for (int seed = 1; seed <= 40; seed++) {
        final RideGame g = RideGame(seed: seed, tutorial: true);
        final math.Random r = math.Random(seed * 7);
        int frames = 0;
        while (g.passed <= g.first + RideGame.tutorialJunctions && !g.over && frames < 60 * 120) {
          frames++;
          final Junction? h = g.holding;
          if (h != null) {
            if (player == 'perfect') {
              g.tap(h.need);
            } else if (r.nextDouble() < 0.02) {
              g.tap();
            }
          } else if (player == 'perfect') {
            g.botStep();
          } else if (r.nextDouble() < 0.03) {
            g.tap();
          }
          g.update(1 / 60);
          g.events.clear();
          for (final Junction j in g.junctions) {
            final Gift? gift = j.gift;
            final GiftKind? lessonGift = RideGame.tutorialGiftAt(j.tut);
            final bool lesson = lessonGift != null;
            if (j.tut > 0 &&
                (j.arms != 2 ||
                    j.roadworks ||
                    j.tunnel != null ||
                    // the first junctions teach the lever, then a gift on the right track and a pause, in turn
                    (!lesson && gift != null) ||
                    (lesson && (gift == null || gift.bait || gift.arm != j.need || gift.kind != lessonGift)))) {
              odd++;
            }
          }
        }
        if (g.passed <= g.first + RideGame.tutorialJunctions) {
          stuck++;
        }
        lost += g.lifeReasons.length;
      }
      expect(lost, 0, reason: player);
      expect(stuck, 0, reason: player);
      expect(odd, 0, reason: player);
    }
  });
  test('start bonus and continue: perfect play still loses nothing, a continue gives 1 life once', () {
    int lost = 0, bad = 0, revives = 0;
    for (int seed = 1; seed <= 30; seed++) {
      final GiftKind kind = [GiftKind.shield, GiftKind.slow, GiftKind.car, GiftKind.rocket, GiftKind.magnet][seed % 5];
      final RideGame p = RideGame(
        seed: seed,
        autopilot: true,
        bonus: [
          RideBonus(kind, times: 1 + seed % 2),
          const RideBonus(GiftKind.shield),
        ],
      );
      while (p.time < 120 && !p.over) {
        p.update(1 / 60);
        p.events.clear();
      }
      lost += p.lifeReasons.length;
      bad += p.unfair + p.wrongSigns;
      final RideGame g = RideGame(seed: seed);
      final math.Random r = math.Random(seed * 3);
      while (g.time < 900 && !(g.over && g.revived)) {
        if (g.over) {
          if (g.revive() && g.lives == 1) {
            revives++;
          } else {
            bad++;
          }
        }
        if (r.nextDouble() < 0.04) {
          g.tap();
        }
        g.update(1 / 60);
        g.events.clear();
      }
      if (g.revive()) {
        bad++;
      }
    }
    expect(lost, 0);
    expect(bad, 0);
    expect(revives, greaterThan(0));
  });
  test(
    'stash during the ride: items turned on at any moment never make the sign lie or cost a perfect player a life',
    () {
      int lost = 0, bad = 0, used = 0;
      for (int seed = 1; seed <= 40; seed++) {
        final RideGame g = RideGame(seed: seed, autopilot: true);
        final math.Random r = math.Random(seed * 7);
        final Set<GiftKind> done = {};
        while (g.time < 240 && !g.over) {
          for (final GiftKind k in const [GiftKind.shield, GiftKind.magnet, GiftKind.car, GiftKind.life]) {
            if (!done.contains(k) && r.nextDouble() < 0.004) {
              if (g.useStash(k)) {
                done.add(k);
                used++;
              } else if (g.canUseStash(k)) {
                bad++;
              }
            }
          }
          g.update(1 / 60);
          g.events.clear();
        }
        lost += g.lifeReasons.length;
        bad += g.unfair + g.wrongSigns;
      }
      expect(lost, 0);
      expect(bad, 0);
      expect(used, greaterThan(40));
    },
  );
  test('a magnet pulls in and scores everyone at the junction, also when it is turned on during a rocket', () {
    int inRocket = 0, wrong = 0;
    for (int seed = 1; seed <= 20; seed++) {
      final RideGame g = RideGame(seed: seed, bonus: const [RideBonus(GiftKind.rocket)]);
      while (g.time < 40 && !g.over) {
        if (g.rocket) {
          g.useStash(GiftKind.magnet);
        }
        final bool on = g.magnet;
        final int passengers = g.passengers;
        g.effects.clear();
        g.update(1 / 60);
        for (final PassengersDelivered e in g.events.whereType<PassengersDelivered>()) {
          final Junction j = g.junction(e.junction)!;
          if (!on && !j.magnet) {
            continue;
          }
          final int all = j.waiting.reduce((a, b) => a + b);
          final int points = g.cfg.points * all * e.multiplier;
          if (g.passengers - passengers != all || !g.effects.any((s) => s.points == points)) {
            wrong++;
          }
          if (j.rocket) {
            inRocket++;
          }
        }
        g.events.clear();
      }
    }
    expect(inRocket, greaterThan(20));
    expect(wrong, 0);
  });
}
