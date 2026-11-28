import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'offline_map_packs.dart';

double localMeters(num a, num b, num c, num d) {
  final y = (a - c) * 111320;
  final x = (b - d) * 105600;
  return math.sqrt(x * x + y * y);
}

class OfflineMapData {
  OfflineMapData(this.raw, {this.databasePath, this.metadata = const {}});
  final Map<String, dynamic> raw;
  final String? databasePath;
  final Map<String, dynamic> metadata;
  List<dynamic> get center => metadata['center'] ?? const [18.4861, -69.9312];
  String get regionName => metadata['name'] ?? 'Santo Domingo';
  List<dynamic> get nodes => raw['nodes'];
  List<dynamic> get roads => raw['roads'];
  List<dynamic> get places => raw['places'];
  bool contains(double lat, double lon) {
    final b = metadata['bounds'] ?? const [18.39, -70.08, 18.62, -69.76];
    return lat >= b[0] && lat <= b[2] && lon >= b[1] && lon <= b[3];
  }

  static Future<OfflineMapData> load({
    double? latitude,
    double? longitude,
    double span = 1700,
  }) async {
    final packs = OfflineMapPacks.instance;
    if(Platform.isAndroid) await packs.initialize();
    final path = Platform.isAndroid ? packs.activePath : null;
    if (path != null) {
      final metadata = Map<String, dynamic>.from(
        await OfflineMapPacks.channel.invokeMethod<Map>('metadata', {
              'path': path,
            }) ??
            {},
      );
      final center = metadata['center'] as List;
      final data = OfflineMapData(
        {'nodes': [], 'roads': [], 'places': []},
        databasePath: path,
        metadata: metadata,
      );
      return data.viewport(
        latitude ?? (center[0] as num).toDouble(),
        longitude ?? (center[1] as num).toDouble(),
        span,
      );
    }
    final bytes = await rootBundle.load('assets/maps/santo_domingo.json.gz');
    final data = await compute(
      _decodeMap,
      bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
    );
    return OfflineMapData(data);
  }

  Future<OfflineMapData> viewport(double lat, double lon, double span) async {
    if (databasePath == null) return this;
    final raw = Map<String, dynamic>.from(
      await OfflineMapPacks.channel.invokeMethod<Map>('viewport', {
            'path': databasePath,
            'lat': lat,
            'lon': lon,
            'span': span * 1.6,
          }) ??
          {},
    );
    return OfflineMapData(
      _indexMap(raw),
      databasePath: databasePath,
      metadata: metadata,
    );
  }

  Future<List<List<dynamic>>> searchAsync(String text) async {
    if (text.trim().length < 3) return [];
    if (databasePath == null) return search(text);
    final matches = await OfflineMapPacks.channel.invokeMethod<List>('search', {
      'path': databasePath,
      'query': text,
    });
    return (matches ?? []).map((p) => List<dynamic>.from(p)).toList();
  }

  Future<List<List<double>>> plan(
    double lat,
    double lon,
    List<dynamic> target,
  ) async {
    if (databasePath == null) {
      final ids = await route(lat, lon, target);
      return ids
          .map(
            (i) =>
                (nodes[i] as List).map((v) => (v as num).toDouble()).toList(),
          )
          .toList();
    }
    final points = await OfflineMapPacks.channel.invokeMethod<List>('route', {
      'path': databasePath,
      'start': [lat, lon],
      'target': [(target[1] as num).toDouble(), (target[2] as num).toDouble()],
    });
    return (points ?? [])
        .map((p) => (p as List).map((v) => (v as num).toDouble()).toList())
        .toList();
  }

  Iterable<int> visibleRoads(
    double south,
    double west,
    double north,
    double east,
  ) sync* {
    final grid = raw['roadGrid'] as Map<String, dynamic>?;
    if (grid == null) {
      yield* Iterable<int>.generate(roads.length);
      return;
    }
    final found = <int>{};
    for (var y = (south * 100).floor(); y <= (north * 100).floor(); y++) {
      for (var x = (west * 100).floor(); x <= (east * 100).floor(); x++) {
        for (final i in (grid['$y:$x'] as List?) ?? const []) {
          if (found.add(i as int)) yield i;
        }
      }
    }
  }

  List<List<dynamic>> search(String text) {
    final query = _normalize(text);
    if (query.length < 3) return [];
    final words = query.split(' ').where((s) => s.isNotEmpty);
    final normalized = raw['placeIndex'] as List?;
    final matches = <List<dynamic>>[];
    for (var i = 0; i < places.length; i++) {
      final name = normalized?[i] as String? ?? _normalize(places[i][0]);
      if (words.every((w) => name.contains(w)))
        matches.add(List<dynamic>.from(places[i]));
      if (matches.length == 25) break;
    }
    return matches;
  }

  Future<List<int>> route(double lat, double lon, List<dynamic> target) =>
      compute(_route, {
        'map': {
          'nodes': nodes,
          'roads': roads,
          'restrictions': raw['restrictions'] ?? const [],
        },
        'start': [lat, lon],
        'target': [target[1], target[2]],
      });
}

String _normalize(String value) {
  var result = value.toLowerCase();
  for (final pair in ['áa', 'ée', 'íi', 'óo', 'úu', 'ñn']) {
    result = result.replaceAll(pair[0], pair[1]);
  }
  return result
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .replaceAll(RegExp(' +'), ' ')
      .trim();
}

Map<String, dynamic> _decodeMap(Uint8List bytes) {
  final data =
      jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
  return _indexMap(data);
}

Map<String, dynamic> _indexMap(Map<String, dynamic> data) {
  final nodes = data['nodes'] as List;
  data['roadBounds'] = (data['roads'] as List).map((road) {
    double south = 90, west = 180, north = -90, east = -180;
    for (final id in road[0]) {
      final p = nodes[id];
      south = math.min(south, (p[0] as num).toDouble());
      north = math.max(north, (p[0] as num).toDouble());
      west = math.min(west, (p[1] as num).toDouble());
      east = math.max(east, (p[1] as num).toDouble());
    }
    return [south, west, north, east];
  }).toList();
  final grid = <String, List<int>>{};
  final bounds = data['roadBounds'] as List;
  for (var i = 0; i < bounds.length; i++) {
    final b = bounds[i];
    for (var y = (b[0] * 100).floor(); y <= (b[2] * 100).floor(); y++) {
      for (var x = (b[1] * 100).floor(); x <= (b[3] * 100).floor(); x++) {
        (grid['$y:$x'] ??= []).add(i);
      }
    }
  }
  data['roadGrid'] = grid;
  data['placeIndex'] = (data['places'] as List)
      .map((p) => _normalize(p[0]))
      .toList();
  return data;
}

// An A* request owns its graph and runs in an isolate, then releases it.
List<int> _route(Map<String, dynamic> args) {
  final data = args['map'] as Map<String, dynamic>;
  final nodes = data['nodes'] as List;
  final roads = data['roads'] as List;
  final start = args['start'] as List, target = args['target'] as List;
  int nearest(List point) {
    var best = -1;
    var distance = 250.0;
    for (var i = 0; i < nodes.length; i++) {
      final p = nodes[i];
      final d = localMeters(point[0], point[1], p[0], p[1]);
      if (d < distance) {
        best = i;
        distance = d;
      }
    }
    return best;
  }

  final source = nearest(start), finish = nearest(target);
  if (source < 0 || finish < 0) return [];
  final adjacency = <int, List<(int, int, double)>>{};
  for (var r = 0; r < roads.length; r++) {
    final road = roads[r];
    final ids = road[0] as List;
    for (var i = 1; i < ids.length; i++) {
      final a = ids[i - 1] as int, b = ids[i] as int;
      final p = nodes[a], q = nodes[b];
      final distance = localMeters(p[0], p[1], q[0], q[1]);
      if (road[3] != -1) (adjacency[a] ??= []).add((b, r, distance));
      if (road[3] != 1) (adjacency[b] ??= []).add((a, r, distance));
    }
  }
  final restrictions = <int, List<dynamic>>{};
  for (final r in data['restrictions'] as List) {
    (restrictions[r[0]] ??= []).add(r);
  }
  double heuristic(int n) =>
      localMeters(nodes[n][0], nodes[n][1], nodes[finish][0], nodes[finish][1]);
  final count = roads.length + 1;
  final initial = source * count;
  final costs = <int, double>{initial: 0}, previous = <int, int>{};
  final queue = _RouteQueue()..add((heuristic(source), initial));
  while (queue.isNotEmpty) {
    final current = queue.pop();
    final state = current.$2;
    final node = state ~/ count, incoming = state % count - 1;
    final cost = costs[state]!;
    if (current.$1 > cost + heuristic(node) + .01) continue;
    if (node == finish) {
      final path = <int>[node];
      var cursor = state;
      while (previous.containsKey(cursor)) {
        cursor = previous[cursor]!;
        path.add(cursor ~/ count);
      }
      return path.reversed.toList();
    }
    for (final edge in adjacency[node] ?? <(int, int, double)>[]) {
      var allowed = true;
      for (final rule in restrictions[node] ?? []) {
        if (rule[1] == incoming &&
            (rule[3] ? edge.$2 != rule[2] : edge.$2 == rule[2])) {
          allowed = false;
          break;
        }
      }
      if (!allowed) continue;
      final next = edge.$1 * count + edge.$2 + 1;
      final score = cost + edge.$3;
      if (score >= (costs[next] ?? double.infinity)) continue;
      costs[next] = score;
      previous[next] = state;
      queue.add((score + heuristic(edge.$1), next));
    }
  }
  return [];
}

class _RouteQueue {
  final _items = <(double, int)>[];
  bool get isNotEmpty => _items.isNotEmpty;
  void add((double, int) item) {
    _items.add(item);
    var i = _items.length - 1;
    while (i > 0) {
      final p = (i - 1) ~/ 2;
      if (_items[p].$1 <= item.$1) break;
      _items[i] = _items[p];
      i = p;
    }
    _items[i] = item;
  }

  (double, int) pop() {
    final first = _items.first, last = _items.removeLast();
    if (_items.isEmpty) return first;
    var i = 0;
    while (i * 2 + 1 < _items.length) {
      var c = i * 2 + 1;
      if (c + 1 < _items.length && _items[c + 1].$1 < _items[c].$1) c++;
      if (_items[c].$1 >= last.$1) break;
      _items[i] = _items[c];
      i = c;
    }
    _items[i] = last;
    return first;
  }
}
