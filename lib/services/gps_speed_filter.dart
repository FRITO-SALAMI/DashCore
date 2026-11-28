import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';

class GpsFix {
  const GpsFix(
    this.position,
    this.kmh,
    this.distanceKm, {
    this.speedAvailable = true,
  });
  final Position position;
  final double kmh, distanceKm;
  final bool speedAvailable;
}

/// Rejects stale fixes and jumps; native Doppler speed takes priority over
/// noisy coordinate differences. No engine values are inferred from movement.
class GpsSpeedFilter {
  Position? _last;
  double _speed = 0;
  void reset() {
    _last = null;
    _speed = 0;
  }

  GpsFix? accept(Position p, DateTime now) {
    if (!p.latitude.isFinite ||
        p.latitude.abs() > 90 ||
        !p.longitude.isFinite ||
        p.longitude.abs() > 180 ||
        !p.accuracy.isFinite ||
        p.accuracy < 0 ||
        p.accuracy > 50 ||
        now.difference(p.timestamp) > const Duration(seconds: 5) ||
        p.timestamp.difference(now) > const Duration(seconds: 3))
      return null;
    final previous = _last;
    final dt = previous == null
        ? 0.0
        : p.timestamp.difference(previous.timestamp).inMilliseconds / 1000;
    if (previous != null && dt <= 0) return null;
    final meters = previous == null
        ? 0.0
        : Geolocator.distanceBetween(
            previous.latitude,
            previous.longitude,
            p.latitude,
            p.longitude,
          );
    final uncertainty = math.max(
      3.0,
      math.min(12.0, (p.accuracy + (previous?.accuracy ?? p.accuracy)) * .25),
    );
    final native =
        p.speed.isFinite &&
        p.speed >= 0 &&
        p.speed <= 120 &&
        p.speedAccuracy.isFinite &&
        p.speedAccuracy >= 0 &&
        p.speedAccuracy <= 4;
    final measured = native
        ? p.speed
        : (dt >= .5 && dt <= 5 && meters > uncertainty ? meters / dt : 0.0);
    if (previous != null &&
        dt <= 5 &&
        meters >
            math.max(
              35.0,
              (math.max(_speed, native ? measured : 0) * 1.9 + 12) * dt +
                  uncertainty,
            ))
      return null;
    if (measured > 120) return null;
    final stationary = measured < .8 && meters <= uncertainty;
    final target = stationary ? 0.0 : measured;
    final oldSpeed = _speed;
    if (previous == null || dt > 5 || stationary) {
      _speed = target;
    } else {
      final weight = dt / ((native && p.speedAccuracy <= 1.5 ? .10 : .35) + dt);
      _speed += (target - _speed) * weight;
    }
    // Native speed integration avoids counting coordinate drift while stopped.
    final distance = previous == null || dt > 5 || stationary
        ? 0.0
        : native
        ? (oldSpeed + _speed) * .5 * dt / 1000
        : meters > uncertainty
        ? meters / 1000
        : 0.0;
    _last = p;
    return GpsFix(
      p,
      _speed * 3.6,
      distance,
      speedAvailable: native || previous != null && dt <= 5,
    );
  }
}
