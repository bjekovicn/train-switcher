import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';

/// A choice that plays a rewarded ad: green, with a play mark, so it never looks like the main action.
class AdButton extends StatelessWidget {
  const AdButton({required this.label, required this.onPressed, this.height = 56, super.key});

  final String label;
  final VoidCallback onPressed;

  /// 56 in dialogs; smaller on the crowded end screen.
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CommonPlateButton(
        face: [context.colors.reward],
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_fill_rounded, color: context.colors.onAccent, size: 26),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: context.textTheme.titleMedium?.copyWith(color: context.colors.onAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
