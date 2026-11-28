import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:dashcore/widget/gauges/instrument_cluster_v2.dart';
import 'package:dashcore/widget/tutorial/tutorial_keys.dart';
import 'package:dashcore/screens/startup_settings_screen.dart';
import 'package:dashcore/models/local_vehicle_catalog.dart';
import 'package:dashcore/models/obd_data.dart';
import 'package:dashcore/models/startup_configuration.dart';
import 'package:dashcore/widget/native_startup_splash.dart';
import 'package:dashcore/widget/gauges/premium_dashboard.dart';
import 'package:dashcore/widget/workshop_diagnostics_panel.dart';
import 'package:dashcore/providers/dash_settings_provider.dart';
import 'package:dashcore/providers/obd_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';
import 'tutorial_orbit_test.dart' show LocalSettings, LocalObd;

class VideoPlatform extends VideoPlayerPlatform {
  int created = 0, played = 0, disposed = 0;
  bool failNextDispose = false;
  final active = <int>{}, positions = <int, Duration>{};
  final loops = <bool>[];
  final streams = <int, StreamController<VideoEvent>>{};
  @override
  Future<void> init() async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    final id = ++created;
    active.add(id);
    streams[id] = StreamController<VideoEvent>()
      ..add(
        VideoEvent(
          eventType: VideoEventType.initialized,
          duration: const Duration(seconds: 12),
          size: const Size(512, 288),
        ),
      );
    return id;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int id) => streams[id]!.stream;
  @override
  Future<void> dispose(int id) async {
    active.remove(id);
    disposed++;
    await streams.remove(id)?.close();
    if (failNextDispose) {
      failNextDispose = false;
      throw PlatformException(code: 'ALREADY_RELEASED');
    }
  }

  @override
  Future<void> play(int id) async {
    played++;
  }

  @override
  Future<void> pause(int id) async {}
  @override
  Future<void> setLooping(int id, bool value) async {
    loops.add(value);
  }

  @override
  Future<void> setVolume(int id, double value) async {}
  @override
  Future<void> setPlaybackSpeed(int id, double speed) async {}
  @override
  Future<void> setMixWithOthers(bool value) async {}
  @override
  Future<void> setAllowBackgroundPlayback(bool value) async {}
  @override
  Future<void> seekTo(int id, Duration value) async {
    positions[id] = value;
  }

  @override
  Future<Duration> getPosition(int id) async => positions[id] =
      (positions[id] ?? Duration.zero) + const Duration(milliseconds: 500);
  @override
  Widget buildView(int id) => const ColoredBox(color: Color(0xFF102B3E));
}

class VideoSettings extends LocalSettings {
  @override
  bool get isAppActive => true;
  @override
  String? get selectedVideoPath => null;
  @override
  double convertTemp(int c) => c.toDouble();
}

class DisconnectedObd extends LocalObd {
  @override
  bool get isRealMode => false;
  @override
  bool get isDeviceConnected => false;
  @override
  ObdConnectionState get state => ObdConnectionState.disconnected;
}

Finder sceneLabel(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);
Future<void> snapshot(GlobalKey key, String name) async {
  final image =
      await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
          .toImage();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(
    'E:/dashcore/Temp/$name.png',
  ).writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  test(
    'Startup defaults preserve current intro and silent audio; settings clamp to eight seconds',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final initial = StartupConfiguration.load(prefs);
      expect(initial.scene, StartupScene.current);
      expect(initial.sound, isFalse);
      expect(initial.brand, 'dashcore');
      const config = StartupConfiguration(
        scene: StartupScene.track,
        seconds: 2,
        brand: 'auto',
        sound: true,
        customColor: Colors.blue,
      );
      await config.save(prefs);
      final restored = StartupConfiguration.load(prefs);
      expect(restored.duration, const Duration(seconds: 8));
      expect(restored.scene, StartupScene.track);
      expect(restored.brand, 'auto');
      expect(restored.sound, isTrue);
      expect(restored.customColor!.toARGB32(), Colors.blue.toARGB32());
      expect(
        StartupScene.values
            .where((s) => s != StartupScene.current && s != StartupScene.off)
            .length,
        10,
      );
    },
  );
  testWidgets(
    'Sports dashboards retain tutorial targets and previews never duplicate them',
    (tester) async {
      const dashboard = InstrumentClusterV2(
        speed: 86,
        rpm: 2800,
        coolantTemp: 91,
        voltage: 13.8,
      );
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: dashboard)),
      );
      expect(find.byKey(TutorialKeys.speedGaugeKey), findsOneWidget);
      expect(find.byKey(TutorialKeys.temperatureGaugeKey), findsOneWidget);
      expect(find.byKey(TutorialKeys.voltageGaugeKey), findsOneWidget);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                Expanded(
                  child: InstrumentClusterV2(
                    speed: 86,
                    rpm: 2800,
                    coolantTemp: 91,
                    voltage: 13.8,
                    registerTutorialTargets: false,
                  ),
                ),
                Expanded(
                  child: InstrumentClusterV2(
                    speed: 86,
                    rpm: 2800,
                    coolantTemp: 91,
                    voltage: 13.8,
                    design: ClusterDesign.glow,
                    registerTutorialTargets: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.byKey(TutorialKeys.speedGaugeKey), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  for (final scene in StartupScene.values.where(
    (s) => s != StartupScene.current && s != StartupScene.off,
  )) {
    testWidgets(
      '${scene.label} remains active for eight seconds and stops all frames afterward',
      (tester) async {
        tester.view.physicalSize = const Size(640, 360);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            home: NativeStartupSplash(
              config: StartupConfiguration(scene: scene, seconds: 8),
              child: const Center(child: Text('Tablero listo')),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 7));
        expect(sceneLabel('Arranque ${scene.label}'), findsOneWidget);
        expect(find.text('Tablero listo'), findsNothing);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
        expect(sceneLabel('Arranque ${scene.label}'), findsNothing);
        expect(find.text('Tablero listo'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(tester.binding.hasScheduledFrame, isFalse);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
  testWidgets(
    'Video loops even with reduced motion and releases its only decoder while hidden',
    (tester) async {
      final old = VideoPlayerPlatform.instance, platform = VideoPlatform();
      VideoPlayerPlatform.instance = platform;
      addTearDown(() => VideoPlayerPlatform.instance = old);
      Future<void> show(bool visible) => tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: TickerMode(enabled: visible, child: const LocalRoadVideo()),
            ),
          ),
        ),
      );
      await show(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(platform.played, 1);
      expect(platform.loops.last, isTrue);
      expect(platform.active.length, 1);
      expect(find.byTooltip('Pausar video'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(platform.positions.values.first, greaterThan(Duration.zero));
      await tester.tap(find.byTooltip('Pausar video'));
      await tester.pump();
      expect(find.byTooltip('Reproducir video'), findsWidgets);
      platform.failNextDispose = true;
      await show(false);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 100));
      expect(platform.active, isEmpty);
      expect(platform.disposed, 1);
      await show(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump();
      expect(platform.active.length, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 100));
      expect(platform.active, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Startup controls save the scene and vehicle brand, then open a dismissible preview',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1000, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
          ),
          home: RepaintBoundary(
            key: key,
            child: StartupSettingsScreen(
              vehicle: localVehicleCatalog[1],
              colorHex: '#187CB5',
              compact: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<StartupScene>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Night Ignition').last);
      await tester.pumpAndSettle();
      expect(
        StartupConfiguration.load(await SharedPreferences.getInstance()).scene,
        StartupScene.night,
      );
      await tester.ensureVisible(find.byType(DropdownButtonFormField<String>));
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Según mi vehículo').last);
      await tester.pumpAndSettle();
      expect(
        StartupConfiguration.load(await SharedPreferences.getInstance()).brand,
        'auto',
      );
      expect(tester.widget<Slider>(find.byType(Slider)).min, 8);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.runAsync(() => snapshot(key, 'dashcore-startup-settings'));
      await tester.ensureVisible(
        find.text('Vista previa con sonido seleccionado'),
      );
      await tester.tap(find.text('Vista previa con sonido seleccionado'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(NativeStartupSplash), findsOneWidget);
      expect(find.byType(KiaStartupMark), findsWidgets);
      await tester.tap(find.byTooltip('Cerrar vista previa'));
      await tester.pumpAndSettle();
      expect(find.byType(NativeStartupSplash), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('Video dashboard expands without creating a second decoder', (
    tester,
  ) async {
    final old = VideoPlayerPlatform.instance, platform = VideoPlatform();
    VideoPlayerPlatform.instance = platform;
    addTearDown(() => VideoPlayerPlatform.instance = old);
    tester.view.physicalSize = const Size(1000, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      ChangeNotifierProvider<DashSettingsProvider>.value(
        value: VideoSettings(),
        child: MaterialApp(
          theme: ThemeData.dark().copyWith(
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
          ),
          home: Scaffold(
            body: RepaintBoundary(
              key: key,
              child: const PremiumDashboard(
                data: ObdData(speed: 48, engineTemp: 91, voltage: 13.8),
                fuelLevel: 70,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    expect(platform.created, 1);
    await tester.runAsync(() => snapshot(key, 'dashcore-video-redesign'));
    await tester.tap(find.byTooltip('Pantalla completa'));
    await tester.pump();
    expect(platform.created, 1);
    expect(platform.active.length, 1);
    expect(find.byTooltip('Salir de pantalla completa'), findsOneWidget);
    await tester.tap(find.byTooltip('Salir de pantalla completa'));
    await tester.pump();
    expect(platform.created, 1);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pumpAndSettle();
    expect(platform.active, isEmpty);
  });
  testWidgets(
    'Diagnostic stays lightweight, disconnected and unread without an ELM',
    (tester) async {
      final key = GlobalKey();
      tester.view.physicalSize = const Size(1000, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<DashSettingsProvider>.value(
              value: LocalSettings(),
            ),
            ChangeNotifierProvider<ObdProvider>.value(value: DisconnectedObd()),
          ],
          child: MaterialApp(
            theme: ThemeData.dark().copyWith(
              textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
            ),
            home: Scaffold(
              body: RepaintBoundary(
                key: key,
                child: const WorkshopDiagnosticsPanel(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Necesitas un adaptador OBD2'), findsOneWidget);
      await tester.tap(find.text('Entendido'));
      await tester.pumpAndSettle();
      expect(find.text('Sin lectura'), findsOneWidget);
      expect(find.text('Sin conexión'), findsOneWidget);
      expect(find.text('Sin códigos registrados'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Leer códigos'),
            )
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'Borrar códigos'),
            )
            .onPressed,
        isNull,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => snapshot(key, 'dashcore-diagnostic-redesign'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('Render all ten native startup scenes for visual review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey(),
        scenes = StartupScene.values
            .where((s) => s != StartupScene.current && s != StartupScene.off)
            .toList();
    final cells = <Widget>[
      for (var row = 0; row < 5; row++)
        Expanded(
          child: Row(
            children: [
              for (var col = 0; col < 2; col++)
                Expanded(
                  child: StartupArtwork(
                    config: StartupConfiguration(scene: scenes[row * 2 + col]),
                    progress: .62,
                    compact: true,
                  ),
                ),
            ],
          ),
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RepaintBoundary(
            key: key,
            child: Column(children: cells),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 1)),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    await tester.runAsync(() => snapshot(key, 'dashcore-ten-startups'));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
