import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/ui/common/common_ticket.dart';

/// A paper ticket that is dealt onto the game (the end of a game, a mistake). What does not fit gets a little smaller.
class TicketSheet extends StatelessWidget {
  const TicketSheet({required this.children, this.width = 500, this.front, super.key});

  /// What is printed, one under the other; its context has the colours of the ticket.
  final List<Widget> Function(BuildContext context) children;
  final double width;

  /// In front of the dimmed game, behind the ticket (confetti).
  final Widget? front;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DimPainter(context.colors.overlay),
    child: Stack(
      children: [
        if (front != null) Positioned.fill(child: front!),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeOutBack,
              builder: (context, k, child) => Transform.translate(
                offset: Offset(0, 360 * (1 - k)),
                child: Transform.rotate(angle: 0.12 * (1 - k), child: child),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: width,
                  child: CommonTicket(
                    padding: const EdgeInsets.fromLTRB(28, 14, 28, 16),
                    child: Builder(
                      builder: (context) => Column(mainAxisSize: MainAxisSize.min, children: children(context)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Dims the whole screen, also past the edges of the stage (behind a notch).
class _DimPainter extends CustomPainter {
  const _DimPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect((Offset.zero & size).inflate(300), Paint()..color = color);

  @override
  bool hitTest(Offset position) => true;

  @override
  bool shouldRepaint(_DimPainter old) => old.color != color;
}
