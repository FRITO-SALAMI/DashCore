import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../models/obd_data.dart';
import '../../providers/dash_settings_provider.dart';
import '../dashboard_brand_mark.dart';
import '../music_hub.dart';
import '../display_units.dart';

class PremiumDashboard extends StatefulWidget {
  const PremiumDashboard({
    super.key,
    required this.data,
    required this.fuelLevel,
  });
  final ObdData data;
  final double fuelLevel;
  @override
  State<PremiumDashboard> createState() => _PremiumDashboardState();
}

class _PremiumDashboardState extends State<PremiumDashboard> {
  bool _fullscreen = false;
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DashSettingsProvider>(),
        accent = settings.accentColor;
    return ColoredBox(
      color: const Color(0xFF040B12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_fullscreen)
              Expanded(
                flex: 3,
                child: LayoutBuilder(
                  builder: (context, bounds) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: bounds.maxHeight),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 18),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const DashboardBrandMark(width: 100),
                            const SizedBox(height: 24),
                            Text(
                              '${widget.data.speed}',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 72,
                                height: 1,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            SpeedUnitLabel(
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 18,
                              runSpacing: 8,
                              children: [
                                _reading(
                                  Icons.thermostat_outlined,
                                  '${settings.convertTemp(widget.data.engineTemp).round()} ${settings.tempUnit == TemperatureUnit.celsius ? '°C' : '°F'}',
                                  accent,
                                ),
                                _reading(
                                  Icons.bolt_outlined,
                                  '${widget.data.voltage.toStringAsFixed(1)} V',
                                  accent,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const MusicHub(compact: true),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: () => _pick(settings),
                              icon: const Icon(Icons.video_library_outlined),
                              label: const Text('Elegir video local'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              key: const ValueKey('native-video-panel'),
              flex: 7,
              child: RepaintBoundary(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: LocalRoadVideo(
                    path: settings.selectedVideoPath,
                    onFullscreen: () =>
                        setState(() => _fullscreen = !_fullscreen),
                    fullscreen: _fullscreen,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reading(IconData icon, String value, Color color) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: color, size: 18),
      const SizedBox(width: 5),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
    ],
  );
  Future<void> _pick(DashSettingsProvider settings) async {
    try {
      final files = await FilePicker.platform.pickFiles(
        type: FileType.video,
        withData: false,
      );
      final path = files?.files.single.path;
      if (path != null && mounted) settings.setVideoStyleSource(path);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir ese video.')),
        );
    }
  }
}

class Mp4Dashboard extends StatelessWidget {
  const Mp4Dashboard({super.key, required this.data, required this.fuelLevel});
  final ObdData data;
  final double fuelLevel;
  @override
  Widget build(BuildContext context) =>
      PremiumDashboard(data: data, fuelLevel: fuelLevel);
}

/// A single decoder, only while this dashboard is visible and the app is resumed.
class LocalRoadVideo extends StatefulWidget {
  const LocalRoadVideo({
    super.key,
    this.path,
    this.onFullscreen,
    this.fullscreen = false,
  });
  final String? path;
  final VoidCallback? onFullscreen;
  final bool fullscreen;
  @override
  State<LocalRoadVideo> createState() => _LocalRoadVideoState();
}

class _LocalRoadVideoState extends State<LocalRoadVideo>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  int _generation = 0;
  Future<void> _work = Future.value();
  bool _visible = false, _ready = false, _paused = false, _loop = true;
  String? _error;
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
  void didUpdateWidget(covariant LocalRoadVideo old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) {
      _release();
      _error = null;
      _paused = false;
    }
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (mounted) setState(_sync);
  }

  void _sync() {
    final settings = context.read<DashSettingsProvider?>();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final active =
        TickerMode.of(context) &&
        (ModalRoute.isCurrentOf(context) ?? true) &&
        (settings?.isAppActive ?? true) &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    _visible = active;
    if (!active) {
      _release();
      return;
    }
    if (_controller != null || _error != null) return;
    final generation = ++_generation;
    _work = _work.then((_) => _load(generation));
  }

  void _release() {
    ++_generation;
    final old = _controller;
    _controller = null;
    _ready = false;
    if (old != null) _work = _work.then((_) => _close(old));
  }

  Future<void> _close(VideoPlayerController controller) async {
    try {
      await controller.dispose();
    } catch (_) {
      /* A detached surface may already be released by Android. */
    }
  }

  bool _current(int generation) =>
      mounted && _visible && generation == _generation;
  Future<void> _load(int generation) async {
    if (!_current(generation)) return;
    final path = widget.path;
    final controller = path == null || path.isEmpty
        ? VideoPlayerController.asset(
            'assets/videos/road_loop.mp4',
            videoPlayerOptions: VideoPlayerOptions(
              mixWithOthers: true,
              allowBackgroundPlayback: false,
            ),
          )
        : VideoPlayerController.file(
            File(path),
            videoPlayerOptions: VideoPlayerOptions(
              mixWithOthers: true,
              allowBackgroundPlayback: false,
            ),
          );
    _controller = controller;
    try {
      await controller.initialize().timeout(const Duration(seconds: 12));
      if (!_current(generation) || !identical(_controller, controller)) return;
      await controller.setVolume(0);
      await controller.setLooping(_loop);
      if (!_current(generation) || !identical(_controller, controller)) return;
      if (!_paused) await controller.play();
      if (_current(generation)) setState(() => _ready = true);
    } catch (_) {
      if (_current(generation)) {
        _controller = null;
        await _close(controller);
        if (_current(generation))
          setState(() => _error = 'No se pudo reproducir el video.');
      }
    }
  }

  void _retry() {
    _release();
    setState(() => _error = null);
    _sync();
  }

  Future<void> _toggle() async {
    final controller = _controller;
    if (controller == null || !_ready) return;
    final paused = controller.value.isPlaying;
    setState(() => _paused = paused);
    try {
      if (paused) {
        await controller.pause();
      } else {
        if (controller.value.position >= controller.value.duration)
          await controller.seekTo(Duration.zero);
        await controller.play();
      }
    } catch (_) {
      if (mounted && identical(_controller, controller))
        setState(() => _error = 'No se pudo continuar el video.');
    }
  }

  Future<void> _seek(
    VideoPlayerController controller,
    Duration position,
  ) async {
    try {
      await controller.seekTo(position);
    } catch (_) {
      /* Ignore a seek completed after leaving the dashboard. */
    }
  }

  Future<void> _toggleLoop(VideoPlayerController controller) async {
    setState(() => _loop = !_loop);
    try {
      await controller.setLooping(_loop);
    } catch (_) {
      if (mounted && identical(_controller, controller))
        setState(() => _error = 'No se pudo cambiar el bucle.');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _visible = false;
    _release();
    super.dispose();
  }

  String _time(Duration value) =>
      '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';
  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF168BB7)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!_ready || controller == null)
            Image.asset('assets/videos/road_poster.jpg', fit: BoxFit.cover),
          if (_ready && controller != null)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox.fromSize(
                size: controller.value.size,
                child: VideoPlayer(controller),
              ),
            ),
          if (_error != null) _failure(_error!),
          if (_visible && !_ready && _error == null)
            const Center(child: CircularProgressIndicator()),
          if (_ready && controller != null)
            ValueListenableBuilder<VideoPlayerValue>(
              valueListenable: controller,
              builder: (context, value, _) => value.hasError
                  ? _failure('No se pudo continuar el video.')
                  : _controls(controller, value),
            ),
          const Positioned(
            left: 14,
            top: 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0xC0061019),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Text(
                  'VIDEO LOCAL',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _failure(String message) => Center(
    child: Card(
      color: const Color(0xEE08131D),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _controls(VideoPlayerController controller, VideoPlayerValue value) {
    final maximum = value.duration.inMilliseconds.toDouble().clamp(
      1.0,
      double.infinity,
    );
    return Stack(
      children: [
        if (!value.isPlaying)
          Center(
            child: IconButton.filledTonal(
              iconSize: 46,
              tooltip: 'Reproducir video',
              onPressed: _toggle,
              icon: const Icon(Icons.play_arrow_rounded),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xF5081019)],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 20, 8, 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: value.isPlaying
                        ? 'Pausar video'
                        : 'Reproducir video',
                    onPressed: _toggle,
                    icon: Icon(
                      value.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                  Text(
                    _time(value.position),
                    style: const TextStyle(fontSize: 12),
                  ),
                  Expanded(
                    child: Slider(
                      min: 0,
                      max: maximum,
                      value: value.position.inMilliseconds.toDouble().clamp(
                        0.0,
                        maximum,
                      ),
                      onChanged: (v) =>
                          _seek(controller, Duration(milliseconds: v.round())),
                    ),
                  ),
                  Text(
                    _time(value.duration),
                    style: const TextStyle(fontSize: 12),
                  ),
                  IconButton(
                    tooltip: _loop ? 'Desactivar bucle' : 'Activar bucle',
                    isSelected: _loop,
                    onPressed: () {
                      _toggleLoop(controller);
                    },
                    icon: const Icon(Icons.repeat),
                  ),
                  IconButton(
                    tooltip: widget.fullscreen
                        ? 'Salir de pantalla completa'
                        : 'Pantalla completa',
                    onPressed: widget.onFullscreen,
                    icon: Icon(
                      widget.fullscreen
                          ? Icons.fullscreen_exit
                          : Icons.fullscreen,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
