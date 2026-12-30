import 'package:flutter/rendering.dart';

/// Dims the stage except the car and its row on the sign, and joins the two with a line of dots: the same colour.
class SpotlightPainter extends CustomPainter {
  const SpotlightPainter({required this.car, required this.row, required this.dim, required this.accent});

  final Rect car;
  final Rect row;
  final Color dim;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect a = RRect.fromRectAndRadius(car, const Radius.circular(14));
    final RRect b = RRect.fromRectAndRadius(row, const Radius.circular(10));
    // far past the edges, because the scene is painted there too
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(2000))
        ..addRRect(a)
        ..addRRect(b),
      Paint()..color = dim,
    );
    final Paint ring = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas
      ..drawRRect(a, ring)
      ..drawRRect(b, ring);
    // an arc from the top of the car to the side of the sign row
    final Offset from = car.topCenter.translate(0, -4);
    final Offset to = row.centerLeft.translate(-6, 0);
    final Offset bend = Offset(from.dx, to.dy);
    final Paint dot = Paint()..color = accent;
    final int count = ((to - from).distance / 14).ceil().clamp(4, 40);
    for (int i = 1; i <= count; i++) {
      final double k = i / count;
      canvas.drawCircle(Offset.lerp(Offset.lerp(from, bend, k), Offset.lerp(bend, to, k), k)!, 2.5, dot);
    }
  }

  @override
  bool shouldRepaint(SpotlightPainter old) =>
      old.car != car || old.row != row || old.dim != dim || old.accent != accent;
}
