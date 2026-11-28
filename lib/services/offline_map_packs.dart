import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/backend_config.dart';

class OfflineMapPack {
  OfflineMapPack(this.raw);
  final Map<String, dynamic> raw;
  String get id => raw['id'];
  String get name => raw['name'];
  int get version => raw['version'];
  int get bytes => raw['archive_bytes'];
  int get installedBytes => raw['installed_bytes'];
  String get filename => '$id-v$version.sqlite';
  static OfflineMapPack parse(Map<String, dynamic> raw) {
    final pack = OfflineMapPack(raw);
    final uri = Uri.parse(raw['download_url'] as String);
    if (!RegExp(r'^[a-z0-9_-]+$').hasMatch(pack.id) ||
        pack.version < 1 ||
        pack.bytes <= 0 ||
        pack.bytes > 128 * 1024 * 1024 ||
        pack.installedBytes <= 0 ||
        pack.installedBytes > 512 * 1024 * 1024 ||
        raw['format'] != 'dcmap-sqlite-v1' ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(raw['sha256'] as String) ||
        uri.scheme != 'https' ||
        uri.host != Uri.parse(BackendConfig.url).host ||
        !uri.path.startsWith('/storage/v1/object/public/maps/')) {
      throw const FormatException('Paquete de mapa inválido');
    }
    return pack;
  }
}

/// Downloads are explicit, verified and atomic. No polling or background sync.
class OfflineMapPacks extends ChangeNotifier {
  OfflineMapPacks._({
    Directory? directory,
    http.Client Function()? clientFactory,
  }) : _directory = directory,
       _clientFactory = clientFactory ?? http.Client.new;
  @visibleForTesting
  factory OfflineMapPacks.forTesting(
    Directory directory,
    http.Client Function() clientFactory,
  ) => OfflineMapPacks._(directory: directory, clientFactory: clientFactory);
  static final instance = OfflineMapPacks._();
  final http.Client Function() _clientFactory;
  static const channel = MethodChannel('io.dashcore.app/offline_maps');
  final List<OfflineMapPack> catalog = [];
  final Map<String, OfflineMapPack> installed = {};
  String? activeId, downloading, error;
  double progress = 0;
  bool loading = false;
  Future<void>? _initializing;
  http.Client? _client;
  int _downloadGeneration = 0;
  Directory? _directory;
  Future<void> initialize() => _initializing ??= _initialize().catchError((
    Object error,
    StackTrace trace,
  ) {
    _initializing = null;
    Error.throwWithStackTrace(error, trace);
  });
  Future<void> _initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _directory ??= Directory(
      '${(await getApplicationDocumentsDirectory()).path}/offline_maps',
    );
    await _directory!.create(recursive: true);
    await for (final file in _directory!.list(followLinks: false)) {
      if (file is File &&
          RegExp(
            r'[a-z0-9_-]+-v[0-9]+\.sqlite(?:\.gz)?\.part$',
          ).hasMatch(file.uri.pathSegments.last))
        await file.delete();
    }
    try {
      for (final raw
          in jsonDecode(prefs.getString('offline_map_catalog') ?? '[]')
              as List) {
        catalog.add(OfflineMapPack.parse(Map<String, dynamic>.from(raw)));
      }
      for (final raw
          in jsonDecode(prefs.getString('offline_maps_installed') ?? '[]')
              as List) {
        final pack = OfflineMapPack.parse(Map<String, dynamic>.from(raw));
        final file = File('${_directory!.path}/${pack.filename}');
        if (await file.exists() && await file.length() == pack.installedBytes)
          installed[pack.id] = pack;
      }
      final selected = prefs.getString('offline_map_active');
      activeId = installed.containsKey(selected) ? selected : null;
    } catch (_) {
      error = 'No se pudo recuperar la lista de mapas.';
    }
  }

  String? get activePath {
    final pack = installed[activeId];
    return pack == null ? null : '${_directory!.path}/${pack.filename}';
  }

  Future<void> refreshCatalog() async {
    await initialize();
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    final client = _clientFactory();
    try {
      final response = await client
          .get(
            Uri.parse(
              '${BackendConfig.url}/rest/v1/offline_map_packs?select=*&order=region_type,name',
            ),
            headers: {'apikey': BackendConfig.publishableKey},
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200)
        throw const HttpException('Catálogo no disponible');
      final next = (jsonDecode(response.body) as List)
          .map((r) => OfflineMapPack.parse(Map<String, dynamic>.from(r)))
          .toList();
      catalog
        ..clear()
        ..addAll(next);
      (await SharedPreferences.getInstance()).setString(
        'offline_map_catalog',
        jsonEncode(next.map((p) => p.raw).toList()),
      );
    } catch (_) {
      error =
          'Sin conexión al catálogo. Tus mapas instalados siguen disponibles.';
    } finally {
      client.close();
      loading = false;
      notifyListeners();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'offline_maps_installed',
      jsonEncode(installed.values.map((p) => p.raw).toList()),
    );
    if (activeId == null) {
      await prefs.remove('offline_map_active');
    } else {
      await prefs.setString('offline_map_active', activeId!);
    }
  }

  Future<void> use(String? id) async {
    await initialize();
    if (id != null && !installed.containsKey(id)) return;
    activeId = id;
    await _save();
    notifyListeners();
  }

  void cancelDownload() {
    _downloadGeneration++;
    _client?.close();
  }

  Future<void> download(OfflineMapPack pack) async {
    await initialize();
    if (downloading != null) return;
    final generation = ++_downloadGeneration;
    downloading = pack.id;
    progress = 0;
    error = null;
    notifyListeners();
    final client = _client = _clientFactory();
    final compressed = File('${_directory!.path}/${pack.filename}.gz.part');
    final expanded = File('${_directory!.path}/${pack.filename}.part');
    try {
      final parts = (pack.raw['download_parts'] as List?) ?? [];
      final files = parts.isEmpty
          ? [
              {'url': pack.raw['download_url'], 'bytes': pack.bytes},
            ]
          : parts;
      var received = 0;
      var pendingBytes = 0;
      var lastUpdate = DateTime.now();
      final sink = compressed.openWrite();
      try {
        for (final part in files) {
          final uri = Uri.parse(part['url'] as String);
          if (uri.scheme != 'https' ||
              uri.host != Uri.parse(BackendConfig.url).host ||
              !uri.path.startsWith('/storage/v1/object/public/maps/'))
            throw const FormatException('Origen de mapa inválido');
          final response = await client
              .send(http.Request('GET', uri))
              .timeout(const Duration(seconds: 25));
          if (response.statusCode != 200)
            throw const HttpException('Mapa no disponible');
          var partBytes = 0;
          await for (final chunk in response.stream.timeout(
            const Duration(seconds: 25),
          )) {
            if (generation != _downloadGeneration)
              throw const HttpException('Cancelado');
            received += chunk.length;
            partBytes += chunk.length;
            if (received > pack.bytes || partBytes > (part['bytes'] as num))
              throw const FormatException('Tamaño de mapa inválido');
            sink.add(chunk);
            pendingBytes += chunk.length;
            if (pendingBytes >= 256 * 1024) {
              await sink.flush();
              pendingBytes = 0;
            }
            if (DateTime.now().difference(lastUpdate).inMilliseconds > 120) {
              progress = received / pack.bytes;
              notifyListeners();
              lastUpdate = DateTime.now();
            }
          }
          if (partBytes != part['bytes'])
            throw const FormatException('Descarga incompleta');
        }
      } finally {
        await sink.close();
      }
      if (received != pack.bytes ||
          (await sha256.bind(compressed.openRead()).first).toString() !=
              pack.raw['sha256'])
        throw const FormatException('El mapa no pasó la verificación');
      var written = 0;
      var pendingOutputBytes = 0;
      final output = expanded.openWrite();
      try {
        await for (final chunk in compressed.openRead().transform(
          gzip.decoder,
        )) {
          if (generation != _downloadGeneration)
            throw const HttpException('Cancelado');
          written += chunk.length;
          if (written > pack.installedBytes)
            throw const FormatException('Contenido de mapa inválido');
          output.add(chunk);
          pendingOutputBytes += chunk.length;
          if (pendingOutputBytes >= 256 * 1024) {
            await output.flush();
            pendingOutputBytes = 0;
          }
        }
      } finally {
        await output.close();
      }
      if (written != pack.installedBytes)
        throw const FormatException('Mapa incompleto');
      final header = await expanded.open();
      try {
        if (ascii.decode(await header.read(16)) != 'SQLite format 3\u0000')
          throw const FormatException('Formato de mapa inválido');
      } finally {
        await header.close();
      }
      // Versioned files never replace a database currently being read.
      final destination = File('${_directory!.path}/${pack.filename}');
      if (await destination.exists()) {
        await expanded.delete();
      } else {
        await expanded.rename(destination.path);
      }
      installed[pack.id] = pack;
      await _save();
      progress = 1;
    } catch (_) {
      error = generation != _downloadGeneration
          ? 'Descarga cancelada.'
          : 'No se pudo instalar el mapa. Comprueba la conexión y el espacio libre.';
    } finally {
      client.close();
      _client = null;
      for (final file in [compressed, expanded]) {
        if (await file.exists()) await file.delete();
      }
      downloading = null;
      notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    if (downloading == id) return;
    if (activeId == id) await use(null);
    final pack = installed[id];
    if (pack != null) {
      await channel.invokeMethod<void>('cancel');
      await channel.invokeMethod<void>('close');
      final file = File('${_directory!.path}/${pack.filename}');
      if (await file.exists()) await file.delete();
      installed.remove(id);
      await _save();
      notifyListeners();
    }
  }
}
