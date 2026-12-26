import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';

/// "▶ Free power-up for your stash · N today": opens the picker (shield, magnet, extra car or life), then a rewarded
/// ad puts the pick into the stash.
class StashAdLink extends StatelessWidget {
  const StashAdLink({required this.left, required this.onPressed, super.key});

  final int left;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.panel,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.play_circle_fill_rounded, size: 20, color: context.colors.success),
              Text(
                context.l10n.stashAdLink,
                style: context.textTheme.titleSmall?.copyWith(color: context.colors.success),
              ),
              Text(
                context.l10n.stashAdsLeft(left),
                style: context.textTheme.bodySmall?.copyWith(color: context.colors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
