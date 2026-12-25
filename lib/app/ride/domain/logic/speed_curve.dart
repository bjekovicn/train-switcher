import 'dart:math' as math;

/// The speedometer climb: the faster the train is, the slower it speeds up. [steps] are (km/h, km/h per junction)
/// points sorted by km/h, from [base] to [limit]; between two points the step changes smoothly (in a straight line),
/// so the climb never jumps from one pace to another.
class SpeedCurve {
  const SpeedCurve({required this.base, required this.limit, required this.steps});

  /// A constant speed (no climb), for tests.
  const SpeedCurve.flat(double kmh) : base = kmh, limit = kmh, steps = const [];

  final double base;
  final double limit;
  final List<(double, double)> steps;

  /// The speed in km/h after [junctions] junctions, starting at [from] km/h (never below [base], never above [limit]).
  double after(double from, num junctions) {
    double v = math.min(limit, math.max(base, from));
    double left = junctions.toDouble();
    for (int i = 1; i < steps.length && left > 0; i++) {
      final (double v0, double s0) = steps[i - 1];
      final (double v1, double s1) = steps[i];
      if (v >= v1) {
        continue;
      }
      // the step grows in a straight line with the speed: s(v) = s + k (v - from), so after n junctions
      // s(n) = s · e^(k n), and the speed is from + (s(n) - s) / k
      final double k = (s1 - s0) / (v1 - v0);
      final double s = s0 + k * (v - v0);
      if (s <= 0) {
        break;
      }
      final double room = k.abs() < 1e-9 ? (v1 - v) / s : math.log(s1 / s) / k;
      if (left <= room) {
        final double up = k.abs() < 1e-9 ? s * left : s * (math.exp(k * left) - 1) / k;
        return math.min(limit, v + up);
      }
      v = v1;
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
