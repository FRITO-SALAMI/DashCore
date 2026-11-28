import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/local_vehicle_catalog.dart';
import '../models/startup_configuration.dart';
import '../models/vehicle_model.dart';
import '../services/ignition_sound.dart';
import '../utils/vehicle_presentation.dart';
import 'realistic_vehicle_body.dart';

class NativeStartupSplash extends StatefulWidget {
  const NativeStartupSplash({
    super.key,
    required this.config,
    required this.child,
    this.vehicle = defaultSportVehicle,
    this.colorHex = '#FFFFFF',
    this.ready = true,
    this.dashboardReady = true,
    this.accSleeping = false,
    this.compact = false,
  });
  final StartupConfiguration config;
  final Widget child;
  final Vehicle? vehicle;
  final String colorHex;
  final bool ready, dashboardReady, accSleeping, compact;
  @override
  State<NativeStartupSplash> createState() => _NativeStartupSplashState();
}

class _NativeStartupSplashState extends State<NativeStartupSplash>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller = AnimationController(vsync: this);
  final _frame = ValueNotifier<double>(0);
  final _sound = IgnitionSound();
  bool _visible = true, _started = false;
  double _lastFrame = -1;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.addListener(_tick);
  }

  void _tick() {
    final t = _controller.value;
    if (t - _lastFrame >=
            1 /
                (widget.config.duration.inMilliseconds /
                    1000 *
                    (widget.compact ? 24 : 40)) ||
        t == 1) {
      _lastFrame = t;
      _frame.value = t;
    }
    if (t == 1 && mounted) {
      unawaited(_sound.stop());
      setState(() => _visible = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void didUpdateWidget(covariant NativeStartupSplash old) {
    super.didUpdateWidget(old);
    if (old.accSleeping && !widget.accSleeping) {
      _started = false;
      _visible = true;
      _lastFrame = -1;
      _controller.value = 0;
    }
    _start();
  }

  void _start() {
    if (!widget.ready || !_visible) return;
    if (widget.accSleeping ||
        MediaQuery.maybeDisableAnimationsOf(context) == true) {
      _controller.stop();
      _visible = false;
      unawaited(_sound.stop());
      return;
    }
    if (_started) return;
    _started = true;
    _controller.duration = widget.config.duration;
    _controller.forward();
    if (widget.config.sound) unawaited(_sound.play());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _controller.stop();
      unawaited(_sound.stop());
      if (mounted) setState(() => _visible = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _frame.dispose();
    unawaited(_sound.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible || !widget.dashboardReady;
    return AnimatedBuilder(
      animation: _frame,
      child: widget.child,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          TickerMode(
            enabled: !visible,
            child: Offstage(
              offstage: visible && _frame.value < .9,
              child: child,
            ),
          ),
          if (visible)
            Semantics(
              label: 'Arranque ${widget.config.scene.label}',
              child: RepaintBoundary(
                child: StartupArtwork(
                  config: widget.config,
                  progress: _frame.value,
                  vehicle: widget.vehicle,
                  colorHex: widget.colorHex,
                  compact: widget.compact,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class StartupArtwork extends StatelessWidget {
  const StartupArtwork({
    super.key,
    required this.config,
    required this.progress,
    this.vehicle = defaultSportVehicle,
    this.colorHex = '#FFFFFF',
    this.compact = false,
  });
  final StartupConfiguration config;
  final double progress;
  final Vehicle? vehicle;
  final String colorHex;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0), scene = config.scene;
    final showCar =
        scene == StartupScene.night || scene == StartupScene.phantom;
    final color = Color(
      0xFF000000 |
          (int.tryParse(colorHex.replaceFirst('#', ''), radix: 16) ?? 0xFFFFFF),
    );
    final reveal = Curves.easeOutCubic.transform(
      ((t - .08) / .35).clamp(0.0, 1.0),
    );
    final fade = 1 - Curves.easeIn.transform(((t - .9) / .1).clamp(0.0, 1.0));
    final logoDelay = switch (scene) {
      StartupScene.engineering => .70,
      StartupScene.track => .68,
      StartupScene.redline => .68,
      StartupScene.velocity => .62,
      StartupScene.motorsport => .40,
      _ => showCar ? .52 : .22,
    };
    final logoFade = Curves.easeOut.transform(
      ((t - logoDelay) / .18).clamp(0.0, 1.0),
    );
    final selectedBrand = config.brand == 'auto'
        ? (vehicle?.brand ?? 'dashcore')
        : config.brand;
    final name = selectedBrand.toLowerCase();
    final brand = [
      'kia',
      'hyundai',
      'honda',
    ].firstWhere((b) => name.startsWith(b), orElse: () => 'dashcore');
    final artwork = Opacity(
      opacity: fade,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _StartupPainter(scene, t, config.color)),
            if (showCar)
              Align(
                alignment: const Alignment(0, .5),
                child: FractionallySizedBox(
                  widthFactor: .50,
                  heightFactor: .68,
                  child: Opacity(
                    opacity: reveal,
                    child: RealisticVehicleBody(
                      shape: vehicleShape(vehicle),
                      color: color,
                      lighting: ((t - .45) / .20).clamp(0.0, 1.0),
                      runningLighting: ((t - .22) / .14).clamp(0.0, 1.0),
                      hoodOpen: false,
                      lowResource: compact,
                    ),
                  ),
                ),
              ),
            Align(
              alignment: showCar
                  ? const Alignment(0, -.97)
                  : const Alignment(0, -.03),
              child: Opacity(
                opacity: logoFade,
                child: FractionallySizedBox(
                  widthFactor: showCar ? .24 : .37,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: brand == 'kia'
                        ? KiaStartupMark(modern: config.kiaLogo != 'classic')
                        : brand == 'dashcore'
                        ? const _MetallicDashMark(width: 200)
                        : Text(
                            brand.toUpperCase(),
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w900,
                              fontStyle: FontStyle.italic,
                              fontSize: 64,
                              color: Color(0xFFDFE7F0),
                              letterSpacing: 5,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            if (!showCar)
              Align(
                alignment: const Alignment(0, .70),
                child: Opacity(
                  opacity: logoFade,
                  child: Text(
                    config.scene.label.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: config.color.withValues(alpha: .7),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (scene == StartupScene.hyper)
      return ClipPath(
        clipper: _AngularStartupExit(((t - .88) / .12).clamp(0.0, 1.0)),
        child: artwork,
      );
    return artwork;
  }
}

class _StartupPainter extends CustomPainter {
  const _StartupPainter(this.scene, this.t, this.color);
  final StartupScene scene;
  final double t;
  final Color color;
  double range(double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);
  double get sweep {
    final p = range(.12, .83);
    return p < .62
        ? Curves.easeInOutCubic.transform(p / .62)
        : 1 - Curves.easeInOutCubic.transform((p - .62) / .38);
  }

  void text(Canvas c, String value, Offset point, double size, Color color) {
    final p = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: size,
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(c, point - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width, h = size.height, center = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final reveal = Curves.easeOutCubic.transform(range(.04, .6));
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, .2),
          radius: .9,
          colors: [
            color.withValues(alpha: scene == StartupScene.diamond ? .08 : .14),
            Colors.black,
          ],
        ).createShader(rect),
    );
    switch (scene) {
      case StartupScene.motorsport:
        final p = Curves.easeInOutCubic.transform(range(.05, .5));
        for (var i = 0; i < 3; i++) {
          final x = -w * .4 + p * w * 1.5 + i * w * .07;
          canvas.drawLine(
            Offset(x - w * .2, h),
            Offset(x + w * .15, 0),
            paint
              ..color = [
                const Color(0xFFFF263E),
                const Color(0xFF28B7FF),
                Colors.white,
              ][i].withValues(alpha: math.sin(math.pi * p) * .8)
              ..strokeWidth = w * .023,
          );
        }
        _instrument(
          canvas,
          center.translate(0, h * .14),
          h * .34,
          paint,
          sweep,
          false,
        );
        break;
      case StartupScene.redline:
        canvas.drawLine(
          Offset(0, h * .16),
          Offset(w * range(0, .25), h * .16),
          paint
            ..color = color
            ..strokeWidth = 2,
        );
        _instrument(
          canvas,
          center.translate(0, h * .10),
          h * .39,
          paint,
          sweep,
          true,
        );
        break;
      case StartupScene.velocity:
        for (var i = 0; i < 16; i++) {
          final x = ((t * 2 + i * .093) % 1) * w, y = h * (.12 + (i % 7) * .12);
          canvas.drawLine(
            Offset(x, y),
            Offset(x + w * .08, y - h * .018),
            paint
              ..color = color.withValues(
                alpha: math.sin(math.pi * range(0, .95)) * .22,
              )
              ..strokeWidth = i % 4 == 0 ? 2 : 1,
          );
        }
        // Acceleration tunnel instead of repeating a tachometer.
        for (var side in [-1.0, 1.0]) {
          for (var i = 0; i < 9; i++) {
            final q = ((t * 2 + i / 9) % 1), depth = q * q;
            final x = w * (.5 + side * .45 * depth);
            canvas.drawLine(
              Offset(w * .5 + side * 12, h * .42),
              Offset(x, h * (.42 + .48 * depth)),
              paint
                ..color = color.withValues(alpha: .1 + depth * .4)
                ..strokeWidth = 1 + 2 * depth,
            );
          }
        }
        text(
          canvas,
          '${(sweep * 240).round()}',
          Offset(w * .5, h * .78),
          h * .09,
          Colors.white,
        );
        break;
      case StartupScene.hyper:
        for (var side in [-1.0, 1.0])
          for (var i = 0; i < 5; i++) {
            final x = center.dx + side * w * (.42 - i * .055) * reveal;
            canvas.drawPath(
              Path()
                ..moveTo(x, 0)
                ..lineTo(x - side * w * .13, h * .5)
                ..lineTo(x, h),
              paint
                ..color = color.withValues(alpha: .1 + i * .045)
                ..strokeWidth = i == 4 ? 3 : 1,
            );
          }
        for (var i = 0; i < 8; i++)
          canvas.drawRect(
            Rect.fromLTWH(w * (.25 + i * .065), h * .8, w * .035, 4),
            Paint()
              ..color = t > .3 + i * .045 ? color : const Color(0xFF18212A),
          );
        break;
      case StartupScene.diamond:
        final x = w * range(.08, .75);
        canvas.drawRect(
          Rect.fromLTWH(x - w * .16, 0, w * .32, h),
          Paint()
            ..shader = LinearGradient(
              colors: [
                Colors.transparent,
                color.withValues(alpha: .13),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(x - w * .16, 0, w * .32, h)),
        );
        for (var side in [-1.0, 1.0])
          canvas.drawLine(
            Offset(center.dx + side * w * .19, center.dy),
            Offset(center.dx + side * w * (.19 + .24 * reveal), center.dy),
            paint
              ..color = color
              ..strokeWidth = 1,
          );
        break;
      case StartupScene.engineering:
        final r = Rect.fromCenter(
          center: center.translate(0, -h * .02),
          width: w * .36,
          height: h * .43,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(14)),
          paint
            ..color = color.withValues(alpha: .45)
            ..strokeWidth = 2,
        );
        for (var i = 0; i < 4; i++) {
          final x = r.left + r.width * (.15 + i * .23);
          canvas.drawCircle(
            Offset(x, r.center.dy),
            h * .04,
            paint..color = t > .12 + i * .1 ? color : const Color(0xFF233139),
          );
          canvas.drawLine(
            Offset(x, r.top),
            Offset(x, r.bottom),
            paint..color = color.withValues(alpha: .3),
          );
        }
        for (var i = 0; i < 3; i++) {
          final icon = [
            Icons.battery_charging_full,
            Icons.settings,
            Icons.local_gas_station,
          ][i];
          final tp = TextPainter(
            text: TextSpan(
              text: String.fromCharCode(icon.codePoint),
              style: TextStyle(
                fontFamily: icon.fontFamily,
                fontSize: h * .07,
                color: t > .45 + i * .1 ? color : const Color(0xFF233139),
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(w * (.36 + i * .12), h * .78));
          tp.dispose();
        }
        break;
      case StartupScene.carbon:
        for (var i = 0; i < 16; i++) {
          final y = i * h / 15;
          canvas.drawLine(
            Offset(0, y),
            Offset(w, y - h * .12),
            paint
              ..color = const Color(0xFF0D1218)
              ..strokeWidth = 2,
          );
        }
        final x = w * range(.15, .7);
        canvas.drawLine(
          Offset(x, 0),
          Offset(x - w * .17, h),
          paint
            ..color = Colors.white.withValues(alpha: .22)
            ..strokeWidth = 2,
        );
        // Titanium panels wake left-to-right under a moving inspection light.
        for (var i = 0; i < 6; i++) {
          final rect = Rect.fromLTWH(
            w * (.19 + i * .105),
            h * .76,
            w * .085,
            h * .055,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(3)),
            Paint()
              ..shader = LinearGradient(
                colors: [
                  color.withValues(alpha: t > .15 + i * .07 ? .6 : .06),
                  const Color(0xFF11151B),
                ],
              ).createShader(rect),
          );
        }
        break;
      case StartupScene.track:
        for (var i = 0; i < 12; i++) {
          final lit = range(.03, .5) > i / 12;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * (.21 + i * .05), h * .18, w * .035, h * .025),
              const Radius.circular(3),
            ),
            Paint()
              ..color = lit
                  ? (i > 8 ? const Color(0xFFFF3344) : color)
                  : const Color(0xFF171D26),
          );
        }
        if (t > .15 && t < .65)
          text(
            canvas,
            '${(3 - range(.15, .65) * 3).ceil().clamp(1, 3)}',
            Offset(w * .5, h * .74),
            h * .16,
            Colors.white,
          );
        for (var i = 0; i < 24; i++) {
          if (i / 24 <= sweep)
            canvas.drawRect(
              Rect.fromLTWH(w * (.2 + i * .025), h * .87, w * .016, h * .025),
              Paint()..color = i > 19 ? const Color(0xFFFF3344) : color,
            );
        }
        break;
      case StartupScene.phantom:
        for (var i = 0; i < 5; i++) {
          final y = h * (.17 + i * .14);
          canvas.drawLine(
            Offset(0, y),
            Offset(w * range(.05 + i * .03, .7), y),
            paint
              ..color = color.withValues(alpha: .04 + i * .018)
              ..strokeWidth = 1,
          );
        }
        final scan = h * range(.05, .75);
        canvas.drawRect(
          Rect.fromLTWH(0, scan - h * .10, w, h * .20),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                color.withValues(alpha: .15),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(0, scan - h * .10, w, h * .20)),
        );
        for (var side in [-1.0, 1.0])
          canvas.drawPath(
            Path()
              ..moveTo(w * (.5 + side * .42), h)
              ..lineTo(w * (.5 + side * .28), h * .55)
              ..lineTo(w * (.5 + side * .42), 0),
            paint
              ..color = color.withValues(alpha: .25 * reveal)
              ..strokeWidth = 2,
          );
        break;
      case StartupScene.night:
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * .5, h * .82),
            width: w * .5,
            height: h * .12,
          ),
          Paint()
            ..shader = RadialGradient(
              colors: [
                color.withValues(alpha: .18 * reveal),
                Colors.transparent,
              ],
            ).createShader(Rect.fromLTWH(w * .25, h * .76, w * .5, h * .12)),
        );
        break;
      case StartupScene.current:
      case StartupScene.off:
        break;
    }
  }

  void _instrument(
    Canvas c,
    Offset center,
    double r,
    Paint p,
    double value,
    bool redline,
  ) {
    const start = math.pi * .75, sweep = math.pi * 1.5;
    final rect = Rect.fromCircle(center: center, radius: r);
    c.drawArc(
      rect,
      start,
      sweep,
      false,
      p
        ..color = const Color(0xFF182530)
        ..strokeWidth = 3,
    );
    c.drawArc(
      rect,
      start,
      sweep * value,
      false,
      p
        ..color = color
        ..strokeWidth = 4,
    );
    for (var i = 0; i <= 32; i++) {
      final a = start + sweep * i / 32, d = Offset(math.cos(a), math.sin(a));
      c.drawLine(
        center + d * r,
        center + d * (r - (i % 4 == 0 ? 10 : 5)),
        p
          ..color = redline && i >= 26
              ? const Color(0xFFFF293E)
              : const Color(0xFF8399AC)
          ..strokeWidth = i % 4 == 0 ? 2 : 1,
      );
    }
    final a = start + sweep * value;
    c.drawLine(
      center,
      center + Offset(math.cos(a), math.sin(a)) * r * .8,
      p
        ..color = color
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _StartupPainter old) =>
      old.t != t || old.scene != scene || old.color != color;
}

class _MetallicDashMark extends StatelessWidget {
  const _MetallicDashMark({required this.width});
  final double width;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: width * .45,
    child: CustomPaint(painter: const _DashMarkPainter()),
  );
}

class _DashMarkPainter extends CustomPainter {
  const _DashMarkPainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width, size.height);
    final d = Path()
      ..moveTo(.20, .17)
      ..lineTo(.66, .17)
      ..cubicTo(1.04, .17, .99, .90, .57, .90)
      ..lineTo(.04, .90)
      ..lineTo(.18, .65)
      ..lineTo(.56, .65)
      ..cubicTo(.73, .65, .78, .40, .59, .40)
      ..lineTo(.08, .40)
      ..close();
    canvas.drawPath(
      d,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFB9CCD8),
            Color(0xFFEDF5FB),
            Color(0xFF657C8E),
          ],
        ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
    );
    final arc = Path()
      ..moveTo(.25, .02)
      ..cubicTo(.58, -.08, 1.05, -.04, .91, .53)
      ..cubicTo(1.11, -.08, .58, -.15, .25, .02)
      ..close();
    canvas.drawPath(
      arc,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF1BE5FA), Color(0xFF097FD9)],
        ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(.03, .46)
        ..lineTo(.41, .46)
        ..lineTo(.36, .55)
        ..lineTo(0, .55)
        ..close(),
      Paint()..color = const Color(0xFF11B9F2),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DashMarkPainter old) => false;
}

class _AngularStartupExit extends CustomClipper<Path> {
  const _AngularStartupExit(this.progress);
  final double progress;
  @override
  Path getClip(Size size) {
    final edge = size.width * (1 - progress);
    return Path()
      ..moveTo(0, 0)
      ..lineTo(edge, 0)
      ..lineTo(edge + size.height * .18, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _AngularStartupExit old) =>
      old.progress != progress;
}

class KiaStartupMark extends StatelessWidget {
  const KiaStartupMark({super.key, required this.modern});
  final bool modern;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    height: 90,
    child: modern
        ? CustomPaint(painter: const _KiaModernMark())
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5ECF2), width: 4),
              borderRadius: BorderRadius.circular(100),
            ),
            child: const Center(
              child: Text(
                'KIA',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 65,
                  fontWeight: FontWeight.w800,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFFE5ECF2),
                  letterSpacing: 8,
                ),
              ),
            ),
          ),
  );
}

class _KiaModernMark extends CustomPainter {
  const _KiaModernMark();
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width, s.height);
    final path = Path()
      ..moveTo(.06, .19)
      ..lineTo(.06, .8)
      ..lineTo(.32, .19)
      ..lineTo(.32, .8)
      ..lineTo(.51, .19)
      ..lineTo(.51, .8)
      ..lineTo(.90, .19)
      ..lineTo(.90, .8);
    c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.bevel
        ..strokeCap = StrokeCap.square
        ..strokeWidth = .037
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFAFC0CE), Color(0xFFF4F7FA)],
        ).createShader(const Rect.fromLTWH(0, 0, 1, 1)),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_KiaModernMark old) => false;
}
