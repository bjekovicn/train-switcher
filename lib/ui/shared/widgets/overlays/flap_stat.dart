import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap_roll.dart';

/// A small split-flap number with its name under it, on an end screen.
class FlapStat extends StatelessWidget {
  const FlapStat({required this.label, required this.value, super.key});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CommonFlapRoll(value: value, style: context.textTheme.titleLarge!),
      const SizedBox(height: 4),
      Text(label, textAlign: TextAlign.center, style: context.textTheme.bodyMedium),
    ],
  );
}
