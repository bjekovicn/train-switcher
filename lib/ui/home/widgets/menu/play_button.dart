import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/common/common_plate_button.dart';

/// The big golden Play button, with the best score on split-flap cards. A shine runs over it now and then.
class PlayButton extends StatefulWidget {
  const PlayButton({required this.label, required this.onPressed, this.best = 0, super.key});

  final String label;

  /// The best score; 0 before the first game (then it is not shown).
  final int best;
  final VoidCallback onPressed;

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton> with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _shine.stop();
    } else if (!_shine.isAnimating) {
      _shine.repeat();
    }
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme t = context.textTheme;
    final Color ink = context.colors.onAccent;
    return SizedBox(
      width: 300,
      height: 88,
      child: CommonPlateButton(
        label: widget.best > 0 ? '${widget.label}, ${context.l10n.statBest} ${widget.best}' : widget.label,
        face: context.colors.playGradient,
        radius: 24,
        rim: 3,
        onPressed: widget.onPressed,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _shine,
                builder: (context, child) =>
                    FractionalTranslation(translation: Offset(-1.2 + 5 * _shine.value, 0), child: child),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Transform(
                    transform: Matrix4.skewX(-0.35),
                    child: SizedBox(
                      width: 34,
                      height: 100,
                      child: ColoredBox(color: context.colors.rim.withValues(alpha: 0.4)),
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.label, style: t.headlineMedium?.copyWith(color: ink)),
                  if (widget.best > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.l10n.statBest, style: t.titleSmall?.copyWith(color: ink)),
                        const SizedBox(width: 6),
                        CommonFlap.number(widget.best, style: t.titleSmall!),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
