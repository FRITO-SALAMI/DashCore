import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'dashboard_safety.dart';

/// Machined instrument surfaces shared by the geographic dashboards.
/// Shapes and scales repaint only when their dimensions or accent change.
class MapSurface extends StatelessWidget {
  const MapSurface({
    super.key,
    required this.accent,
    required this.child,
    this.glass = false,
    this.padding = EdgeInsets.zero,
  });
  final Color accent;
  final Widget child;
  final bool glass;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: const _MapHull(),
    child: CustomPaint(
      painter: _MapSurfacePaint(accent, glass),
      foregroundPainter: _MapEdgePaint(accent),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class _MapHull extends CustomClipper<Path> {
  const _MapHull();
  @override
  Path getClip(Size s) {
    final cut = math.min(22.0, s.shortestSide * .12);
    return Path()
      ..moveTo(cut, 0)
      ..lineTo(s.width - cut, 0)
      ..lineTo(s.width, cut)
      ..lineTo(s.width, s.height - cut)
      ..lineTo(s.width - cut, s.height)
      ..lineTo(cut, s.height)
      ..lineTo(0, s.height - cut)
      ..lineTo(0, cut)
      ..close();
  }

  @override
  bool shouldReclip(_MapHull old) => false;
}

class _MapSurfacePaint extends CustomPainter {
  const _MapSurfacePaint(this.accent, this.glass);
  final Color accent;
  final bool glass;
  @override
  void paint(Canvas c, Size s) {
    final rect = Offset.zero & s;
    c.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(const Color(0xF20B1B28), accent, .07)!,
            glass ? const Color(0xC8040B13) : const Color(0xFF040B13),
            const Color(0xEB0B141F),
          ],
          stops: const [0, .57, 1],
        ).createShader(rect),
    );
    c.drawRect(
      Rect.fromLTWH(0, 0, s.width, 2),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: .22),
            Colors.transparent,
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_MapSurfacePaint old) =>
      old.accent != accent || old.glass != glass;
}

class _MapEdgePaint extends CustomPainter {
  const _MapEdgePaint(this.accent);
  final Color accent;
  @override
  void paint(Canvas c, Size s) {
    final shape = const _MapHull().getClip(s);
    c.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = accent.withValues(alpha: .38),
    );
    final cut = math.min(22.0, s.shortestSide * .12);
    c.drawPath(
      Path()
        ..moveTo(1, math.min(s.height * .35, cut + 28))
        ..lineTo(1, cut)
        ..lineTo(cut, 1)
        ..lineTo(math.min(s.width * .35, cut + 58), 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = accent,
    );
    c.drawPath(
      Path()
        ..moveTo(s.width - 1, s.height - math.min(s.height * .35, cut + 28))
        ..lineTo(s.width - 1, s.height - cut)
        ..lineTo(s.width - cut, s.height - 1)
        ..lineTo(s.width - math.min(s.width * .35, cut + 58), s.height - 1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = accent.withValues(alpha: .62),
    );
  }

  @override
  bool shouldRepaint(_MapEdgePaint old) => old.accent != accent;
}

class MapReadout extends StatelessWidget {
  const MapReadout({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.accent,
    required this.fraction,
    this.temperature = false,
  });
  final String label, value, unit;
  final IconData icon;
  final Color accent;
  final double fraction;
  final bool temperature;
  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: 340,
      height: 140,
      child: MapSurface(
        accent: accent,
        glass: true,
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 14),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: accent.withValues(alpha: .25)),
                gradient: RadialGradient(
                  colors: [accent.withValues(alpha: .16), Colors.transparent],
                ),
              ),
              child: Icon(icon, color: accent, size: 35),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .8,
                      color: Color(0xFFB9CDD9),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: WarningReading(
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
                                fontSize: 52,
                                height: 1,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFF2F7FC),
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              unit,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 5,
                    width: double.infinity,
                    child: CustomPaint(painter: _MapSegments(accent, fraction)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class MapSpeedDial extends StatelessWidget {
  const MapSpeedDial({
    super.key,
    required this.speed,
    required this.unit,
    required this.accent,
  });
  final int speed;
  final String unit;
  final Color accent;
  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: 300,
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _MapSpeedFace(accent, unit == 'MPH' ? 160 : 240),
            ),
          ),
          RepaintBoundary(
            child: CustomPaint(
              painter: _MapSpeedArc(
                accent,
                speed / (unit == 'MPH' ? 160 : 240),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, .12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                WarningReading(
                  child: Text(
                    '$speed',
                    style: const TextStyle(
                      fontSize: 88,
                      height: 1,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _MapSpeedFace extends CustomPainter {
  const _MapSpeedFace(this.color, this.limit);
  final Color color;
  final int limit;
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width * .5, s.height * .52),
        r = s.width * .44,
        rect = Rect.fromCircle(center: center, radius: r);
    c.drawCircle(
      center,
      r * .89,
      Paint()
        ..shader = RadialGradient(
          colors: const [Color(0xFF142430), Color(0xFF030911)],
        ).createShader(rect),
    );
    final p = Paint()..style = PaintingStyle.stroke;
    c.drawArc(
      rect,
      math.pi * .72,
      math.pi * 1.56,
      false,
      p
        ..strokeWidth = 2
        ..shader = const LinearGradient(
          colors: [Color(0xFF738794), Color(0xFFE9F5FA), Color(0xFF243C4B)],
        ).createShader(rect),
    );
    p.shader = null;
    c.drawArc(
      rect.deflate(7),
      math.pi * .72,
      math.pi * 1.56,
      false,
      p
        ..strokeWidth = 7
        ..color = color.withValues(alpha: .15),
    );
    c.drawArc(
      rect.deflate(34),
      math.pi * .72,
      math.pi * 1.56,
      false,
      p
        ..strokeWidth = 1
        ..color = color.withValues(alpha: .2),
    );
    for (var i = 0; i <= 40; i++) {
      final a = math.pi * (.72 + 1.56 * i / 40),
          d = Offset(math.cos(a), math.sin(a)),
          major = i % 5 == 0;
      c.drawLine(
        center + d * (r - 17),
        center + d * (r - (major ? 28 : 22)),
        p
          ..strokeWidth = (major ? 2 : 1)
          ..color = (major
              ? const Color(0xFFD0DFE6)
              : color.withValues(alpha: .5)),
      );
      if (major) {
        final t = TextPainter(
          text: TextSpan(
            text: '${(limit * i / 40).round()}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF829BAA),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        t.paint(c, center + d * (r - 40) - Offset(t.width / 2, t.height / 2));
        t.dispose();
      }
    }
  }

  @override
  bool shouldRepaint(_MapSpeedFace old) =>
      old.color != color || old.limit != limit;
}

class _MapSpeedArc extends CustomPainter {
  const _MapSpeedArc(this.color, this.value);
  final Color color;
  final double value;
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(s.width * .5, s.height * .52), r = s.width * .44;
    c.drawArc(
      Rect.fromCircle(center: center, radius: r - 7),
      math.pi * .72,
      math.pi * 1.56 * value.clamp(0, 1),
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 7
        ..color = color,
    );
    final a = math.pi * (.72 + 1.56 * value.clamp(0, 1)),
        d = Offset(math.cos(a), math.sin(a));
    c.drawLine(
      center + d * (r - 32),
      center + d * (r - 2),
      Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(_MapSpeedArc old) =>
      old.color != color || old.value != value;
}

class MapRpmRail extends StatelessWidget {
  const MapRpmRail({super.key, required this.rpm, required this.accent});
  final int rpm;
  final Color accent;
  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: 440,
      height: 92,
      child: MapSurface(
        accent: accent,
        glass: true,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RPM',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: Color(0xFF9FB4C2),
                        letterSpacing: 1,
                      ),
                    ),
                    Text(
                      '$rpm',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 28,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: SizedBox(
                height: 18,
                child: CustomPaint(
                  painter: _MapSegments(accent, rpm / 8000, redline: true),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _MapSegments extends CustomPainter {
  const _MapSegments(this.color, this.value, {this.redline = false});
  final Color color;
  final double value;
  final bool redline;
  @override
  void paint(Canvas c, Size s) {
    for (var i = 0; i < 20; i++) {
      final rect = Rect.fromLTWH(
        i * s.width / 20,
        0,
        s.width / 20 - 3,
        s.height,
      );
      final lit = (i + .5) / 20 <= value.clamp(0, 1);
      c.drawRect(
        rect,
        Paint()
          ..color = lit
              ? (redline && i > 16 ? const Color(0xFFFF3A4E) : color)
              : const Color(0xFF20313E),
      );
    }
  }

  @override
  bool shouldRepaint(_MapSegments old) =>
      old.color != color || old.value != value || old.redline != redline;
}
