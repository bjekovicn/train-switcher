import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

class BigButton extends StatelessWidget {
  const BigButton({required this.label, required this.onPressed, this.primary = false, this.busy = false, super.key});

  final String label;
  final VoidCallback onPressed;
  final bool primary;

  /// Dimmed and not tappable (e.g. while sending), so a quick double tap does nothing twice.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final Color bg = primary ? context.colors.accent : context.colors.button;
    final Color fg = primary ? context.colors.onAccent : context.colors.text;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: AnimatedOpacity(
        opacity: busy ? 0.6 : 1,
        duration: const Duration(milliseconds: 150),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: busy ? null : onPressed,
            // one centred line, shrunk to fit when a language is long (never wrapped, never left-aligned)
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: context.textTheme.titleMedium?.copyWith(color: fg),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
