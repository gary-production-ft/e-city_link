/// Map-agnostic geographic coordinate.
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is GeoPoint &&
            other.latitude == latitude &&
            other.longitude == longitude);
  }

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
