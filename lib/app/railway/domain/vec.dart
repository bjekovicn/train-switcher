/// A point or direction in world units (the world is 720 × 400, landscape).
class Vec {
  const Vec(this.x, this.y);

  final double x;
  final double y;
}

/// A point on a track with the direction of travel (radians).
class TrackPoint {
  const TrackPoint(this.x, this.y, this.angle);

  final double x;
  final double y;
  final double angle;
}
