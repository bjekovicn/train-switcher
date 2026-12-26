import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';

/// A small square sign with one icon (pause, back, the top row of home).
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({required this.icon, required this.label, required this.onPressed, super.key});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 44,
    height: 46,
    child: CommonPlateButton(
      label: label,
      radius: 12,
      rim: 2,
      onPressed: onPressed,
      child: Center(child: Icon(icon, size: 20, color: context.colors.rim)),
    ),
  );
}
