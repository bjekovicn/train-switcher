import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// A round arrow at the side of the garage stage; disabled at the first and the last locomotive.
class StageArrow extends StatelessWidget {
  const StageArrow({required this.icon, required this.label, required this.onPressed, super.key});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Semantics(
        button: true,
        label: label,
        enabled: onPressed != null,
        child: Material(
          color: context.colors.button,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: 36,
              height: 36,
              child: Icon(
                icon,
                size: 26,
                color: onPressed == null ? context.colors.textMuted.withValues(alpha: 0.4) : context.colors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
