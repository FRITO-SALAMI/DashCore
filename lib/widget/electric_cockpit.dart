import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dashboard_background.dart';
import 'dashboard_safety.dart';
import 'dashboard_vehicle.dart';
import 'music_hub.dart';
import 'display_units.dart';
import 'telemetry_presentation.dart';
import 'tutorial/tutorial_keys.dart';

/// Competition-style hierarchy: one dominant speed dial, a shift rail and
/// large secondary readings. Native paths; animation only follows new samples.
class ElectricCockpit extends StatelessWidget {
  const ElectricCockpit({
    super.key,
    required this.speed,
    required this.rpm,
    required this.temperature,
    required this.voltage,
    required this.accent,
    required this.speedUnit,
    required this.tempUnit,
    required this.available,
    required this.reduceMotion,
    this.registerTargets = true,
  });
  final int speed, rpm, temperature;
  final double voltage;
  final Color accent;
  final String speedUnit, tempUnit;
  final bool available, reduceMotion, registerTargets;
  @override
  Widget build(BuildContext context) {
    final color = DashboardSafety.of(context)?.accent(accent) ?? accent;
    final showRpm = TelemetryPresentation.showRpm(context);
    return DashboardCanvas(
      color: const Color(0xFF03080D),
      child: Center(
        child: FittedBox(
          child: SizedBox(
            width: 1080,
            height: 480,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(30, 12, 30, 18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (showRpm)
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  available ? '$rpm' : '—',
                                  key: registerTargets
                                      ? TutorialKeys.rpmGaugeKey
                                      : null,
                                  style: TextStyle(
                                    color: color,
                                    fontSize: 38,
                                    fontWeight: FontWeight.w800,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'RPM',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  child: SizedBox(
                                    height: 20,
                                    child: CustomPaint(
                                      painter: _ShiftRail(
                                        color,
                                        available ? rpm / 8000 : 0,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          const Spacer(),
                        const SizedBox(width: 22),
                        const DashboardClock(
                          style: TextStyle(color: Colors.white70, fontSize: 20),
                        ),
                        const SizedBox(width: 12),
                        const MusicHub(compact: true),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: 210,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _metric(
                                  'TEMP. MOTOR',
                                  available ? '$temperature' : '—',
                                  tempUnit,
                                  Icons.thermostat_outlined,
                                  color,
                                  true,
                                ),
                                const SizedBox(height: 22),
                                _metric(
                                  'BATERÍA',
                                  available ? voltage.toStringAsFixed(1) : '—',
                                  'V',
                                  Icons.battery_charging_full_outlined,
                                  color,
                                  false,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                RepaintBoundary(
                                  child: CustomPaint(
                                    painter: _CockpitFace(
                                      color,
                                      speedUnit == 'MPH' ? 160 : 240,
                                    ),
                                  ),
                                ),
                                RepaintBoundary(
                                  child: TweenAnimationBuilder<double>(
                                    tween: Tween(
                                      end:
                                          (speed /
                                                  (speedUnit == 'MPH'
                                                      ? 160
                                                      : 240))
                                              .clamp(0.0, 1.0),
                                    ),
                                    duration: reduceMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 160),
                                    builder: (_, v, _) => CustomPaint(
                                      painter: _SpeedArc(color, v),
                                    ),
                                  ),
                                ),
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      WarningReading(
                                        child: Text(
                                          TelemetryPresentation.speedLabel(
                                            context,
                                            speed,
                                          ),
                                          key: registerTargets
                                              ? TutorialKeys.speedGaugeKey
                                              : null,
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 140,
                                            height: 1,
                                            fontWeight: FontWeight.w800,
                                            fontStyle: FontStyle.italic,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        speedUnit,
                                        style: TextStyle(
                                          color: color,
                                          fontSize: 27,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          const SizedBox(width: 205, child: DashboardVehicle()),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              color.withValues(alpha: .7),
                              Colors.transparent,
                            ],
                          ),
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metric(
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
    bool temperature,
  ) => Container(
    padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
    decoration: BoxDecoration(
      color: const Color(0x990C1821),
      border: Border(left: BorderSide(color: color, width: 3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        WarningReading(
          temperature: temperature,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 7),
                Text(unit, style: TextStyle(color: color, fontSize: 24)),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _ShiftRail extends CustomPainter {
  _ShiftRail(this.color, this.value);
  final Color color;
  final double value;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint();
    for (var i = 0; i < 30; i++) {
      final x = i * s.width / 30, w = s.width / 30 - 3;
      p.color = i / 30 < value
          ? (i > 25 ? const Color(0xFFFF344A) : color)
          : const Color(0xFF1B2B36);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, w, s.height),
          const Radius.circular(2),
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_ShiftRail old) =>
      old.value != value || old.color != color;
}

class _CockpitFace extends CustomPainter {
  _CockpitFace(this.color, this.limit);
  final Color color;
  final int limit;
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width / 2, s.height * .53),
        r = math.min(s.width * .47, s.height * .49);
    final p = Paint()..style = PaintingStyle.stroke;
    c.drawArc(
      Rect.fromCircle(center: center, radius: r),
      math.pi * .75,
      math.pi * 1.5,
      false,
      p
        ..color = const Color(0xFF21343E)
        ..strokeWidth = 2,
    );
    c.drawArc(
      Rect.fromCircle(center: center, radius: r * .82),
      math.pi * .75,
      math.pi * 1.5,
      false,
      p
        ..color = color.withValues(alpha: .13)
        ..strokeWidth = 1,
    );
    for (var i = 0; i <= 48; i++) {
      final angle = math.pi * (.75 + 1.5 * i / 48),
          dir = Offset(math.cos(angle), math.sin(angle));
      c.drawLine(
        center + dir * r,
        center + dir * (r - (i % 4 == 0 ? 16 : 7)),
        p
          ..color = i % 4 == 0
              ? const Color(0xFFBDD0D8)
              : const Color(0xFF3D5562)
          ..strokeWidth = i % 4 == 0 ? 2 : 1,
      );
      if (i % 8 == 0) {
        final text = TextPainter(
          text: TextSpan(
            text: '${(limit * i / 48).round()}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 17,
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        final point = center + dir * (r - 33);
        text.paint(c, point - Offset(text.width / 2, text.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_CockpitFace old) =>
      old.color != color || old.limit != limit;
}

class _SpeedArc extends CustomPainter {
  _SpeedArc(this.color, this.value);
  final Color color;
  final double value;
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width / 2, s.height * .53),
        r = math.min(s.width * .47, s.height * .49) + 6;
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5
      ..color = color;
    c.drawArc(
      Rect.fromCircle(center: center, radius: r),
      math.pi * .75,
      math.pi * 1.5 * value,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(_SpeedArc old) => old.value != value || old.color != color;
}
