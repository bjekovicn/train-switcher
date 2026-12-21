import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/ui/home/widgets/leaderboard/track_loader.dart';

/// Pull to refresh on the leaderboard (Nick 8.12.): pulling the list down shows the junction loader in the gap, and
/// letting go past [reach] reloads while the loader stays above the list (at least [minShow], so it is seen). A
/// [child] that does not scroll by itself (a message) is made pullable too.
class LeaderboardPull extends StatefulWidget {
  const LeaderboardPull({required this.child, required this.onRefresh, this.scrolls = false, super.key});

  final Widget child;
  final Future<void> Function() onRefresh;

  /// True when [child] holds its own vertical list (with bouncing physics).
  final bool scrolls;

  static const double reach = 64;
  static const double strip = 64;
  static const Duration minShow = Duration(milliseconds: 1500);

  /// The physics a list inside needs, so it can be pulled past its top.
  static const ScrollPhysics physics = AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics());

  @override
  State<LeaderboardPull> createState() => _LeaderboardPullState();
}

class _LeaderboardPullState extends State<LeaderboardPull> {
  double _pull = 0;
  bool _busy = false;

  // pulled past [LeaderboardPull.reach] while the finger is down: reload when it lets go
  bool _armed = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) {
      return false;
    }
    if (n is ScrollUpdateNotification) {
      final double pull = math.max(0, n.metrics.minScrollExtent - n.metrics.pixels);
      if (pull != _pull) {
        setState(() => _pull = pull);
      }
      if (n.dragDetails != null) {
        _armed = pull >= LeaderboardPull.reach;
      } else {
        _release(n);
      }
    } else if (n is ScrollEndNotification) {
      _release(n);
      if (_pull != 0) {
        setState(() => _pull = 0);
      }
    }
    return false;
  }

  void _release(ScrollNotification n) {
    if (_armed && !_busy) {
      _armed = false;
      _start();
      // the list settles at its top under the loader (no leftover fling)
      final ScrollPosition? p = n.context == null ? null : Scrollable.maybeOf(n.context!)?.position;
      p?.animateTo(p.minScrollExtent, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }

  Future<void> _start() async {
    setState(() => _busy = true);
    await Future.wait([widget.onRefresh(), Future<void>.delayed(LeaderboardPull.minShow)]);
    if (mounted) {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = widget.scrolls
        ? widget.child
        : LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              physics: LeaderboardPull.physics,
              child: SizedBox(height: box.maxHeight, child: widget.child),
            ),
          );
    final double shown = _busy ? LeaderboardPull.strip : math.min(_pull, LeaderboardPull.strip);
    return ClipRect(
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: LeaderboardPull.strip,
              child: Opacity(
                opacity: _busy ? 1 : (_pull / LeaderboardPull.reach).clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, shown - LeaderboardPull.strip),
                  child: const FittedBox(fit: BoxFit.scaleDown, child: TrackLoader()),
                ),
              ),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: EdgeInsets.only(top: _busy ? LeaderboardPull.strip : 0),
              child: content,
            ),
          ],
        ),
      ),
    );
  }
}
