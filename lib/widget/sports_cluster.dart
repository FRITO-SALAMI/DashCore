import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'dashboard_brand_mark.dart';
import 'dashboard_vehicle.dart';
import 'display_units.dart';
import 'music_hub.dart';
import 'tutorial/tutorial_keys.dart';

class SportsCluster extends StatelessWidget {
  const SportsCluster({
    super.key,
    required this.speed,
    required this.rpm,
    required this.temperature,
    required this.voltage,
    required this.speedUnit,
    required this.tempUnit,
    required this.engineAvailable,
    required this.reduceMotion,
    this.red = false,
    this.accent = const Color(0xFF23CCFF),
    this.sourceLabel,
    this.fuelLevel,
    this.onGarage,
    this.registerTutorialTargets = true,
  });
  final int speed, rpm, temperature;
  final double voltage;
  final String speedUnit, tempUnit;
  final bool engineAvailable, reduceMotion, red;
  final Color accent;
  final String? sourceLabel;
  final int? fuelLevel;
  final VoidCallback? onGarage;
  final bool registerTutorialTargets;
  Color get color => red ? const Color(0xFFFF293F) : accent;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFF030A10),
    child: Center(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 1000,
          height: 460,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.25,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      const DashboardBrandMark(width: 65),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: color.withValues(alpha: .45),
                              ),
                            ),
                            child: Text(
                              sourceLabel ??
                                  (engineAvailable ? 'OBD II' : 'GPS · LOCAL'),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: Colors.white,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      const DashboardClock(
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 19,
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const MusicHub(compact: true),
                      if (onGarage != null)
                        IconButton(
                          tooltip: 'Abrir garaje',
                          onPressed: onGarage,
                          icon: Icon(Icons.tune, color: color, size: 23),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(child: red ? _redInstruments() : _blueInstruments()),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF08131D),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: color.withValues(alpha: .4)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _metric(
                            Icons.thermostat_outlined,
                            'TEMP. MOTOR',
                            engineAvailable ? '$temperature' : '—',
                            tempUnit,
                            temperature / (tempUnit == '°F' ? 260 : 130),
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: _metric(
                            Icons.battery_charging_full_outlined,
                            'BATERÍA',
                            engineAvailable ? voltage.toStringAsFixed(1) : '—',
                            'V',
                            (voltage - 9) / 7,
                          ),
                        ),
                        if (!red) ...[
                          const SizedBox(width: 28),
                          Expanded(
                            child: _metric(
                              Icons.local_gas_station_outlined,
                              'COMBUSTIBLE',
                              fuelLevel == null ? '—' : '$fuelLevel',
                              '%',
                              (fuelLevel ?? 0) / 100,
                            ),
                          ),
                        ],
                      ],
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
  Widget _blueInstruments() => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 4,
        child: _dial(speed.toDouble(), speedUnit == 'MPH' ? 160 : 240, true),
      ),
      Expanded(
        flex: 2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, .6),
                  colors: [color.withValues(alpha: .13), Colors.transparent],
                ),
              ),
            ),
            const DashboardVehicle(),
          ],
        ),
      ),
      Expanded(
        flex: 4,
        child: _dial(engineAvailable ? rpm / 1000 : 0, 8, false),
      ),
    ],
  );
  Widget _redInstruments() => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 35,
        child: _dial(engineAvailable ? rpm / 1000 : 0, 8, false),
      ),
      Expanded(
        flex: 40,
        child: _dial(speed.toDouble(), speedUnit == 'MPH' ? 160 : 240, true),
      ),
      Expanded(
        flex: 25,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [color.withValues(alpha: .15), Colors.transparent],
            ),
          ),
          child: const DashboardVehicle(),
        ),
      ),
    ],
  );
  Widget _dial(double value, double maximum, bool isSpeed) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(painter: _SportsScale(color, maximum, isSpeed)),
      ),
      RepaintBoundary(
        child: reduceMotion
            ? CustomPaint(
                painter: _SportsNeedle(color, (value / maximum).clamp(0, 1)),
              )
            : TweenAnimationBuilder<double>(
                tween: Tween(end: (value / maximum).clamp(0.0, 1.0)),
                duration: const Duration(milliseconds: 130),
                curve: Curves.easeOutCubic,
                builder: (context, p, _) =>
                    CustomPaint(painter: _SportsNeedle(color, p)),
              ),
      ),
      Align(
        alignment: const Alignment(0, .25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              key: isSpeed && registerTutorialTargets
                  ? TutorialKeys.speedGaugeKey
                  : null,
              isSpeed
                  ? '$speed'
                  : engineAvailable
                  ? (rpm / 1000).toStringAsFixed(1)
                  : '—',
              style: TextStyle(
                fontFamily: 'Inter',
                color: const Color(0xFFF1F7FC),
                fontSize: isSpeed ? 69 : 38,
                height: 1.02,
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isSpeed ? speedUnit : 'RPM ×1000',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    ],
  );
  Widget _metric(
    IconData icon,
    String label,
    String value,
    String unit,
    double fraction,
  ) => Row(
    key: registerTutorialTargets
        ? (label == 'TEMP. MOTOR'
              ? TutorialKeys.temperatureGaugeKey
              : label == 'BATERÍA'
              ? TutorialKeys.voltageGaugeKey
              : null)
        : null,
    children: [
      Icon(icon, color: color, size: 26),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF9EB7C6),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 27,
                    color: Color(0xFFF1F7FC),
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  unit,
                  style: const TextStyle(fontSize: 13, color: Colors.white60),
                ),
              ],
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: 3,
              child: LinearProgressIndicator(
                value: engineAvailable ? fraction.clamp(0, 1) : 0,
                backgroundColor: const Color(0xFF1D2D38),
                color: color,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SportsScale extends CustomPainter {
  const _SportsScale(this.color, this.maximum, this.speed);
  final Color color;
  final double maximum;
  final bool speed;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero),
        radius = math.min(size.width, size.height) * .46,
        rect = Rect.fromCircle(center: center, radius: radius);
    const start = math.pi * .76, sweep = math.pi * 1.48;
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas.drawArc(
      rect.inflate(6),
      start,
      sweep,
      false,
      paint
        ..strokeWidth = 3
        ..shader = SweepGradient(
          colors: const [
            Color(0xFF2B3E4C),
            Color(0xFFDAE4EB),
            Color(0xFF3B5364),
            Color(0xFFDAE4EB),
          ],
        ).createShader(rect),
    );
    paint.shader = null;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      paint
        ..strokeWidth = 5
        ..color = color.withValues(alpha: .65),
    );
    if (!speed)
      canvas.drawArc(
        rect,
        start + sweep * .8,
        sweep * .2,
        false,
        paint
          ..color = const Color(0xFFE52139)
          ..strokeWidth = 8,
      );
    final divisions = speed ? 48 : 40;
    for (var i = 0; i <= divisions; i++) {
      final a = start + sweep * i / divisions,
          direction = Offset(math.cos(a), math.sin(a)),
          major = i % (speed ? 4 : 5) == 0;
      canvas.drawLine(
        center + direction * (radius - 7),
        center + direction * (radius - (major ? 20 : 13)),
        paint
          ..color = major
              ? const Color(0xFFE0EAF1)
              : color.withValues(alpha: .45)
          ..strokeWidth = major ? 2 : 1,
      );
      if (major) {
        final value = (maximum * i / divisions).round();
        final tp = TextPainter(
          text: TextSpan(
            text: '$value',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
              color: Color(0xFFD6E5ED),
              fontSize: 14,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          center +
              direction * (radius - 36) -
              Offset(tp.width / 2, tp.height / 2),
        );
        tp.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SportsScale old) =>
      old.color != color || old.maximum != maximum || old.speed != speed;
}

class _SportsNeedle extends CustomPainter {
  const _SportsNeedle(this.color, this.value);
  final Color color;
  final double value;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero),
        radius = math.min(size.width, size.height) * .46,
        angle = math.pi * .76 + math.pi * 1.48 * value,
        d = Offset(math.cos(angle), math.sin(angle));
    canvas.drawLine(
      center - d * 10,
      center + d * (radius - 23),
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 4, Paint()..color = const Color(0xFFC6D8E3));
  }

  @override
  bool shouldRepaint(covariant _SportsNeedle old) =>
      old.color != color || old.value != value;
}
