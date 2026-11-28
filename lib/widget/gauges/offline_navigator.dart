import 'dart:async';
import 'package:flutter/services.dart';
import '../../services/offline_map_packs.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../services/offline_navigation.dart';

class OfflineNavigator extends StatefulWidget {
  const OfflineNavigator({
    super.key,
    required this.position,
    required this.onGps,
    required this.enabled,
    this.sourceError,
    this.positionFresh = true,
    this.accent = const Color(0xFF28D9FF),
  });
  final Color accent;
  final Position? position;
  final VoidCallback onGps;
  final bool enabled;
  final String? sourceError;
  final bool positionFresh;
  @override
  State<OfflineNavigator> createState() => _OfflineNavigatorState();
}

class _OfflineNavigatorState extends State<OfflineNavigator> {
  OfflineMapData? _map;
  String? _error;
  List<dynamic>? _target;
  List<List<double>> _route = [];
  bool _routing = false;
  bool _headingUp = true;
  double _span = 1700, _scaleStart = 1700;
  List<double> _remaining = [];
  double _bearing = 0;
  double _manualBearing = 0, _rotationStart = 0;
  int _generation = 0;
  int _progress = 0;
  DateTime _lastRoute = DateTime(2000);
  final _search = TextEditingController();
  @override
  void initState() {
    super.initState();
    final p = widget.position;
    if (p != null && p.heading.isFinite && p.heading >= 0)
      _bearing = p.heading * math.pi / 180;
    OfflineMapPacks.instance.addListener(_packChanged);
    _loadMap();
  }

  int _viewportGeneration = 0;
  String _viewportKey = '';
  void _packChanged() {
    if (_map?.databasePath != OfflineMapPacks.instance.activePath) _loadMap();
  }

  Future<void> _loadMap() async {
    final ticket = ++_generation;
    _viewportGeneration++;
    if (_map?.databasePath != null)
      await OfflineMapPacks.channel.invokeMethod<void>('cancel');
    try {
      final p = widget.position;
      final map = await OfflineMapData.load(
        latitude: p?.latitude,
        longitude: p?.longitude,
        span: _span,
      );
      if (mounted && ticket == _generation)
        setState(() {
          _map = map;
          _route = [];
          _target = null;
          _remaining = [];
          _routing = false;
          _error = null;
          _progress = 0;
          _viewportKey = '';
        });
    } catch (_) {
      if (mounted && ticket == _generation)
        setState(
          () => _error =
              'No se pudo abrir el mapa local. Selecciona Santo Domingo en Tienda: Mapas.',
        );
    }
  }

  Future<void> _refreshViewport() async {
    final map = _map, p = widget.position;
    if (map == null || map.databasePath == null) return;
    final lat = p?.latitude ?? (map.center[0] as num).toDouble(),
        lon = p?.longitude ?? (map.center[1] as num).toDouble();
    final key =
        '${(lat * 500).floor()}:${(lon * 500).floor()}:${(_span / 200).round()}';
    if (key == _viewportKey) return;
    _viewportKey = key;
    final ticket = ++_viewportGeneration;
    try {
      final next = await map.viewport(lat, lon, _span);
      if (mounted &&
          ticket == _viewportGeneration &&
          _map?.databasePath == map.databasePath)
        setState(() => _map = next);
    } catch (_) {
      if (mounted && ticket == _viewportGeneration) _viewportKey = '';
    }
  }

  @override
  void didUpdateWidget(covariant OfflineNavigator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _refreshViewport();
    final p = widget.position;
    if (p != null && p.heading.isFinite && p.heading >= 0 && p.speed > .5)
      _bearing = p.heading * math.pi / 180;
    if (p != null && p != oldWidget.position && _route.isNotEmpty) {
      var distance = double.infinity;
      var next = _progress;
      for (
        var i = _progress;
        i < math.min(_route.length, _progress + 150);
        i++
      ) {
        final point = _route[i];
        final end = _route[math.min(i + 1, _route.length - 1)];
        final x = (end[1] - point[1]) * 105600,
            y = (end[0] - point[0]) * 111320;
        final px = (p.longitude - point[1]) * 105600,
            py = (p.latitude - point[0]) * 111320;
        final length = x * x + y * y;
        final t = length == 0
            ? 0.0
            : ((px * x + py * y) / length).clamp(0.0, 1.0);
        final d = math.sqrt(math.pow(px - t * x, 2) + math.pow(py - t * y, 2));
        if (d < distance) {
          distance = d;
          next = i;
        }
      }
      _progress = next;
      if (distance > 90 &&
          !_routing &&
          DateTime.now().difference(_lastRoute).inSeconds > 10)
        _navigate();
    }
  }

  @override
  void dispose() {
    _generation++;
    _viewportGeneration++;
    OfflineMapPacks.instance.removeListener(_packChanged);
    unawaited(
      OfflineMapPacks.channel.invokeMethod<void>('cancel').catchError((_) {}),
    );
    unawaited(
      OfflineMapPacks.channel.invokeMethod<void>('close').catchError((_) {}),
    );
    _search.dispose();
    super.dispose();
  }

  Future<void> _navigate() async {
    final p = widget.position, map = _map, target = _target;
    if (p == null || map == null || target == null || !widget.positionFresh)
      return;
    if (!map.contains(p.latitude, p.longitude)) {
      setState(() {
        _error =
            'Tu posición está fuera del mapa descargado. Añade más zonas en Tienda: Mapas.';
        _route = [];
        _remaining = [];
        _progress = 0;
      });
      return;
    }
    final generation = ++_generation;
    setState(() {
      _routing = true;
      _error = null;
    });
    _lastRoute = DateTime.now();
    try {
      final route = await map.plan(p.latitude, p.longitude, target);
      if (!mounted || generation != _generation) return;
      setState(() {
        _route = route;
        _remaining = List<double>.filled(route.length, 0);
        for (var i = route.length - 2; i >= 0; i--) {
          final a = route[i], b = route[i + 1];
          _remaining[i] =
              _remaining[i + 1] + localMeters(a[0], a[1], b[0], b[1]);
        }
        _progress = 0;
        _error = route.isEmpty
            ? 'No hay una ruta conectada a esa dirección en el mapa local.'
            : null;
      });
    } catch (_) {
      if (mounted && generation == _generation)
        setState(() => _error = 'No se pudo calcular esta ruta.');
    } finally {
      if (mounted && generation == _generation)
        setState(() => _routing = false);
    }
  }

  Future<void> _destination() async {
    final map = _map;
    if (map == null) return;
    final choice = await showModalBottomSheet<List<dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MapSearch(map: map),
    );
    if (!mounted || choice == null) return;
    setState(() {
      _target = choice;
      _route = [];
      _progress = 0;
    });
    if (widget.position == null || !widget.positionFresh) {
      widget.onGps();
      setState(() => _error = 'Esperando posición GPS para calcular la ruta.');
    } else
      await _navigate();
  }

  String _guidance() {
    if (_route.isEmpty)
      return _target?[0] ??
          '${_map?.regionName ?? 'Santo Domingo'} · mapa local';
    final p = widget.position;
    final last = _route.last;
    if (p != null &&
        localMeters(p.latitude, p.longitude, last[0], last[1]) < 30)
      return 'Has llegado al destino';
    var instruction = 'Continúa por la ruta';
    var ahead = 0.0;
    for (var i = _progress + 1; i < _route.length - 1; i++) {
      final a = _route[i - 1], b = _route[i], c = _route[i + 1];
      ahead += localMeters(a[0], a[1], b[0], b[1]);
      final first = math.atan2((b[1] - a[1]) * 105600, (b[0] - a[0]) * 111320);
      final second = math.atan2((c[1] - b[1]) * 105600, (c[0] - b[0]) * 111320);
      var delta = second - first;
      while (delta > math.pi) delta -= 2 * math.pi;
      while (delta < -math.pi) delta += 2 * math.pi;
      if (delta.abs() > .65 && ahead > 12) {
        instruction =
            'En ${ahead.round()} m, gira a la ${delta > 0 ? 'derecha' : 'izquierda'}';
        break;
      }
      if (ahead > 500) break;
    }
    return instruction;
  }

  double _distanceRemaining() {
    if (_route.isEmpty || _remaining.isEmpty || _map == null) return 0;
    final next = math.min(_progress + 1, _route.length - 1);
    final node = _route[next], p = widget.position;
    return _remaining[next] +
        (p == null
            ? 0
            : localMeters(p.latitude, p.longitude, node[0], node[1]));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.position, map = _map;
    if (p != null &&
        widget.positionFresh &&
        _target != null &&
        _route.isEmpty &&
        !_routing &&
        _error == 'Esperando posición GPS para calcular la ruta.') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _navigate();
      });
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xFF09151F)),
        if (map != null)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (_) {
              _rotationStart = _headingUp ? _bearing : _manualBearing;
              _scaleStart = _span;
            },
            onScaleUpdate: (details) {
              if (details.pointerCount < 2) return;
              setState(() {
                if (details.rotation.abs() > .04) {
                  _headingUp = false;
                  _manualBearing = _rotationStart - details.rotation;
                }
                _span = (_scaleStart / details.scale).clamp(500.0, 6000.0);
                _refreshViewport();
              });
            },
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _OfflineStreets(
                  map,
                  p,
                  _route,
                  _progress,
                  _headingUp ? _bearing : _manualBearing,
                  _span,
                  widget.accent,
                ),
              ),
            ),
          ),
        Positioned(
          top: 8,
          left: 8,
          right: 8,
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: map == null ? null : _destination,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xE604101A),
                    foregroundColor: widget.accent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: widget.accent.withValues(alpha: .35),
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar dirección'),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xE604101A),
                  foregroundColor: widget.accent,
                ),
                tooltip: (_headingUp || _manualBearing != 0)
                    ? 'Fijar norte arriba'
                    : 'Orientar mapa según el rumbo GPS',
                onPressed: () => setState(() {
                  if (_manualBearing != 0) {
                    _manualBearing = 0;
                    _headingUp = false;
                  } else {
                    _headingUp = !_headingUp;
                  }
                }),
                icon: Transform.rotate(
                  angle: -(_headingUp ? _bearing : _manualBearing),
                  child: Text(
                    'N',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _headingUp ? widget.accent : Colors.white70,
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xE604101A),
                  foregroundColor: widget.accent,
                ),
                tooltip: 'GPS del equipo',
                onPressed: () {
                  setState(() {
                    _headingUp = true;
                    _manualBearing = 0;
                  });
                  widget.onGps();
                },
                icon: const Icon(Icons.my_location),
              ),
            ],
          ),
        ),
        if (map == null && _error == null)
          const Center(child: CircularProgressIndicator()),
        if (_route.isNotEmpty && _remaining.isNotEmpty && widget.positionFresh)
          Positioned(
            right: 10,
            top: 72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xED081019),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(_distanceRemaining() / 1000).toStringAsFixed(1)} km',
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'hasta tu destino',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          bottom: 24,
          left: 8,
          right: 8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xED081019),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  if (_routing)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  Expanded(
                    child: Text(
                      _routing
                          ? 'Calculando ruta local…'
                          : widget.sourceError ??
                                _error ??
                                (p != null &&
                                        map != null &&
                                        !map.contains(p.latitude, p.longitude)
                                    ? 'Fuera del mapa descargado descargado. Añade más zonas en Tienda: Mapas.'
                                    : _guidance()),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_target != null)
                    IconButton(
                      tooltip: 'Terminar ruta',
                      onPressed: () {
                        _generation++;
                        setState(() {
                          _route = [];
                          _target = null;
                          _routing = false;
                          _error = null;
                        });
                      },
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),
            ),
          ),
        ),
        const Positioned(
          bottom: 4,
          right: 8,
          child: Text(
            '© OpenStreetMap contributors · ODbL',
            style: TextStyle(fontSize: 10, color: Colors.white70),
          ),
        ),
      ],
    );
  }
}

class _OfflineStreets extends CustomPainter {
  _OfflineStreets(
    this.map,
    this.position,
    this.route,
    this.progress,
    this.bearing,
    this.span,
    this.accent,
  );
  final double bearing, span;
  final Color accent;
  final OfflineMapData map;
  final Position? position;
  final List<List<double>> route;
  final int progress;
  @override
  void paint(Canvas canvas, Size size) {
    final lat = position?.latitude ?? (map.center[0] as num).toDouble(),
        lon = position?.longitude ?? (map.center[1] as num).toDouble();
    final camera = NavigationCamera(
      size: size,
      latitude: lat,
      longitude: lon,
      bearing: bearing,
      span: span,
    );
    final scale = camera.scale;
    Offset project(dynamic p) => camera.project(p[0], p[1]);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final visible = (Offset.zero & size).inflate(35);
    final labels = <String>{};
    final pendingLabels = <(String, Offset)>[];
    final extent = size.longestSide + 60;
    final halfLat = extent / scale / 111320, halfLon = extent / scale / 105600;
    var count = 0;
    for (final roadIndex in map.visibleRoads(
      lat - halfLat,
      lon - halfLon,
      lat + halfLat,
      lon + halfLon,
    )) {
      final road = map.roads[roadIndex];
      final bounds = map.raw['roadBounds'][roadIndex];

      if (bounds[2] < lat - halfLat ||
          bounds[0] > lat + halfLat ||
          bounds[3] < lon - halfLon ||
          bounds[1] > lon + halfLon)
        continue;
      final ids = road[0] as List;
      final path = Path();
      var seen = false;
      for (var i = 0; i < ids.length; i++) {
        final point = project(map.nodes[ids[i]]);
        if (i == 0)
          path.moveTo(point.dx, point.dy);
        else
          path.lineTo(point.dx, point.dy);
        if (visible.contains(point)) seen = true;
      }
      if (!seen && !path.getBounds().overlaps(visible)) continue;
      final major = [
        'motorway',
        'trunk',
        'primary',
        'secondary',
        'tertiary',
      ].contains(road[2]);
      canvas.drawPath(
        path,
        paint
          ..color = const Color(0xFF0A1B27)
          ..strokeWidth = (major ? 9 : 4),
      );
      canvas.drawPath(
        path,
        paint
          ..color = major ? const Color(0xFF386074) : const Color(0xFF223746)
          ..strokeWidth = major ? 5 : 2.3,
      );
      if (major && count < 16 && labels.add(road[1])) {
        final point = project(map.nodes[ids[ids.length ~/ 2]]);
        if (visible.deflate(55).contains(point)) {
          pendingLabels.add((road[1] as String, point));
          count++;
        }
      }
    }
    if (route.isNotEmpty) {
      final path = Path();
      for (var i = progress; i < route.length; i++) {
        final p = project(route[i]);
        if (i == progress)
          path.moveTo(p.dx, p.dy);
        else
          path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        paint
          ..color = const Color(0xFF052D44)
          ..strokeWidth = 10,
      );
      canvas.drawPath(
        path,
        paint
          ..color = accent
          ..strokeWidth = 5,
      );
      canvas.drawCircle(
        project(route.last),
        6,
        Paint()..color = Colors.orangeAccent,
      );
    }
    final occupied = <Rect>[];
    for (final (name, point) in pendingLabels) {
      final text = TextPainter(
        text: TextSpan(
          text: name,
          style: const TextStyle(
            color: Color(0xFFB6CCD9),
            fontSize: 10,
            fontFamily: 'Inter',
            backgroundColor: Color(0xDD09151F),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 140);
      final rect = Rect.fromLTWH(
        point.dx,
        point.dy,
        text.width,
        text.height,
      ).inflate(5);
      if (!occupied.any((other) => other.overlaps(rect))) {
        text.paint(canvas, point);
        occupied.add(rect);
      }
      text.dispose();
    }
    if (position != null) {
      final center = camera.anchor;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      if (position!.heading.isFinite &&
          position!.heading >= 0 &&
          position!.speed > 1)
        canvas.rotate(position!.heading * math.pi / 180 - bearing);
      canvas.drawCircle(
        Offset.zero,
        21,
        Paint()..color = accent.withValues(alpha: .15),
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, -14)
          ..lineTo(10, 12)
          ..lineTo(0, 7)
          ..lineTo(-10, 12)
          ..close(),
        Paint()..color = accent,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _OfflineStreets old) =>
      old.position != position ||
      old.route != route ||
      old.progress != progress ||
      old.map != map ||
      old.bearing != bearing ||
      old.span != span ||
      old.accent != accent;
}

/// Heading-up camera with room ahead of the car; shared by map and marker.
class NavigationCamera {
  const NavigationCamera({
    required this.size,
    required this.latitude,
    required this.longitude,
    this.bearing = 0,
    this.span = 1700,
  });
  final Size size;
  final double latitude, longitude, bearing, span;
  double get scale => size.shortestSide / span;
  Offset get anchor => Offset(size.width * .5, size.height * .68);
  Offset project(num lat, num lon) {
    final x = (lon - longitude) * 105600 * scale;
    final y = -(lat - latitude) * 111320 * scale;
    final c = math.cos(bearing), s = math.sin(bearing);
    return anchor + Offset(x * c + y * s, -x * s + y * c);
  }
}

class _MapSearch extends StatefulWidget {
  const _MapSearch({required this.map});
  final OfflineMapData map;
  @override
  State<_MapSearch> createState() => _MapSearchState();
}

class _MapSearchState extends State<_MapSearch> {
  final input = TextEditingController();
  Timer? timer;
  int generation = 0;
  List<List<dynamic>> matches = [];
  bool searching = false;
  String? error;
  void search(String value) {
    timer?.cancel();
    final ticket = ++generation;
    if (value.trim().length < 3) {
      setState(() {
        matches = [];
        searching = false;
      });
      return;
    }
    setState(() => searching = true);
    timer = Timer(const Duration(milliseconds: 250), () async {
      try {
        final next = await widget.map.searchAsync(value);
        if (mounted && ticket == generation)
          setState(() {
            matches = next;
            searching = false;
            error = null;
          });
      } catch (_) {
        if (mounted && ticket == generation)
          setState(() {
            searching = false;
            error = 'No se pudo buscar en este mapa.';
          });
      }
    });
  }

  @override
  void dispose() {
    generation++;
    timer?.cancel();
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * .85,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 8,
      ),
      child: Column(
        children: [
          TextField(
            controller: input,
            autofocus: true,
            onChanged: search,
            decoration: InputDecoration(
              labelText: 'Dirección o lugar · ${widget.map.regionName}',
              hintText: 'Calle, número o lugar',
              prefixIcon: const Icon(Icons.search),
            ),
          ),
          if (searching) const LinearProgressIndicator(),
          if (error != null) Text(error!),
          if (!searching && input.text.length >= 3 && matches.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Esta dirección no figura en los datos locales de OpenStreetMap.',
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: matches.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(matches[i][0]),
                onTap: () => Navigator.pop(context, matches[i]),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
