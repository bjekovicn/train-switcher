import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// The number plate of a siding in the depot yard, like an enamel track sign: a white number on blue with a white
/// border.
class YardSign extends StatelessWidget {
  const YardSign({required this.number, super.key});

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.trainBlue,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: context.colors.rail, width: 1.5),
        boxShadow: [BoxShadow(color: context.colors.shade.withValues(alpha: 0.5), blurRadius: 4)],
      ),
      child: Text('$number', style: context.textTheme.labelMedium?.copyWith(color: context.colors.rail)),
    );
  }
}
