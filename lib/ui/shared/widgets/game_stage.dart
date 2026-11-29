import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The landscape stage (720 × 400 world units) scaled to fit the screen. Children are laid out
/// in world units, so taps arrive in world coordinates.
class GameStage extends StatelessWidget {
  const GameStage({required this.child, super.key});

  static const double width = 720;
  static const double height = 400;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: SafeArea(
        child: Center(
          child: FittedBox(
            child: SizedBox(width: width, height: height, child: child),
          ),
        ),
      ),
    );
  }
}
