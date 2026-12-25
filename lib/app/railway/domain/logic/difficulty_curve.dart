import 'dart:math' as math;

/// A value that changes linearly with progress `n` and stops at a limit.
/// When [step] is positive the value grows up to [limit], otherwise it falls down to [limit].
class DifficultyCurve {
  const DifficultyCurve({required this.base, required this.step, required this.limit});

  final double base;
  final double step;
  final double limit;

  double at(num n) {
    final double v = base + step * n;
    if (step >= 0) {
      return math.min(limit, v);
    }
    return math.max(limit, v);
  }
}
