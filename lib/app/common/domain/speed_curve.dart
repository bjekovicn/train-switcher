import 'dart:math' as math;

/// One stretch of the speed climb: up to [upTo] km/h the speed grows by [step] km/h per junction.
class SpeedStage {
  const SpeedStage({required this.upTo, required this.step});

  final double upTo;
  final double step;
}

/// The speedometer climb: the faster the train is, the slower it speeds up. The stages are sorted by [SpeedStage.upTo];
/// the last one ends at [limit].
class SpeedCurve {
  const SpeedCurve({required this.base, required this.limit, required this.stages});

  /// A constant speed (no climb), for tests.
  const SpeedCurve.flat(double kmh) : base = kmh, limit = kmh, stages = const [];

  final double base;
  final double limit;
  final List<SpeedStage> stages;

  /// The speed in km/h after [junctions] junctions, starting at [from] km/h (never below [base], never above [limit]).
  double after(double from, num junctions) {
    double v = math.min(limit, math.max(base, from));
    double left = junctions.toDouble();
    for (final SpeedStage s in stages) {
      if (v >= s.upTo || s.step <= 0) {
        continue;
      }
      final double room = (s.upTo - v) / s.step;
      if (left <= room) {
        return math.min(limit, v + s.step * left);
      }
      v = s.upTo;
      left -= room;
    }
    return math.min(limit, v);
  }
}

/// How fast the train looks on the track for a speedometer value: straight lines between [points]
/// (km/h, px/s), sorted by km/h, extended past both ends. The px/s grow faster than the km/h, so a high
/// speed looks much faster than a low one.
class SpeedScale {
  const SpeedScale(this.points);

  final List<(double, double)> points;

  /// px/s on the track at [kmh].
  double px(double kmh) => _line(kmh, true);

  /// The speedometer value for a track speed of [px] px/s.
  double kmh(double px) => _line(px, false);

  double _line(double x, bool forward) {
    int i = 1;
    while (i < points.length - 1 && x > (forward ? points[i].$1 : points[i].$2)) {
      i++;
    }
    final (double k0, double p0) = points[i - 1];
    final (double k1, double p1) = points[i];
    return forward ? p0 + (p1 - p0) * (x - k0) / (k1 - k0) : k0 + (k1 - k0) * (x - p0) / (p1 - p0);
  }
}
