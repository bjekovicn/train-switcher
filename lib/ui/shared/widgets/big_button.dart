import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

class BigButton extends StatelessWidget {
  const BigButton({required this.label, required this.onPressed, this.primary = false, super.key});

  final String label;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final Color bg = primary ? context.colors.accent : context.colors.button;
    final Color fg = primary ? context.colors.onAccent : context.colors.text;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Center(
            child: Text(label, style: context.textTheme.titleMedium?.copyWith(color: fg)),
          ),
        ),
      ),
    );
  }
}
