import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A flat panel in the look of the railway signs: a dark outline and a short drop shadow under it. The drop is part
/// of the size. [frame] replaces the outline colour (the chosen one of a row of panels).
class CommonPanel extends StatelessWidget {
  const CommonPanel({
    required this.child,
    this.color,
    this.frame,
    this.radius = 14,
    this.outline = 2.5,
    this.drop = 3,
    this.padding = EdgeInsets.zero,
    this.onTap,
    super.key,
  });

  final Widget child;
  final Color? color;
  final Color? frame;
  final double radius;
  final double outline;
  final double drop;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius round = BorderRadius.circular(radius);
    return Padding(
      padding: EdgeInsets.only(bottom: drop),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: round,
          boxShadow: [BoxShadow(color: context.colors.ink, offset: Offset(0, drop))],
        ),
        child: Material(
          color: color ?? context.colors.panel,
          shape: RoundedRectangleBorder(
            borderRadius: round,
            side: BorderSide(color: frame ?? context.colors.ink, width: outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
