import 'telemetry_presentation.dart';
import 'electric_cockpit.dart';
import 'dashboard_background.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dashboard_vehicle.dart';
import 'dashboard_safety.dart';
import 'music_hub.dart';
import 'tutorial/tutorial_keys.dart';

enum DriverPanelDesign { retro, electric, tesla }

/// Static native faces plus short value transitions. No perpetual road ticker.
class DriverPanels extends StatelessWidget {
  const DriverPanels({
    super.key,
    required this.speed,
    required this.rpm,
    required this.temperature,
    required this.voltage,
    required this.accent,
    required this.speedUnit,
    required this.tempUnit,
    required this.design,
    this.available = true,
    this.registerTargets = true,
    this.gear = '',
    this.reduceMotion = false,
  });
  final int speed, rpm, temperature;
  final double voltage;
  final Color accent;
  final String speedUnit, tempUnit, gear;
  final DriverPanelDesign design;
  final bool available, registerTargets, reduceMotion;

  @override
  Widget build(BuildContext context) {
    if (design == DriverPanelDesign.electric)
      return ElectricCockpit(
        speed: speed,
        rpm: rpm,
        temperature: temperature,
        voltage: voltage,
        accent: accent,
        speedUnit: speedUnit,
        tempUnit: tempUnit,
        available: available,
        reduceMotion: reduceMotion,
        registerTargets: registerTargets,
      );
    final color = DashboardSafety.of(context)?.accent(accent) ?? accent;
    final retro = design == DriverPanelDesign.retro;
    return DefaultTextStyle(
      style: const TextStyle(
        fontFamily: 'Inter',
        color: Colors.white,
        fontSize: 16,
        decoration: TextDecoration.none,
      ),
      child: DashboardCanvas(
        color: retro ? const Color(0xFF14120F) : const Color(0xFF080D13),
        child: Center(
          child: FittedBox(
            child: SizedBox(
              width: 1000,
              height: 450,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.25,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: retro
                      ? _retro(color)
                      : design == DriverPanelDesign.tesla
                      ? _tesla(color)
                      : _electric(color),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _speed(Color color, {double size = 104}) => Builder(
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WarningReading(
          child: Text(
            TelemetryPresentation.speedLabel(context, speed),
            key: registerTargets ? TutorialKeys.speedGaugeKey : null,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: size,
              height: 1,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        Text(
          speedUnit,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    ),
  );
  Widget _reading(
    String label,
    String value,
    String unit,
    Color color, {
    bool temp = false,
    bool rpmReading = false,
  }) => Builder(
    builder: (context) => rpmReading && !TelemetryPresentation.showRpm(context)
        ? const SizedBox.shrink()
        : KeyedSubtree(
            key: registerTargets
                ? (temp
                      ? TutorialKeys.temperatureGaugeKey
                      : rpmReading
                      ? TutorialKeys.rpmGaugeKey
                      : TutorialKeys.voltageGaugeKey)
                : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 5),
                WarningReading(
                  temperature: temp,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          value,
                          style: const TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 39,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        if (unit.isNotEmpty) ...[
                          const SizedBox(width: 7),
                          Text(
                            unit,
                            style: const TextStyle(
                              fontSize: 23,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
  );
  Widget _metrics(Color color) => Row(
    children: [
      Expanded(
        child: _reading(
          'TEMP. MOTOR',
          available ? '$temperature' : '—',
          tempUnit,
          color,
          temp: true,
        ),
      ),
      const SizedBox(width: 22),
      Expanded(
        child: _reading(
          'BATERÍA',
          available ? voltage.toStringAsFixed(1) : '—',
          'V',
          color,
        ),
      ),
      const SizedBox(width: 22),
      Expanded(
        child: _reading(
          'RPM',
          available ? '$rpm' : '—',
          '',
          color,
          rpmReading: true,
        ),
      ),
    ],
  );
  Widget _retro(Color color) => Column(
    children: [
      // Long horizontal speedometer and polished chrome evoke 1960s dashboards.
      Expanded(
        flex: 4,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _RibbonFace(color, speedUnit == 'MPH' ? 160 : 240),
              ),
            ),
            FractionallySizedBox(
              widthFactor: .92,
              heightFactor: .68,
              alignment: const Alignment(0, .18),
              child: Align(
                alignment: Alignment(
                  (speed / (speedUnit == 'MPH' ? 160 : 240)).clamp(0, 1) * 2 -
                      1,
                  0,
                ),
                child: Container(width: 3, height: 65, color: color),
              ),
            ),
            Align(
              alignment: const Alignment(0, .88),
              child: _speed(color, size: 64),
            ),
          ],
        ),
      ),
      const SizedBox(height: 26),
      Expanded(
        flex: 3,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF211D17),
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: const Color(0xFF887D6B), width: 2),
          ),
          child: _metrics(color),
        ),
      ),
    ],
  );
  Widget _electric(Color color) => Column(
    children: [
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(painter: _ElectricFace(color)),
                  ),
                  Center(child: _speed(color)),
                ],
              ),
            ),
            const SizedBox(width: 30),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),
                  _reading(
                    'RPM',
                    available ? '$rpm' : '—',
                    '',
                    color,
                    rpmReading: true,
                  ),
                  const SizedBox(height: 18),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: available ? (rpm / 8000).clamp(0, 1) : 0),
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    builder: (context, value, _) => SizedBox(
                      height: 20,
                      child: CustomPaint(painter: _RpmSegments(color, value)),
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        const Expanded(child: DashboardVehicle()),
                        if (gear.isNotEmpty)
                          Text(
                            gear,
                            style: TextStyle(fontSize: 38, color: color),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      Row(
        children: [
          Expanded(
            child: _reading(
              'TEMP. MOTOR',
              available ? '$temperature' : '—',
              tempUnit,
              color,
              temp: true,
            ),
          ),
          Expanded(
            child: _reading(
              'BATERÍA',
              available ? voltage.toStringAsFixed(1) : '—',
              'V',
              color,
            ),
          ),
          MusicHub(accentColor: color, width: 280),
        ],
      ),
    ],
  );
  Widget _tesla(Color color) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 5,
        child: Column(
          children: [
            _speed(color, size: 96),
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(painter: _LaneFace(color)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 75),
                    child: DashboardVehicle(),
                  ),
                ],
              ),
            ),
            if (gear.isNotEmpty)
              Text(
                gear,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 38),
      Container(width: 1, color: const Color(0xFF29333E)),
      const SizedBox(width: 38),
      Expanded(
        flex: 4,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _reading(
              'TEMP. MOTOR',
              available ? '$temperature' : '—',
              tempUnit,
              color,
              temp: true,
            ),
            _reading(
              'BATERÍA',
              available ? voltage.toStringAsFixed(1) : '—',
              'V',
              color,
            ),
            _reading(
              'RPM',
              available ? '$rpm' : '—',
              '',
              color,
              rpmReading: true,
            ),
            MusicHub(accentColor: color, width: 320),
          ],
        ),
      ),
    ],
  );
}

class _RibbonFace extends CustomPainter {
  const _RibbonFace(this.color, this.limit);
  final Color color;
  final int limit;
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromLTWH(0, 4, s.width, s.height * .64);
    c.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(36)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..shader = const LinearGradient(
          colors: [Color(0xFF6B655C), Color(0xFFE8E3D6), Color(0xFF514E48)],
        ).createShader(r),
    );
    for (var i = 0; i <= 48; i++) {
      final x = s.width * (.04 + .92 * i / 48), major = i % 4 == 0;
      c.drawLine(
        Offset(x, s.height * .26),
        Offset(x, s.height * (major ? .44 : .34)),
        Paint()
          ..strokeWidth = major ? 2 : 1
          ..color = color,
      );
      if (major) {
        final t = TextPainter(
          text: TextSpan(
            text: '${(limit * i / 48).round()}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 21,
              fontWeight: FontWeight.w600,
              color: Color(0xFFE9DFCA),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        t.paint(c, Offset(x - t.width / 2, s.height * .1));
        t.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_RibbonFace old) =>
      old.color != color || old.limit != limit;
}

class _ElectricFace extends CustomPainter {
  const _ElectricFace(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromCircle(
      center: s.center(Offset.zero),
      radius: s.shortestSide * .46,
    );
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    c.drawArc(
      r,
      math.pi * .7,
      math.pi * 1.6,
      false,
      p..color = const Color(0xFF203442),
    );
    for (var i = 0; i < 30; i++)
      c.drawArc(
        r,
        math.pi * (.7 + i * 1.6 / 30),
        math.pi * .035,
        false,
        p..color = color.withValues(alpha: .25 + .7 * i / 30),
      );
    c.drawArc(
      r.deflate(16),
      math.pi * .7,
      math.pi * 1.6,
      false,
      p
        ..strokeWidth = 1
        ..color = color.withValues(alpha: .3),
    );
  }

  @override
  bool shouldRepaint(_ElectricFace old) => old.color != color;
}

class _RpmSegments extends CustomPainter {
  const _RpmSegments(this.color, this.value);
  final Color color;
  final double value;
  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < 24; i++)
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * s.width / 24, 0, s.width / 24 - 3, s.height),
          const Radius.circular(2),
        ),
        Paint()
          ..color = i / 24 < value
              ? (i > 19 ? Colors.redAccent : color)
              : const Color(0xFF1D2A36),
      );
  }

  @override
  bool shouldRepaint(_RpmSegments old) =>
      old.color != color || old.value != value;
}

class _LaneFace extends CustomPainter {
  const _LaneFace(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    for (final side in [-1, 1])
      c.drawLine(
        Offset(s.width * (.5 + side * .12), 0),
        Offset(s.width * (.5 + side * .40), s.height),
        Paint()
          ..color = color.withValues(alpha: .3)
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_LaneFace old) => old.color != color;
}
