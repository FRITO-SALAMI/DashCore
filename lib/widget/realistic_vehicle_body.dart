import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';

class RealisticVehicleBody extends StatefulWidget {
  const RealisticVehicleBody({
    super.key,
    required this.shape,
    required this.color,
    required this.lighting,
    required this.hoodOpen,
    this.lowResource = false,
    this.runningLighting,
    this.headlightColor = const Color(0xFFDAF1FF),
    this.taillightColor = const Color(0xFFFF3028),
  });
  final Color headlightColor, taillightColor;
  final String shape;
  final Color color;
  final double lighting;
  final double? runningLighting;
  final bool hoodOpen, lowResource;
  @override
  State<RealisticVehicleBody> createState() => _RealisticVehicleBodyState();
}

class _RealisticVehicleBodyState extends State<RealisticVehicleBody> {
  static ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  int _decodeWidth = 0;
  String? _loadedShape;
  ImageStream? _stream;
  ImageInfo? _image;
  late final ImageStreamListener _listener;
  @override
  void initState() {
    super.initState();
    _listener = ImageStreamListener((image, _) {
      if (!mounted) return;
      final old = _image;
      setState(() => _image = image.clone());
      old?.dispose();
    });
    _loadProgram();
  }

  Future<void> _loadProgram() async {
    try {
      final program = _program ??= await ui.FragmentProgram.fromAsset(
        'shaders/vehicle_paint.frag',
      );
      if (mounted) setState(() => _shader = program.fragmentShader());
    } catch (error) {
      debugPrint('Vehicle paint shader unavailable: $error');
    }
  }

  void _load(int width) {
    if (!mounted || (_decodeWidth == width && _loadedShape == widget.shape))
      return;
    _decodeWidth = width;
    _loadedShape = widget.shape;
    _stream?.removeListener(_listener);
    _stream = ResizeImage(
      AssetImage('assets/vehicles/top/${widget.shape}.png'),
      width: width,
    ).resolve(createLocalImageConfiguration(context));
    _stream!.addListener(_listener);
  }

  void _decodeForDisplay(Size bounds, double pixelRatio) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached) return;
      final transform = box.getTransformTo(null).storage;
      final scale = math.sqrt(
        transform[0] * transform[0] + transform[1] * transform[1],
      );
      // FittedBox and editor zoom alter the real on-screen size. Decoding only
      // from local constraints caused blurred large cars and jagged thumbnails.
      final physical =
          math.min(bounds.width * .94, bounds.height * .43) *
          scale *
          pixelRatio;
      final width = ((physical * 1.15 / 64).ceil() * 64).clamp(64, 887);
      _load(width);
    });
  }

  @override
  void didUpdateWidget(covariant RealisticVehicleBody old) {
    super.didUpdateWidget(old);
    if (old.shape != widget.shape || old.lowResource != widget.lowResource)
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _load(_decodeWidth == 0 ? 512 : _decodeWidth),
      );
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _image?.dispose();
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      _decodeForDisplay(bounds.biggest, MediaQuery.devicePixelRatioOf(context));
      return CustomPaint(
        child: const SizedBox.expand(),
        painter: _VehicleArtwork(
          _image?.image,
          _shader,
          widget.color,
          widget.lighting,
          widget.hoodOpen,
          widget.shape,
          widget.runningLighting,
          widget.headlightColor,
          widget.taillightColor,
        ),
      );
    },
  );
}

class _VehicleArtwork extends CustomPainter {
  const _VehicleArtwork(
    this.image,
    this.shader,
    this.color,
    this.lighting,
    this.hoodOpen,
    this.shape,
    this.runningLighting,
    this.headlightColor,
    this.taillightColor,
  );
  final Color headlightColor, taillightColor;
  final ui.Image? image;
  final ui.FragmentShader? shader;
  final Color color;
  final double lighting;
  final bool hoodOpen;
  final String shape;
  final double? runningLighting;
  @override
  void paint(Canvas canvas, Size size) {
    final source = image;
    if (source == null || size.isEmpty) return;
    final fitted = applyBoxFit(
      BoxFit.contain,
      Size(source.width.toDouble(), source.height.toDouble()),
      Size(size.width * .94, size.height * .86),
    );
    final rect = Alignment.center
        .inscribe(fitted.destination, Offset.zero & size)
        .translate(0, size.height * .025);
    canvas.save();
    canvas.translate(rect.left, rect.top);
    final w = rect.width, h = rect.height;
    final effect = shader;
    if (effect != null) {
      effect
        ..setFloat(0, w)
        ..setFloat(1, h)
        ..setFloat(2, color.r)
        ..setFloat(3, color.g)
        ..setFloat(4, color.b)
        ..setFloat(5, lighting)
        ..setFloat(6, headlightColor.r)
        ..setFloat(7, headlightColor.g)
        ..setFloat(8, headlightColor.b)
        ..setFloat(9, taillightColor.r)
        ..setFloat(10, taillightColor.g)
        ..setFloat(11, taillightColor.b)
        ..setImageSampler(0, source, filterQuality:ui.FilterQuality.high);
      canvas.drawRect(
        Rect.fromLTRB(-w * .2, -h * .32, w * 1.2, h * 1.12),
        Paint()..shader = effect,
      );
    } else {
      canvas.drawImageRect(
        source,
        Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
        Rect.fromLTWH(0, 0, w, h),
        Paint()..filterQuality = FilterQuality.high,
      );
    }
    if (hoodOpen) _engine(canvas, w, h);
    final lampIntensity = runningLighting ?? lighting;
    if (lampIntensity > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      for (final side in [-1.0, 1.0]) {
        final head = Path()
          ..moveTo(w * (.5 + side * .24), h * .082)
          ..quadraticBezierTo(
            w * (.5 + side * .31),
            h * .105,
            w * (.5 + side * .34),
            h * .15,
          );
        paint
          ..color = headlightColor.withValues(alpha: .12 * lampIntensity)
          ..strokeWidth = w * .045;
        canvas.drawPath(head, paint);
        canvas.drawPath(
          head,
          paint
            ..color = headlightColor.withValues(alpha: .92 * lampIntensity)
            ..strokeWidth = w * .006,
        );
        final tail = Path()
          ..moveTo(w * (.5 + side * .14), h * .88)
          ..quadraticBezierTo(
            w * (.5 + side * .27),
            h * .875,
            w * (.5 + side * .32),
            h * .848,
          );
        canvas.drawPath(
          tail,
          paint
            ..color = taillightColor.withValues(alpha: .16 * lampIntensity)
            ..strokeWidth = w * .04,
        );
        canvas.drawPath(
          tail,
          paint
            ..color = taillightColor.withValues(alpha: .94 * lampIntensity)
            ..strokeWidth = w * .009,
        );
      }
    }
    canvas.restore();
  }

  void _engine(Canvas canvas, double w, double h) {
    final bay = Path()
      ..moveTo(w * .28, h * .13)
      ..quadraticBezierTo(w * .5, h * .10, w * .72, h * .13)
      ..lineTo(w * .76, h * .245)
      ..quadraticBezierTo(w * .5, h * .225, w * .24, h * .245)
      ..close();
    final bounds = Rect.fromLTRB(w * .24, h * .12, w * .76, h * .245);
    canvas.drawPath(
      bay,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF04090F), Color(0xFF20303A), Color(0xFF080C13)],
        ).createShader(bounds),
    );
    canvas.drawPath(
      bay,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * .006
        ..color = const Color(0xFF8796A2),
    );
    final block = Rect.fromCenter(
      center: Offset(w * .5, h * .18),
      width: w * .24,
      height: h * .075,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(block, Radius.circular(w * .02)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF71818B), Color(0xFF283A47), Color(0xFF4D5F6B)],
        ).createShader(block),
    );
    final paint = Paint()
      ..color = const Color(0xFF99A9B0)
      ..strokeWidth = w * .004;
    for (var i = 0; i < 5; i++)
      canvas.drawLine(
        Offset(block.left + w * .03, block.top + h * (.012 + i * .01)),
        Offset(block.right - w * .03, block.top + h * (.012 + i * .01)),
        paint,
      );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * .27, h * .145, w * .09, h * .046),
        Radius.circular(w * .008),
      ),
      Paint()..color = const Color(0xFF121D29),
    );
    canvas.drawCircle(
      Offset(w * .29, h * .151),
      w * .009,
      Paint()..color = const Color(0xFFDC5249),
    );
    canvas.drawCircle(
      Offset(w * .69, h * .151),
      w * .013,
      Paint()..color = const Color(0xFFECB85E),
    );
  }

  @override
  bool shouldRepaint(covariant _VehicleArtwork old) =>
      old.headlightColor != headlightColor ||
      old.taillightColor != taillightColor ||
      old.image != image ||
      old.shader != shader ||
      old.color != color ||
      old.lighting != lighting ||
      old.hoodOpen != hoodOpen ||
      old.shape != shape ||
      old.runningLighting != runningLighting;
}
