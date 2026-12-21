import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/shared/widgets/buttons/ad_button.dart';

/// Out of lives: "Continue with 1 life" for a rewarded ad, counting down a few seconds, then the end screen.
class ContinueOffer extends StatefulWidget {
  const ContinueOffer({
    required this.time,
    required this.onYes,
    required this.onNo,
    this.title,
    this.yesLabel,
    this.note,
    this.noLabel,
    super.key,
  });

  /// How long the offer stays (5 s unless Remote Config says otherwise).
  final Duration time;

  final VoidCallback onYes;
  final VoidCallback onNo;

  /// Junction's own words (one life, stars) instead of the ride's.
  final String? title;
  final String? yesLabel;
  final String? note;
  final String? noLabel;

  @override
  State<ContinueOffer> createState() => _ContinueOfferState();
}

class _ContinueOfferState extends State<ContinueOffer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.time)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        widget.onNo();
      }
    })
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.colors.overlay,
      child: Center(
        child: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.title ?? context.l10n.outOfLivesTitle, style: context.textTheme.displaySmall),
                const SizedBox(height: 14),
                AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) => SizedBox(
                    width: 64,
                    height: 64,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: 1 - _c.value,
                          strokeWidth: 5,
                          color: context.colors.success,
                          backgroundColor: context.colors.button,
                        ),
                        Center(
                          child: Text(
                            '${(widget.time.inSeconds * (1 - _c.value)).ceil()}',
                            style: context.textTheme.headlineSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AdButton(
                  label: widget.yesLabel ?? context.l10n.continueWithLife,
                  onPressed: () {
                    _c.stop();
                    widget.onYes();
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  widget.note ?? context.l10n.continueNote,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyMedium?.copyWith(color: context.colors.textMuted),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: () {
                    _c.stop();
                    widget.onNo();
                  },
                  child: Text(
                    widget.noLabel ?? context.l10n.noThanks,
                    style: context.textTheme.titleSmall?.copyWith(color: context.colors.textMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
