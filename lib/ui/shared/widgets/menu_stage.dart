import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The portrait stage of the menus (home, garage): [width] world units wide and as tall as the screen allows, scaled
/// to fit, so every phone shows the same layout.
class MenuStage extends StatelessWidget {
  const MenuStage({required this.child, super.key});

  static const double width = 400;
  static const double minHeight = 660;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.background,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final double h = box.maxWidth > 0 ? width * box.maxHeight / box.maxWidth : minHeight;
            return Center(
              child: FittedBox(
                child: SizedBox(width: width, height: h < minHeight ? minHeight : h, child: child),
              ),
            );
          },
        ),
      ),
    );
  }
}
