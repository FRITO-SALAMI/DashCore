import 'dart:math' as math;
import 'package:dashcore/models/obd_data.dart';
import 'package:dashcore/models/startup_configuration.dart';
import 'package:dashcore/providers/dash_settings_provider.dart';
import 'package:dashcore/services/dashmix_playback.dart';
import 'package:dashcore/widget/dashboard_brand_mark.dart';
import 'package:dashcore/widget/dashboard_safety.dart';
import 'package:dashcore/widget/driver_panels.dart';
import 'package:dashcore/widget/gauges/instrument_cluster_v2.dart';
import 'package:dashcore/widget/gauges/offline_navigator.dart';
import 'package:dashcore/widget/music_hub.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tutorial_orbit_test.dart' show LocalSettings, savePng;

class AlertSettings extends LocalSettings {
  @override
  bool get isAppActive => true;
  @override
  bool get reduceMotion => false;
  @override
  bool get speedWarningEnabled => true;
  @override
  bool get tempWarningEnabled => true;
  @override
  double get speedAlertThreshold => 100;
  @override
  double get tempAlertThreshold => 105;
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
    'Forward camera uses the same projection for roads and low-center marker',
    () {
      const camera = NavigationCamera(
        size: Size(800, 480),
        latitude: 18.4861,
        longitude: -69.9312,
      );
      expect(camera.project(18.4861, -69.9312), camera.anchor);
      expect(camera.anchor.dy, greaterThan(480 * .6));
      expect(camera.project(18.49, -69.9312).dy, lessThan(camera.anchor.dy));
      const east = NavigationCamera(
        size: Size(800, 480),
        latitude: 18.4861,
        longitude: -69.9312,
        bearing: math.pi / 2,
      );
      final ahead = east.project(18.4861, -69.92);
      expect(ahead.dx, closeTo(east.anchor.dx, .001));
      expect(ahead.dy, lessThan(east.anchor.dy));
    },
  );
  test(
    'Retired styles migrate without changing enum indexes or losing saved colors',
    () async {
      SharedPreferences.setMockInitialValues({
        'selected_style_idx': DashboardStyle.carbonPulse.index,
        'downloaded_styles': ['carbonPulse', 'purpleMaps', 'teslaRoad'],
        'accent_color': 0xFFFFAE32,
      });
      final settings = DashSettingsProvider();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(settings.selectedStyle, DashboardStyle.sporty);
      expect(
        settings.downloadedStyles.intersection(retiredDashboardStyles),
        isEmpty,
      );
      expect(settings.downloadedStyles, contains(DashboardStyle.roadAtlas));
      expect(settings.downloadedStyles, contains(DashboardStyle.teslaStyle));
      settings.removeDownloadedStyle(DashboardStyle.teslaStyle);
      expect(
        settings.downloadedStyles,
        isNot(contains(DashboardStyle.teslaStyle)),
      );
      await settings.setVehicleLampColor(Colors.amber);
      await settings.setVehicleLampColor(Colors.red, rear: true);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('vehicle_head_color'), Colors.amber.toARGB32());
      expect(prefs.getInt('vehicle_tail_color'), Colors.red.toARGB32());
      settings.dispose();
    },
  );
  test('Both Kia emblems survive preferences and scene changes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const selected = StartupConfiguration(
      scene: StartupScene.night,
      brand: 'kia',
      kiaLogo: 'classic',
    );
    await selected.save(prefs);
    final restored = StartupConfiguration.load(prefs);
    expect(restored.kiaLogo, 'classic');
    expect(restored.copyWith(scene: StartupScene.hyper).kiaLogo, 'classic');
    expect(
      restored.copyWith(kiaLogo: 'modern').duration.inSeconds,
      greaterThanOrEqualTo(8),
    );
  });
  testWidgets(
    'Music changes between silent disc and live title with local controls',
    (tester) async {
      final actions = <String>[];
      const channel = MethodChannel('io.dashcore.app/dashmix');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        actions.add(call.method);
        return true;
      });
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: MusicHub(width: 320))),
        ),
      );
      expect(find.byIcon(Icons.album_rounded), findsOneWidget);
      expect(find.byTooltip('Pausar'), findsNothing);
      DashMixPlayback.instance.value = const DashMixTrack(
        playing: true,
        title: 'Una canción real',
      );
      await tester.pump();
      expect(find.text('Una canción real'), findsOneWidget);
      await tester.tap(find.byTooltip('Siguiente'));
      await tester.tap(find.byTooltip('Pausar'));
      expect(actions, ['next', 'pause']);
      await tester.pumpWidget(const SizedBox.shrink());
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    },
  );
  testWidgets(
    'Warning affects the whole design and blinks only while visible',
    (tester) async {
      final settings = AlertSettings();
      Widget frame(ObdData data, {bool visible = true}) => MaterialApp(
        home: TickerMode(
          enabled: visible,
          child: DashboardSafetyScope(
            settings: settings,
            data: data,
            child: const InstrumentClusterV2(
              speed: 120,
              rpm: 2400,
              coolantTemp: 110,
              voltage: 13.8,
              accent: Colors.amber,
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        frame(const ObdData(speed: 120, engineTemp: 110)),
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(FadeTransition), findsWidgets);
      expect(find.byType(ColorFiltered), findsWidgets);
      await tester.pumpWidget(
        frame(const ObdData(speed: 120, engineTemp: 110), visible: false),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(frame(const ObdData(speed: 70, engineTemp: 85)));
      await tester.pumpAndSettle();
      expect(find.byType(ColorFiltered), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      settings.dispose();
    },
  );
  for (final design in DriverPanelDesign.values) {
    testWidgets(
      '${design.name} is readable and editable on a radio and tablet',
      (tester) async {
        final key = GlobalKey();
        final settings = LocalSettings();
        for (final size in [
          const Size(640, 360),
          const Size(1280, 720),
          const Size(1920, 1200),
        ]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(
            ChangeNotifierProvider<DashSettingsProvider>.value(
              value: settings,
              child: MaterialApp(
                theme: ThemeData.dark(),
                home: RepaintBoundary(
                  key: key,
                  child: DriverPanels(
                    speed: 86,
                    rpm: 2850,
                    temperature: 92,
                    voltage: 13.8,
                    accent: Colors.amber,
                    speedUnit: 'KM/H',
                    tempUnit: '°C',
                    design: design,
                  ),
                ),
              ),
            ),
          );
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 150)),
          );
          await tester.pumpAndSettle();
          expect(find.text('13.8'), findsOneWidget);
          expect(find.byType(DashboardBrandMark), findsNothing);
          expect(find.textContaining('USB'), findsNothing);
          expect(tester.takeException(), isNull);
          if (size.width == 1280)
            await tester.runAsync(
              () => savePng(
                key,
                'E:/dashcore/Temp/dashcore-local-${design.name}.png',
              ),
            );
        }
        await tester.pumpWidget(const SizedBox.shrink());
        settings.dispose();
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );
  }
}
