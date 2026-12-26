import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/game/game_stage.dart';

/// A landscape stage that takes the whole screen: at least [GameStage.width] × [GameStage.height] world units, and
/// wider or higher on screens of another shape, so buttons stand in the real corners. [builder] gets the size of the
/// stage (inside the notches) and everything that is visible, notches included, in stage units.
class WideStage extends StatelessWidget {
  const WideStage({required this.builder, super.key});

  final Widget Function(BuildContext context, Size size, Rect view) builder;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets edge = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: context.colors.background,
      child: LayoutBuilder(
        builder: (context, box) {
          final Size inner = Size(
            math.max(1, box.maxWidth - edge.horizontal),
            math.max(1, box.maxHeight - edge.vertical),
          );
          final double k = math.min(inner.width / GameStage.width, inner.height / GameStage.height);
          final Size size = inner / k;
          final Rect view = Rect.fromLTRB(
            -edge.left / k,
            -edge.top / k,
            size.width + edge.right / k,
            size.height + edge.bottom / k,
          );
          return Padding(
            padding: edge,
            child: FittedBox(
              child: SizedBox.fromSize(size: size, child: builder(context, size, view)),
            ),
          );
        },
      ),
    );
  }
}
