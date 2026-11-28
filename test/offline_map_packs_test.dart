import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:dashcore/services/offline_map_packs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final sql = [
    ...ascii.encode('SQLite format 3\u0000'),
    ...List<int>.filled(100, 0),
  ];
  final compressed = gzip.encode(sql);
  Map<String, dynamic> manifest() => {
    'id': 'test_city',
    'name': 'Ciudad de prueba',
    'version': 1,
    'archive_bytes': compressed.length,
    'installed_bytes': sql.length,
    'format': 'dcmap-sqlite-v1',
    'sha256': sha256.convert(compressed).toString(),
    'download_url':
        'https://znrxgcfdvsmqkvejyrbo.supabase.co/storage/v1/object/public/maps/test-v1.sqlite.gz',
  };
  late Directory directory;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('dashcore-map-test-');
  });
  tearDown(() async {
    await directory.delete(recursive: true);
  });
  test(
    'Catalog rejects foreign URLs, path traversal and oversized decompression claims',
    () {
      for (final entry in [
        {...manifest(), 'download_url': 'https://evil.example/map.gz'},
        {...manifest(), 'id': '../outside'},
        {...manifest(), 'installed_bytes': 1024 * 1024 * 1024},
      ])
        expect(() => OfflineMapPack.parse(entry), throwsFormatException);
    },
  );
  test(
    'A verified regional download installs atomically and persists selection',
    () async {
      final service = OfflineMapPacks.forTesting(
        directory,
        () => MockClient((_) async => http.Response.bytes(compressed, 200)),
      );
      final pack = OfflineMapPack.parse(manifest());
      await service.download(pack);
      expect(service.error, isNull);
      expect(service.installed.keys, contains('test_city'));
      expect(
        await File('${directory.path}/${pack.filename}').readAsBytes(),
        sql,
      );
      expect(
        directory.listSync().where((p) => p.path.endsWith('.part')),
        isEmpty,
      );
      await service.use(pack.id);
      expect(service.activePath, endsWith(pack.filename));
      final restored = OfflineMapPacks.forTesting(
        directory,
        () => MockClient((_) async => http.Response('', 500)),
      );
      await restored.initialize();
      expect(restored.activeId, pack.id);
      expect(restored.activePath, service.activePath);
      service.dispose();
      restored.dispose();
    },
  );
  test('A multipart country download verifies the combined archive', () async {
    final middle = compressed.length ~/ 2;
    final entry = manifest();
    entry['download_parts'] = [
      {'url': '${entry['download_url']}.part00', 'bytes': middle},
      {
        'url': '${entry['download_url']}.part01',
        'bytes': compressed.length - middle,
      },
    ];
    final service = OfflineMapPacks.forTesting(
      directory,
      () => MockClient(
        (r) async => http.Response.bytes(
          r.url.path.endsWith('part00')
              ? compressed.sublist(0, middle)
              : compressed.sublist(middle),
          200,
        ),
      ),
    );
    await service.download(OfflineMapPack.parse(entry));
    expect(service.error, isNull);
    expect(service.installed, hasLength(1));
    service.dispose();
  });
  test(
    'Checksum mismatch leaves no installed map or temporary download',
    () async {
      final service = OfflineMapPacks.forTesting(
        directory,
        () => MockClient((_) async => http.Response.bytes(compressed, 200)),
      );
      await service.download(
        OfflineMapPack.parse({...manifest(), 'sha256': '0' * 64}),
      );
      expect(service.error, isNotNull);
      expect(service.installed, isEmpty);
      expect(directory.listSync(), isEmpty);
      service.dispose();
    },
  );
  test('A truncated map cannot replace an already selected map', () async {
    var truncate = false;
    final service = OfflineMapPacks.forTesting(
      directory,
      () => MockClient(
        (_) async => http.Response.bytes(
          truncate ? compressed.sublist(0, 4) : compressed,
          200,
        ),
      ),
    );
    final first = OfflineMapPack.parse(manifest());
    await service.download(first);
    await service.use(first.id);
    truncate = true;
    await service.download(
      OfflineMapPack.parse({...manifest(), 'id': 'another_city'}),
    );
    expect(service.installed.keys, [first.id]);
    expect(service.activeId, first.id);
    service.dispose();
  });
}
