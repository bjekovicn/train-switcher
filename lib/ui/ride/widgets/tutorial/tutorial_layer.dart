import 'package:material_ui/material_ui.dart';

import '/app/ride/domain/entities/gift_kind.dart';
import '/app/ride/domain/logic/ride_config.dart';
import '/core/extensions/context_extensions.dart';
import '/ui/ride/widgets/tutorial/tap_finger.dart';
import '/ui/shared/extensions/game_texts.dart';

/// The guided first junctions: a light dim, a ring on the sign row to tap, a tapping finger, one
/// sentence, and "Skip tutorial". Taps go through to the game.
class TutorialLayer extends StatelessWidget {
  const TutorialLayer({required this.step, required this.onSkip, this.ring, this.finger, this.gift, super.key});

  /// 1 = tap the sign row, 2 = tap anywhere, 3 = on your own, 4 = the speedometer, 5 = a gift on the right track.
  final int step;

  /// Stage coordinates.
  final Rect? ring;
  final Offset? finger;

  /// The gift on the track in front (step 5).
  final GiftKind? gift;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final String text = switch (step) {
      1 => context.l10n.tutorialSign,
      2 => context.l10n.tutorialAnywhere,
      3 => context.l10n.tutorialYourTurn,
      5 => switch (gift) {
        final GiftKind g => context.l10n.giftText(g, const RideConfig()),
        null => context.l10n.tutorialYourTurn,
      },
      _ => context.l10n.tutorialSpeedometer,
    };
    final Rect? r = ring;
    final Offset? f = finger;
    return Stack(
      children: [
        if (step <= 2)
          Positioned.fill(
            child: IgnorePointer(child: ColoredBox(color: context.colors.overlay.withValues(alpha: 0.4))),
          ),
        if (r != null)
          Positioned.fromRect(
            rect: r,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: context.colors.accent, width: 3),
                  boxShadow: [BoxShadow(color: context.colors.accent.withValues(alpha: 0.6), blurRadius: 12)],
                ),
              ),
            ),
          ),
        if (f != null) Positioned(left: f.dx, top: f.dy, child: const TapFinger()),
        Positioned(
          left: 130,
          right: 130,
          bottom: 16,
          child: IgnorePointer(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: context.colors.plate,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: context.colors.rim, width: 2.5),
                boxShadow: [BoxShadow(color: context.colors.ink, spreadRadius: 2.5, offset: const Offset(0, 2))],
              ),
              child: Text(text, textAlign: TextAlign.center, style: context.textTheme.bodyLarge),
            ),
          ),
        ),
        if (step <= 3 || step == 5)
          Positioned(
            left: 8,
            bottom: 12,
            child: TextButton(
              onPressed: onSkip,
              child: Text(
                context.l10n.tutorialSkip,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.textMuted,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
