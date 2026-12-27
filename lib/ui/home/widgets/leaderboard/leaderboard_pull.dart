import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/ui/home/widgets/leaderboard/track_loader.dart';

/// Pull to refresh on the leaderboard (Nick 27.12.): the list follows the finger and fades; let go past [reach], it is
/// gone and only the junction loader shows in the middle (at least [minShow], one whole pass of its train), then the results come
/// back all at once. A [child] that does not scroll by itself (a message) is made pullable too.
class LeaderboardPull extends StatefulWidget {
  const LeaderboardPull({required this.child, required this.onRefresh, this.scrolls = false, super.key});

  final Widget child;
  final Future<void> Function() onRefresh;

  /// True when [child] holds its own vertical list (with [physics]).
  final bool scrolls;

  static const double reach = 64;
  static const Duration minShow = Duration(milliseconds: 1900);
  static const Duration fade = Duration(milliseconds: 200);

  /// How much of the list is still seen when letting go would reload.
  static const double pulledOpacity = 0.35;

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
        _release();
      }
    } else if (n is ScrollEndNotification) {
      _release();
      if (_pull != 0) {
        setState(() => _pull = 0);
      }
    }
    return false;
  }

  // the list springs back to its top by itself while it fades out
  void _release() {
    if (_armed && !_busy) {
      _armed = false;
      _start();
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
    final double pulled = (_pull / LeaderboardPull.reach).clamp(0, 1);
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: Stack(
        // the list fills the panel, so a pulled short list is never cut at its last row
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            ignoring: _busy,
            child: ExcludeSemantics(
              excluding: _busy,
              child: AnimatedOpacity(
                duration: _pull > 0 && !_busy ? Duration.zero : LeaderboardPull.fade,
                opacity: _busy ? 0 : 1 - pulled * (1 - LeaderboardPull.pulledOpacity),
                // always the same tree, so the list keeps its place when a message turns into it
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    physics: widget.scrolls ? const NeverScrollableScrollPhysics() : LeaderboardPull.physics,
                    child: SizedBox(height: box.maxHeight, child: widget.child),
                  ),
                ),
              ),
            ),
          ),
          if (_busy)
            const Center(
              child: FittedBox(fit: BoxFit.scaleDown, child: TrackLoader()),
            ),
        ],
      ),
    );
  }
}
