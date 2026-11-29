import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({required this.icon, required this.label, required this.onPressed, super.key});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 20, color: context.colors.text)),
        ),
      ),
    );
  }
}
