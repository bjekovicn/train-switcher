import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_flap.dart';
import '/ui/common/common_plate_button.dart';
import '/ui/home/widgets/menu/mode_disc.dart';

/// The big golden Play button across the screen, with the best score on split-flap cards. A shine runs over it now and then.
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
                    FractionalTranslation(translation: Offset(-1.2 + 14 * _shine.value, 0), child: child),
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const ModeDisc(icon: Icons.play_arrow_rounded, size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(widget.label, style: t.displaySmall?.copyWith(color: ink)),
                      ),
                    ),
                    if (widget.best > 0) ...[
                      const SizedBox(width: 10),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(context.l10n.statBest, style: t.titleSmall?.copyWith(color: ink)),
                          const SizedBox(height: 3),
                          CommonFlap.number(widget.best, style: t.titleMedium!),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
