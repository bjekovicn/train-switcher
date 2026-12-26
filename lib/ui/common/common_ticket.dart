import 'package:material_ui/material_ui.dart';

import '/core/extensions/context_extensions.dart';
import '/core/theme/app_theme.dart';

/// A paper ticket with a perforated edge. Everything inside gets the colours of print on paper by itself.
class CommonTicket extends StatelessWidget {
  const CommonTicket({required this.child, this.padding = const EdgeInsets.fromLTRB(18, 14, 18, 14), super.key});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Theme(
    data: AppTheme.ticket(Theme.of(context)),
    child: Builder(
      builder: (context) => DefaultTextStyle.merge(
        style: context.textTheme.bodyMedium,
        child: CustomPaint(
          painter: _TicketPainter(context.colors.background, context.colors.ticketEdge, context.colors.ink),
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

class _TicketPainter extends CustomPainter {
  const _TicketPainter(this.paper, this.edge, this.ink);

  final Color paper;
  final Color edge;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect card = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(16));
    canvas
      ..drawRRect(card.shift(const Offset(0, 5)).inflate(3), Paint()..color = ink)
      ..drawRRect(card.inflate(3), Paint()..color = ink)
      ..drawRRect(card, Paint()..color = paper);
    final Paint holes = Paint()..color = edge;
    for (double y = 14; y < size.height - 8; y += 12) {
      canvas
        ..drawCircle(Offset(7, y), 1.8, holes)
        ..drawCircle(Offset(size.width - 7, y), 1.8, holes);
    }
  }

  @override
  bool shouldRepaint(_TicketPainter old) => old.paper != paper || old.edge != edge || old.ink != ink;
}
