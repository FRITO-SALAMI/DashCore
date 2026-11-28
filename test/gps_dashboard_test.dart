import 'package:dashcore/models/obd_data.dart';
import 'package:dashcore/providers/dash_settings_provider.dart';
import 'package:dashcore/widget/dashboard_background.dart';
import 'package:dashcore/widget/driver_panels.dart';
import 'package:dashcore/widget/gauges/instrument_cluster_v2.dart';
import 'package:dashcore/widget/gauges/night_drive_dashboard.dart';
import 'package:dashcore/widget/telemetry_presentation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'tutorial_orbit_test.dart' show LocalSettings;

class _Settings extends LocalSettings {
  @override
  double displaySpeed(num value) => value.toDouble();
  @override
  DistanceUnit get distanceUnit => DistanceUnit.kilometers;
  @override
  bool get isAppActive => true;
  @override
  String? get backgroundImage => 'STARS_LOCAL';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader('Inter')
          ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
          ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf')))
        .load();
  });
  test('Changing style preserves the explicitly selected background', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = DashSettingsProvider();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    settings.setBackgroundImage('STARS_LOCAL', isAsset: false);
    for (final style in [
      DashboardStyle.sporty,
      DashboardStyle.nightDrive,
      DashboardStyle.roadAtlas,
      DashboardStyle.neonWorld,
      DashboardStyle.orbitWorld,
      DashboardStyle.evCluster,
    ]) {
      settings.downloadStyle(style);
      settings.setStyle(style);
      expect(settings.selectedStyle, style);
      expect(settings.backgroundImage, 'STARS_LOCAL');
      expect(settings.isAssetBackground, isFalse);
    }
    settings.dispose();
  });
  for (final style in ['sport', 'modern', 'ev', 'retro', 'tesla', 'night']) {
    testWidgets(
      '$style hides RPM in GPS mode and keeps a chosen sky background',
      (tester) async {
        final settings = _Settings();
        tester.view.physicalSize = const Size(1000, 500);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        Widget dashboard() => switch (style) {
          'night' => NightDriveDashboard(
            sourceLabel: "",
            settings: settings,
            data: const ObdData(speed: 70, rpm: 2500),
            preview: true,
          ),
          'tesla' => const DriverPanels(
            speed: 70,
            rpm: 2500,
            temperature: 0,
            voltage: 0,
            accent: Colors.cyan,
            speedUnit: 'KM/H',
            tempUnit: '°C',
            design: DriverPanelDesign.tesla,
            available: false,
          ),
          _ => InstrumentClusterV2(
            speed: 70,
            rpm: 2500,
            coolantTemp: 0,
            voltage: 0,
            engineAvailable: false,
            design: switch (style) {
              'sport' => ClusterDesign.sport,
              'ev' => ClusterDesign.electric,
              'retro' => ClusterDesign.retro,
              _ => ClusterDesign.modern,
            },
          ),
        };
        Future<void> frame(bool gps, bool fresh) => tester.pumpWidget(
          ChangeNotifierProvider<DashSettingsProvider>.value(
            value: settings,
            child: MaterialApp(
              home: Scaffold(
                body: TelemetryPresentation(
                  gpsMode: gps,
                  speedAvailable: fresh,
                  child: dashboard(),
                ),
              ),
            ),
          ),
        );
        await frame(false, true);
        await tester.pump();
        expect(find.textContaining('RPM'), findsWidgets);
        await frame(true, false);
        await tester.pump();
        expect(find.textContaining('RPM'), findsNothing);
        expect(find.text('70'), findsNothing);
        expect(find.byType(DashboardBackground), findsWidgets);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        settings.dispose();
      },
    );
  }
}
