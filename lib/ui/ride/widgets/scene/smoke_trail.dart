import 'dart:math' as math;
import 'dart:ui';

import '/app/garage/domain/entities/locomotive.dart';
import '/core/theme/loco_colors.dart';

/// Smoke from a steam or diesel locomotive, in world space: each puff stays where it was blown, so the smoke
/// trails behind a moving train (the same as the test app).
class SmokeTrail {
  final List<_Puff> _puffs = [];
  final math.Random _rnd = math.Random();
  double _last = -1;

  static const double _life = 1.4;

  /// Where the smoke comes out (local x from the locomotive's centre), how dark it is and how often a puff comes.
  static (double, bool, double)? _source(Locomotive loco) => switch (loco) {
    Locomotive.steam => (16, false, 0.09),
    Locomotive.diesel => (10, true, 0.22),
    Locomotive.streamliner => (14, false, 0.09),
    Locomotive.usa => (13, true, 0.08),
    _ => null,
  };

  void clear() {
    _puffs.clear();
    _last = -1;
  }

  /// Blows a new puff from the locomotive at ([x], [y]) facing [angle] and drops the old ones.
  void step(Locomotive loco, double now, double x, double y, double angle) {
    final (double, bool, double)? s = _source(loco);
    if (now < _last) {
      clear();
    }
    if (s != null && (_last < 0 || now - _last > s.$3)) {
      _last = now;
      _puffs.add(
        _Puff(
          x + math.cos(angle) * s.$1,
          y + math.sin(angle) * s.$1,
          now,
          s.$2,
          (_rnd.nextDouble() - 0.5) * 6,
          -4 - _rnd.nextDouble() * 6,
        ),
      );
    }
    while (_puffs.isNotEmpty && now - _puffs.first.t > _life) {
      _puffs.removeAt(0);
    }
  }

  void paint(Canvas canvas, LocoColors c, double now) {
    for (final _Puff p in _puffs) {
      final double a = (now - p.t) / _life;
      final Color col = p.dark
          ? c.smokeDark.withValues(alpha: 0.45 * (1 - a))
          : c.smokeLight.withValues(alpha: 0.6 * (1 - a));
      canvas.drawCircle(Offset(p.x + p.dx * a, p.y + p.dy * a * 2), 3 + a * 9, Paint()..color = col);
    }
  }
}

class _Puff {
  const _Puff(this.x, this.y, this.t, this.dark, this.dx, this.dy);

  final double x;
  final double y;
  final double t;
  final bool dark;
  final double dx;
  final double dy;
}
