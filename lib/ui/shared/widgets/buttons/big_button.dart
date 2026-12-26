import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';

/// The main button of a screen: a golden sign when it is the [primary] action, an enamel one otherwise.
class BigButton extends StatelessWidget {
  const BigButton({
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.busy = false,
    this.height = 56,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;
  final bool primary;

  /// Dimmed and not tappable (e.g. while sending), so a quick double tap does nothing twice.
  final bool busy;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: AnimatedOpacity(
        opacity: busy ? 0.6 : 1,
        duration: const Duration(milliseconds: 150),
        child: CommonPlateButton(
          face: primary ? context.colors.playGradient : null,
          onPressed: busy ? null : onPressed,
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
                  style: context.textTheme.titleMedium?.copyWith(
                    color: primary ? context.colors.onAccent : context.colors.rim,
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
