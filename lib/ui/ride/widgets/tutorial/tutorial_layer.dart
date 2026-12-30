import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/ride/state/tutorial_step.dart';
import '/ui/ride/widgets/tutorial/spotlight_painter.dart';
import '/ui/ride/widgets/tutorial/tap_finger.dart';
import '/ui/ride/widgets/tutorial/tutorial_phrase.dart';

/// The guided first ride (Nick, 31.12.): a few big words at a time and nothing to read before it. While the train
/// waits, the car and the station of its colour are lit and joined, with a tapping finger. Taps go through to the game.
class TutorialLayer extends StatelessWidget {
  const TutorialLayer({required this.step, required this.onSkip, this.pair, super.key});

  final TutorialStep step;

  /// While the train waits: the car and its row on the sign, in stage coordinates.
  final (Rect car, Rect row)? pair;
  final VoidCallback onSkip;

  String? _text(BuildContext context) => switch (step) {
    TutorialStep.none => null,
    TutorialStep.start => context.l10n.tutorialStart,
    TutorialStep.match => context.l10n.tutorialMatch,
    TutorialStep.anywhere => context.l10n.tutorialAnywhere,
    TutorialStep.yourTurn => context.l10n.tutorialYourTurn,
    TutorialStep.praise => context.l10n.tutorialPraise,
    TutorialStep.gift => context.l10n.tutorialGift,
    TutorialStep.rocket => context.l10n.tipRocket,
    TutorialStep.lives => context.l10n.tutorialLives,
    TutorialStep.speed => context.l10n.tutorialSpeed,
  };

  @override
  Widget build(BuildContext context) {
    final String? text = _text(context);
    final (Rect, Rect)? p = pair;
    return LayoutBuilder(
      builder: (context, box) {
        final Offset? finger = switch (step) {
          TutorialStep.match || TutorialStep.gift => p?.$2.centerRight.translate(-6, 0),
          TutorialStep.anywhere => Offset(box.maxWidth * 0.3, box.maxHeight * 0.68),
          TutorialStep.speed => Offset(box.maxWidth - 62, 48),
          _ => null,
        };
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (p != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: SpotlightPainter(
                      car: p.$1,
                      row: p.$2,
                      dim: context.colors.overlay.withValues(alpha: 0.5),
                      accent: context.colors.accent,
                    ),
                  ),
                ),
              ),
            if (finger != null) Positioned(left: finger.dx, top: finger.dy, child: const TapFinger()),
            if (text != null)
              Positioned(
                left: 130,
                right: 130,
                bottom: 18,
                child: TutorialPhrase(key: ValueKey(step), text: text),
              ),
            // from the lives on there is nothing left to skip
            if (step != TutorialStep.lives && step != TutorialStep.speed)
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
      },
    );
  }
}
