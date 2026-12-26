import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_plate_button.dart';

/// "▶ Free power-up for your stash · N today": opens the picker (shield, magnet, extra car or life), then a rewarded
/// ad puts the pick into the stash.
class StashAdLink extends StatelessWidget {
  const StashAdLink({required this.left, required this.onPressed, super.key});

  final int left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Color ink = context.colors.onAccent;
    final TextTheme t = context.textTheme;
    return SizedBox(
      height: 50,
      child: CommonPlateButton(
        face: [context.colors.reward],
        radius: 16,
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(Icons.play_circle_fill_rounded, size: 24, color: ink),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(context.l10n.stashAdLink, style: t.titleSmall?.copyWith(color: ink)),
                ),
              ),
              const SizedBox(width: 8),
              Text(context.l10n.stashAdsLeft(left), style: t.bodySmall?.copyWith(color: ink)),
            ],
          ),
        ),
      ),
    );
  }
}
