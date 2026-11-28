import 'dart:io';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/dash_settings_provider.dart';

/// One background per dashboard. Inner legacy faces cannot cover or duplicate it.
class DashboardCanvas extends StatelessWidget {
  const DashboardCanvas({super.key, required this.color, required this.child});
  final Color color;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DashSettingsProvider?>();
    return ColoredBox(
      color: color,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DashboardBackground(
            backgroundImage: settings?.backgroundImage,
            isAssetBackground: settings?.backgroundImage == null
                ? true
                : settings!.isAssetBackground,
            opacity: .38,
          ),
          _BackgroundOwner(
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                fontFamily: 'Inter',
                decoration: TextDecoration.none,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundOwner extends InheritedWidget {
  const _BackgroundOwner({required super.child});
  @override
  bool updateShouldNotify(_BackgroundOwner oldWidget) => false;
}

class DashboardBackground extends StatelessWidget {
  final String? backgroundImage;
  final bool isAssetBackground;
  final double opacity;

  const DashboardBackground({
    super.key,
    required this.backgroundImage,
    this.isAssetBackground = true,
    this.opacity = 0.15,
  });

  @override
  Widget build(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<_BackgroundOwner>() != null)
      return const SizedBox.shrink();
    final image = backgroundImage;

    if (image == null || image.isEmpty || image == 'COLOR_BLACK') {
      return const SizedBox.shrink();
    }

    if (image == 'CARBON_LOCAL' ||
        RegExp(
          r'carbon|car1\.png|defaultpreview',
          caseSensitive: false,
        ).hasMatch(image)) {
      return Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -.55),
              radius: 1.15,
              colors: [
                const Color(
                  0xFF466078,
                ).withValues(alpha: opacity.clamp(0.0, .28)),
                Colors.transparent,
              ],
            ),
          ),
        ),
      );
    }

    if (image == 'STARS_LOCAL') {
      return Positioned.fill(
        child: Opacity(
          opacity: opacity.clamp(0.65, 1.0),
          child: RepaintBoundary(child: const _StarField()),
        ),
      );
    }

    if (image == 'DARK_TENUE') {
      return Positioned.fill(
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: [Color(0xCC000000), Color(0xFF000000)],
              radius: 1.5,
            ),
          ),
        ),
      );
    }

    // MP4 is intentionally restricted to the DashCore Video style. Decoding
    // it behind 3D/animated dashboards exhausts GPU memory on 32-bit devices.
    if (_isVideo(image)) return const SizedBox.shrink();

    return Positioned.fill(
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: _buildImage(context, image),
      ),
    );
  }

  bool _isVideo(String path) {
    final value = path.toLowerCase();
    return value.endsWith('.mp4') ||
        value.endsWith('.webm') ||
        value.endsWith('.mov');
  }

  Widget _buildImage(BuildContext context, String image) {
    final lowResource = context.select<DashSettingsProvider?, bool>(
      (settings) => settings?.isLowResourceDevice ?? false,
    );
    final reduceMotion =
        context.select<DashSettingsProvider?, bool>(
          (settings) => settings?.reduceMotion ?? false,
        ) ||
        MediaQuery.disableAnimationsOf(context);
    final uri = Uri.tryParse(image);
    final ImageProvider source = isAssetBackground
        ? AssetImage(image)
        : uri?.scheme == 'http' || uri?.scheme == 'https'
        ? NetworkImage(image)
        : FileImage(uri?.scheme == 'file' ? File.fromUri(uri!) : File(image));
    return TickerMode(
      enabled: !reduceMotion,
      child: Image(
        image: ResizeImage(
          source,
          width: lowResource ? 960 : 1440,
          height: lowResource ? 540 : 900,
          policy: ResizeImagePolicy.fit,
        ),
        fit: BoxFit.cover,
        filterQuality: FilterQuality.low,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _LocalStars extends CustomPainter {
  const _LocalStars();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    canvas.drawRect(
      Offset.zero & size,
      paint
        ..shader = const RadialGradient(
          center: Alignment(-.4, .1),
          radius: .95,
          colors: [Color(0xFF142C43), Color(0xFF111728), Color(0xFF02050B)],
          stops: [0, .4, 1],
        ).createShader(Offset.zero & size),
    );
    paint.shader = null;
    final random = math.Random(7341);
    // A faint dust band with uneven density, then sharp foreground stars.
    for (var i = 0; i < 540; i++) {
      final x = random.nextDouble(),
          spread =
              (random.nextDouble() +
                  random.nextDouble() +
                  random.nextDouble() -
                  1.5) *
              .19;
      final y = .70 - x * .48 + spread;
      paint.color = const Color(
        0xFF9FB7D6,
      ).withValues(alpha: .025 + random.nextDouble() * .09);
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        .3 + random.nextDouble() * .5,
        paint,
      );
    }
    for (var i = 0; i < 230; i++) {
      paint.color =
          (i % 12 == 0 ? const Color(0xFFEFD7B5) : const Color(0xFFCFDEF1))
              .withValues(alpha: .14 + i % 9 * .07);
      canvas.drawCircle(
        Offset((i * .618034 % 1) * size.width, (i * .414214 % 1) * size.height),
        i % 23 == 0 ? 1.3 : .4 + (i % 3) * .18,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LocalStars oldDelegate) => false;
}

class _StarField extends StatefulWidget {
  const _StarField();
  @override
  State<_StarField> createState() => _StarFieldState();
}

class _StarFieldState extends State<_StarField> with WidgetsBindingObserver {
  Timer? timer;
  final phase = ValueNotifier<double>(-1);
  final watch = Stopwatch();
  bool foreground = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    final settings = context.read<DashSettingsProvider?>();
    final active =
        foreground &&
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context) &&
        settings?.reduceMotion != true;
    if (!active) {
      timer?.cancel();
      timer = null;
      watch.stop();
      phase.value = -1;
      return;
    }
    if (timer != null) return;
    watch.start();
    timer = Timer.periodic(
      Duration(milliseconds: settings?.isLowResourceDevice == true ? 125 : 83),
      (_) {
        final seconds = watch.elapsedMilliseconds / 1000;
        final local = seconds % 17;
        // The expensive star layer stays cached. Only the occasional trail moves.
        final next = local < 1.25 ? seconds : -1.0;
        if (phase.value != next) phase.value = next;
      },
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    watch.stop();
    phase.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<DashSettingsProvider?>();
    _sync();
    return Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: CustomPaint(painter: _LocalStars())),
        RepaintBoundary(child: CustomPaint(painter: _Meteor(phase))),
      ],
    );
  }
}

class _Meteor extends CustomPainter {
  _Meteor(this.phase) : super(repaint: phase);
  final ValueNotifier<double> phase;
  @override
  void paint(Canvas canvas, Size size) {
    final time = phase.value;
    if (time < 0) return;
    final cycle = (time / 17).floor(), t = (time % 17) / 1.25;
    final start = Offset(
      size.width * (.1 + (cycle * .239 % .45)),
      size.height * (.06 + (cycle * .137 % .22)),
    );
    final direction = Offset(size.width * .25, size.height * .22);
    final head = start + direction * t, tail = head - direction * .22;
    final opacity = math.sin(t * math.pi).clamp(0.0, 1.0);
    final paint = Paint()
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..shader = LinearGradient(
        colors: [
          Colors.transparent,
          Color(0xFFCEE8FF).withValues(alpha: opacity),
        ],
      ).createShader(Rect.fromPoints(tail, head));
    canvas.drawLine(tail, head, paint);
    canvas.drawCircle(
      head,
      1,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(_Meteor oldDelegate) => oldDelegate.phase != phase;
}
