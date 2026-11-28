import 'package:dashcore/models/obd_data.dart';
import 'package:dashcore/providers/dash_settings_provider.dart';
import 'package:dashcore/widget/gauges/neon_world_dashboard.dart';
import 'package:dashcore/widget/gauges/orbit_world_dashboard.dart';
import 'package:dashcore/widget/gauges/road_atlas_dashboard.dart';
import 'package:dashcore/widget/dashboard_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tutorial_orbit_test.dart' show LocalSettings, savePng;

class MapSettings extends LocalSettings {
  Color tone = const Color(0xFF25D4F5);
  bool motion = true;
  @override
  Color get accentColor => tone;
  @override
  bool get roadAtlasVehicleOnRight => false;
  @override
  bool get reduceMotion => !motion;
  @override
  String formatTime(int hour, int minute) => '10:24';
  void recolor(Color color) {
    tone = color;
    notifyListeners();
  }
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
  for (final style in ['neon', 'orbit', 'atlas']) {
    testWidgets('$style keeps detailed map instruments on radios and tablets', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final settings = MapSettings();
      final key = GlobalKey();
      final dashboard = switch (style) {
        'neon' => const NeonWorldDashboard(
          speed: 86,
          rpm: 2850,
          coolantTemp: 91,
          voltage: 13.8,
          preview: true,
        ),
        'orbit' => const OrbitWorldDashboard(
          speed: 86,
          rpm: 2850,
          coolantTemp: 91,
          voltage: 13.8,
          preview: true,
          liveStat: GlobeLiveStat(
            lat: 18.4861,
            lon: -69.9312,
            label: 'TÚ',
            value: '',
          ),
        ),
        _ => const RoadAtlasDashboard(
          data: ObdData(speed: 86, rpm: 2850, engineTemp: 91, voltage: 13.8),
          source: '',
          preview: true,
        ),
      };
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
              home: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  textScaler: TextScaler.linear(1.25),
                  disableAnimations: true,
                ),
                child: Scaffold(
                  body: RepaintBoundary(key: key, child: dashboard),
                ),
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(DashboardCanvas), findsOneWidget);
        if (style != 'atlas') {
          expect(find.text('13.8'), findsOneWidget);
          expect(find.text('91'), findsOneWidget);
        }
        expect(find.text('86'), findsOneWidget);
        expect(find.textContaining('USB'), findsNothing);
        expect(find.textContaining('OBD'), findsNothing);
        if (size.width == 1280)
          await tester.runAsync(
            () => savePng(key, 'E:/dashcore/Temp/dashcore-map-$style.png'),
          );
      }
      settings.recolor(Colors.orangeAccent);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
      expect(paints, isNotEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      settings.dispose();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }
  testWidgets('Neon ambient layer stops when hidden and in background', (
    tester,
  ) async {
    final settings = MapSettings();
    Widget frame(bool visible) =>
        ChangeNotifierProvider<DashSettingsProvider>.value(
          value: settings,
          child: MaterialApp(
            home: TickerMode(
              enabled: visible,
              child: const Scaffold(
                body: NeonWorldDashboard(
                  speed: 86,
                  rpm: 2800,
                  coolantTemp: 91,
                  voltage: 13.8,
                ),
              ),
            ),
          ),
        );
    double phase() {
      final custom = find.byWidgetPredicate(
        (w) =>
            w is CustomPaint &&
            w.painter.runtimeType.toString() == '_DynamicMapPainter',
      );
      final dynamic painter = tester.widget<CustomPaint>(custom).painter;
      return painter.animation.source.value as double;
    }

    await tester.pumpWidget(frame(true));
    final first = phase();
    await tester.pump(const Duration(milliseconds: 700));
    expect(phase(), isNot(first));
    await tester.pumpWidget(frame(false));
    final stopped = phase();
    await tester.pump(const Duration(seconds: 2));
    expect(phase(), stopped);
    await tester.pumpWidget(frame(true));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    final paused = phase();
    await tester.pump(const Duration(seconds: 2));
    expect(phase(), paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox.shrink());
    settings.dispose();
  });
}
