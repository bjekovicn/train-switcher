import 'package:material_ui/material_ui.dart';

import '/app/junction/domain/logic/junction_level.dart';
import '/app/junction/domain/logic/junction_levels.dart';
import '/ui/junction/state/junction_menu/junction_menu_state.dart';
import '/ui/junction/widgets/menu/map/map_end.dart';
import '/ui/junction/widgets/menu/map/land/map_layout.dart';
import '/ui/junction/widgets/menu/map/map_section.dart';

/// The levels as a map that scrolls from level 1 at the bottom up to the last section. It opens at the next level and
/// follows the train to the new one when a level was cleared.
class JunctionMap extends StatefulWidget {
  const JunctionMap({required this.state, required this.covered, required this.onPlay, super.key});

  final JunctionMenuState state;

  /// How much of the top lies under the header.
  final double covered;
  final ValueChanged<JunctionLevel> onPlay;

  @override
  State<JunctionMap> createState() => _JunctionMapState();
}

class _JunctionMapState extends State<JunctionMap> {
  ScrollController? _scroll;

  int get _next => widget.state.next.number;

  /// The scroll offset with level [_next] a little under the middle of what the header leaves free.
  double _offset(double height) {
    final double all = MapLayout.sections(_next) * MapLayout.height + MapLayout.endHeight;
    final double wanted = MapLayout.fromBottom(_next) - (height - widget.covered) * 0.46;
    return wanted.clamp(0, all > height ? all - height : 0);
  }

  @override
  void didUpdateWidget(JunctionMap old) {
    super.didUpdateWidget(old);
    if (old.state.next.number != _next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ScrollController? scroll = _scroll;
        if (!mounted || scroll == null || !scroll.hasClients) {
          return;
        }
        final double to = _offset(scroll.position.viewportDimension);
        if (MediaQuery.disableAnimationsOf(context)) {
          scroll.jumpTo(to);
        } else {
          scroll.animateTo(to, duration: const Duration(milliseconds: 1500), curve: Curves.easeInOutCubic);
        }
      });
    }
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int sections = MapLayout.sections(_next);
    return LayoutBuilder(
      builder: (context, box) => ListView.builder(
        controller: _scroll ??= ScrollController(initialScrollOffset: _offset(box.maxHeight)),
        reverse: true,
        padding: EdgeInsets.zero,
        // the map goes on behind the status bar
        clipBehavior: Clip.none,
        physics: const ClampingScrollPhysics(),
        itemCount: sections + 1,
        itemExtentBuilder: (i, _) => i < sections ? MapLayout.height : (i == sections ? MapLayout.endHeight : null),
        itemBuilder: (context, i) => i < sections
            ? MapSection(index: i, state: widget.state, onPlay: widget.onPlay)
            : MapEnd(index: sections, extraOpen: _next > JunctionLevels.fixed.length),
      ),
    );
  }
}
