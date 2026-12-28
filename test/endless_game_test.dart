// Main functionality of the endless mode: trains never collide whatever the player does, a perfect
// player never loses a life, and an express is never the colour of the train before it. Junction (the levels on top
// of it): perfect play wins every level without losing a life (also while stations change colour, the wind turns
// switches and the frost takes them), nobody collides,
// and the levels stay the same.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:switchman/app/endless/domain/events/endless_event.dart';
import 'package:switchman/app/endless/domain/logic/endless_config.dart';
import 'package:switchman/app/endless/domain/logic/endless_game.dart';
import 'package:switchman/app/endless/domain/logic/track_map.dart';
import 'package:switchman/app/junction/domain/logic/junction_game.dart';
import 'package:switchman/app/junction/domain/logic/junction_level.dart';
import 'package:switchman/app/junction/domain/logic/junction_levels.dart';
import 'package:switchman/app/junction/domain/logic/junction_maps.dart';
import 'package:switchman/app/railway/domain/logic/difficulty_curve.dart';

class RunResult {
  int collisions = 0;
  int livesLost = 0;
  int delivered = 0;
  int sameColourExpress = 0;
}

RunResult play(EndlessConfig cfg, String player, int seeds, double seconds, {int startStage = 0}) {
  final RunResult res = RunResult();
  for (int seed = 1; seed <= seeds; seed++) {
    final EndlessGame g = EndlessGame(cfg: cfg, seed: seed, autopilot: player == 'perfect', startStage: startStage);
    final math.Random r = math.Random(seed * 7);
    List<dynamic>? prevColors;
    final int start = g.delivered;
    while (g.time < seconds && g.mode != EndlessMode.over) {
      final List<String> sw = g.switches.keys.toList();
      if (player == 'random' && r.nextDouble() < 0.06) {
        g.tap(sw[r.nextInt(sw.length)]);
      }
      if (player == 'sloppy') {
        g.botStep();
        if (r.nextDouble() < 0.01) {
          g.tap(sw[r.nextInt(sw.length)]);
        }
      }
      g.update(1 / 30);
      for (final EndlessEvent e in g.events) {
        if (e is EndlessLifeLost) {
          res.livesLost++;
        }
        final int? id = e is TrainLeft ? e.trainId : (e is ExpressAnnounced ? e.trainId : null);
        if (id != null) {
          final Train t = g.trains.firstWhere((x) => x.id == id);
          if (t.type == TrainType.fast &&
              prevColors != null &&
              prevColors.length == 1 &&
              prevColors.first == t.colors.first) {
            res.sameColourExpress++;
          }
          prevColors = t.colors;
        }
      }
      g.events.clear();
    }
    res.collisions += g.collisions;
    res.delivered += g.delivered - start;
  }
  return res;
}

void main() {
  test('maps have exactly one route per station', () {
    for (final MapDef def in JunctionMaps.all.values) {
      expect(TrackMap.build(def).validate(), isEmpty);
    }
  });

  test('perfect player never loses a life and nothing collides', () {
    final RunResult r = play(const EndlessConfig(), 'perfect', 25, 600);
    expect(r.delivered, greaterThan(1000));
    expect(r.collisions, 0);
    expect(r.livesLost, 0);
    expect(r.sameColourExpress, 0);
  });

  test('random and sloppy players lose lives only at stations, never collide', () {
    for (final String p in ['random', 'sloppy']) {
      final RunResult r = play(const EndlessConfig(), p, 25, 600);
      expect(r.collisions, 0, reason: p);
    }
  });

  test('brutal settings on every level: no collisions, perfect play loses nothing', () {
    const EndlessConfig hard = EndlessConfig(
      speed: DifficultyCurve(base: 125, step: 0, limit: 125),
      spawnGap: DifficultyCurve(base: 0.3, step: 0, limit: 0.3),
      react: DifficultyCurve(base: 0.65, step: 0, limit: 0.65),
      rush: RushConfig(firstAt: 2, every: 3, doubleFrom: 0),
    );
    for (int st = 0; st < hard.stages.length; st++) {
      final RunResult perfect = play(hard, 'perfect', 8, 300, startStage: st);
      expect(perfect.collisions, 0, reason: 'stage $st perfect');
      expect(perfect.livesLost, 0, reason: 'stage $st perfect');
      expect(play(hard, 'random', 8, 300, startStage: st).collisions, 0, reason: 'stage $st random');
    }
  });

  test('Junction: perfect play wins every level and every daily level, nobody collides', () {
    final List<JunctionLevel> levels = [
      for (int n = 1; n <= 160; n++) JunctionLevels.byNumber(n),
      for (int d = 1; d <= 30; d++) JunctionLevels.daily('2026-12-${d.toString().padLeft(2, '0')}'),
    ];
    for (final JunctionLevel lv in levels) {
      final String name = lv.daily ? 'daily ${lv.day}' : 'level ${lv.number}';
      for (int seed = 1; seed <= 4; seed++) {
        final JunctionGame g = JunctionGame(lv, seed: seed, autopilot: true);
        bool threatened = false;
        while (g.sim.time < 300 && !g.won && !g.lost) {
          g.update(1 / 30);
          threatened = threatened || g.threatened != null;
          g.sim.events.clear();
        }
        expect(g.won, isTrue, reason: name);
        if (lv.has(JunctionTwist.swap)) {
          expect(g.announcements, greaterThan(0), reason: '$name: the stations change');
        }
        if (lv.has(JunctionTwist.wind) || lv.has(JunctionTwist.ice)) {
          expect(threatened, isTrue, reason: '$name: wind or frost comes');
        }
        expect(g.sim.lives, lv.lives, reason: name);
        expect(g.sim.collisions, 0, reason: name);
        final JunctionGame r = JunctionGame(lv, seed: seed);
        final math.Random rnd = math.Random(seed);
        while (r.sim.time < 200 && !r.won && !r.lost) {
          if (rnd.nextDouble() < 0.06) {
            final List<String> sw = r.sim.switches.keys.toList();
            r.sim.tap(sw[rnd.nextInt(sw.length)]);
          }
          r.update(1 / 30);
          r.sim.events.clear();
        }
        expect(r.sim.collisions, 0, reason: '$name random');
      }
    }
  });

  test('Junction: a level is the same on every phone, a colour task is on the map', () {
    expect(JunctionLevels.fixed.map((l) => l.number), List.generate(100, (i) => i + 1));
    for (int n = 1; n <= 200; n++) {
      final JunctionLevel a = JunctionLevels.byNumber(n), b = JunctionLevels.byNumber(n);
      expect([a.goal, a.map, a.twists, a.color, a.boss], [b.goal, b.map, b.twists, b.color, b.boss]);
      expect(a.boss, n % 5 == 0, reason: 'level $n');
      if (a.color != null) {
        expect(JunctionMaps.colors(a.map).contains(a.color), isTrue, reason: 'level $n');
      }
    }
  });
}
