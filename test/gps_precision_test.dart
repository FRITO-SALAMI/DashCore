import 'package:dashcore/services/gps_speed_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  final epoch = DateTime.utc(2026, 11, 28, 12);
  Position fix(
    int seconds, {
    double speed = 0,
    double latitude = 18.4861,
    double longitude = -69.9312,
    double accuracy = 5,
    double speedAccuracy = .3,
  }) => Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: epoch.add(Duration(seconds: seconds)),
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 90,
    headingAccuracy: 1,
    speed: speed,
    speedAccuracy: speedAccuracy,
  );
  test(
    'Native speed wins over coordinate drift and distance uses meters per second',
    () {
      final filter = GpsSpeedFilter();
      expect(filter.accept(fix(0, speed: 10), epoch)!.kmh, closeTo(36, .001));
      final result = filter.accept(
        fix(1, speed: 10, longitude: -69.9311),
        epoch.add(const Duration(seconds: 1)),
      )!;
      expect(result.kmh, closeTo(36, .001));
      expect(result.distanceKm, closeTo(.01, .0001));
    },
  );
  test('Stationary jitter never accumulates a trip or phantom speed', () {
    final filter = GpsSpeedFilter();
    for (var i = 0; i < 30; i++) {
      final result = filter.accept(
        fix(i, latitude: 18.4861 + (i.isEven ? .00001 : 0)),
        epoch.add(Duration(seconds: i)),
      )!;
      expect(result.kmh, 0);
      expect(result.distanceKm, 0);
    }
  });
  test('Poor accuracy, stale, repeated and future timestamps are rejected', () {
    final f = GpsSpeedFilter();
    expect(f.accept(fix(0, accuracy: 90), epoch), isNull);
    expect(f.accept(fix(-9), epoch), isNull);
    expect(f.accept(fix(4), epoch), isNull);
    expect(f.accept(fix(0), epoch), isNotNull);
    expect(f.accept(fix(0), epoch), isNull);
  });
  test(
    'A teleport with missing native speed cannot authenticate its own jump',
    () {
      final f = GpsSpeedFilter();
      f.accept(fix(0), epoch);
      expect(
        f.accept(
          fix(1, speed: -1, longitude: -69.9302),
          epoch.add(const Duration(seconds: 1)),
        ),
        isNull,
      );
      expect(f.accept(fix(2), epoch.add(const Duration(seconds: 2)))!.kmh, 0);
    },
  );
  test('Braking to a verified standstill shows zero immediately', () {
    final f = GpsSpeedFilter();
    f.accept(fix(0, speed: 15), epoch);
    expect(f.accept(fix(1), epoch.add(const Duration(seconds: 1)))!.kmh, 0);
  });
  test('Reacquisition does not count the unknown interval as distance', () {
    final f = GpsSpeedFilter();
    f.accept(fix(0, speed: 10), epoch);
    expect(
      f
          .accept(
            fix(30, speed: 10, longitude: -69.9),
            epoch.add(const Duration(seconds: 30)),
          )!
          .distanceKm,
      0,
    );
    f.reset();
    expect(
      f
          .accept(fix(31, speed: 5), epoch.add(const Duration(seconds: 31)))!
          .distanceKm,
      0,
    );
  });
}
