import 'dart:ui';

import '/app/endless/domain/logic/track_map.dart';
import '/app/railway/domain/logic/vec.dart';
import '/ui/shared/widgets/painting/paint_kit.dart';
import '/ui/shared/widgets/painting/side/art_palette.dart';
import '/ui/shared/widgets/painting/side/side_kit.dart';

const double _gauge = 4.5;

final Expando<Path> _rails = Expando();
final Expando<Path> _line = Expando();

/// Both rails of a track, worked out once.
Path _railsOf(TrackEdge e) => _rails[e] ??= Path()
  ..addPath(PaintKit.offsetPath(_points(e), -_gauge), Offset.zero)
  ..addPath(PaintKit.offsetPath(_points(e), _gauge), Offset.zero);

Path _lineOf(TrackEdge e) => _line[e] ??= PaintKit.offsetPath(_points(e), 0);

List<Offset> _points(TrackEdge e) => [for (final Vec v in e.pts) Offset(v.x, v.y)];

/// The beds of [tracks], in layers, so that they join without seams.
void paintTrackBeds(Canvas canvas, ArtPalette c, Iterable<TrackEdge> tracks, {double alpha = 1}) {
  for (final TrackEdge e in tracks) {
    canvas.drawPath(_lineOf(e), pen(c.scene.boardBed.withValues(alpha: alpha), 27));
  }
  for (final TrackEdge e in tracks) {
    canvas.drawPath(_lineOf(e), pen(c.scene.boardBallast.withValues(alpha: alpha), 23.5));
  }
  final Paint sleeper = Paint()..color = c.app.sleeper.withValues(alpha: alpha);
  final Paint rail = pen(c.app.railOff.withValues(alpha: alpha), 2.2, cap: StrokeCap.butt);
  for (final TrackEdge e in tracks) {
    PaintKit.sleepers(canvas, _points(e), sleeper, 8.5, 3.4, 10, 5);
    canvas.drawPath(_railsOf(e), rail);
  }
}

/// Where [paintSetTrack] draws.
Rect setTrackArea(TrackEdge e) => _railsOf(e).getBounds().inflate(4);

/// White rails: where the next train really goes.
void paintSetTrack(Canvas canvas, ArtPalette c, TrackEdge e, {double alpha = 1}) {
  final Path rails = _railsOf(e);
  canvas
    ..drawPath(rails, pen(c.ink.withValues(alpha: alpha), 4.6))
    ..drawPath(rails, pen(c.app.rail.withValues(alpha: alpha), 2.9));
}
