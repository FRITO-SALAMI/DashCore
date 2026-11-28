import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/services.dart';

class OrbitCountry {
  const OrbitCountry(this.name, this.rings);
  final String name;
  final List<List<Offset>> rings;
  bool contains(double latitude, double longitude) {
    final point = Offset(longitude, latitude);
    for (final ring in rings) {
      var inside = false;
      for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
        final a = ring[i], b = ring[j];
        if ((a.dy > point.dy) != (b.dy > point.dy) &&
            point.dx < (b.dx - a.dx) * (point.dy - a.dy) / (b.dy - a.dy) + a.dx)
          inside = !inside;
      }
      if (inside) return true;
    }
    return false;
  }
}

class OrbitGeography {
  static List<OrbitCountry>? _countries;
  static Future<List<OrbitCountry>> load() async {
    if (_countries != null) return _countries!;
    final bytes = await rootBundle.load('assets/maps/orbit_world.json.gz');
    final raw =
        jsonDecode(
              utf8.decode(
                gzip.decode(
                  bytes.buffer.asUint8List(
                    bytes.offsetInBytes,
                    bytes.lengthInBytes,
                  ),
                ),
              ),
            )
            as List;
    return _countries = raw
        .map(
          (country) => OrbitCountry(
            country[0] as String,
            (country[1] as List)
                .map(
                  (ring) => (ring as List)
                      .map(
                        (p) => Offset(
                          (p[0] as num).toDouble(),
                          (p[1] as num).toDouble(),
                        ),
                      )
                      .toList(growable: false),
                )
                .toList(growable: false),
          ),
        )
        .toList(growable: false);
  }
}

/// Shared orthographic projection for GPS points and geographic country contours.
Offset? projectOrbitPoint(
  Offset lonLat,
  Offset center,
  double radius,
  double rotation, {
  double tilt = .32,
}) {
  return projectOrbitCoordinate(
    lonLat,
    center,
    radius,
    math.sin(rotation),
    math.cos(rotation),
    tilt: tilt,
  );
}

final _orbitSpherePoints = Expando<(double, double, double)>();
final _defaultSinTilt = math.sin(.32), _defaultCosTilt = math.cos(.32);

Offset? projectOrbitCoordinate(
  Offset lonLat,
  Offset center,
  double radius,
  double sinRotation,
  double cosRotation, {
  double tilt = .32,
}) {
  final point = _orbitSpherePoints[lonLat] ??= (() {
    final lon = lonLat.dx * math.pi / 180, lat = lonLat.dy * math.pi / 180;
    return (
      math.cos(lat) * math.sin(lon),
      math.sin(lat),
      math.cos(lat) * math.cos(lon),
    );
  })();
  final x = point.$1 * cosRotation + point.$3 * sinRotation,
      z0 = point.$3 * cosRotation - point.$1 * sinRotation;
  final sinTilt = tilt == .32 ? _defaultSinTilt : math.sin(tilt),
      cosTilt = tilt == .32 ? _defaultCosTilt : math.cos(tilt);
  final y = point.$2 * cosTilt - z0 * sinTilt,
      z = point.$2 * sinTilt + z0 * cosTilt;
  if (z < 0) return null;
  return center + Offset(radius * x, -radius * y);
}
