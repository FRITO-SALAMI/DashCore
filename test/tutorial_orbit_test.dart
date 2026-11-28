import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:dashcore/models/local_vehicle_catalog.dart';
import 'package:dashcore/models/vehicle_model.dart';
import 'package:dashcore/providers/dash_settings_provider.dart';
import 'package:dashcore/providers/obd_provider.dart';
import 'package:dashcore/screens/car_screen.dart';
import 'package:dashcore/screens/onboarding_screen.dart';
import 'package:dashcore/services/orbit_geography.dart';
import 'package:dashcore/widget/gauges/orbit_world_dashboard.dart';
import 'package:dashcore/widget/vehicle_top_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSettings extends ChangeNotifier implements DashSettingsProvider {
  @override
  String formatTime(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  @override
  bool get isAssetBackground => true;
  @override
  bool? get vehicleLightsOverride => null;
  @override
  Color get vehicleHeadlightColor => const Color(0xFFDAF1FF);
  @override
  Color get vehicleTaillightColor => const Color(0xFFFF3028);
  Vehicle current = defaultSportVehicle;
  String color = '#FFFFFF';
  @override
  Vehicle get selectedVehicle => current;
  @override
  List<Vehicle> get availableVehicles => [];
  @override
  bool get vehiclesLoading => true;
  @override
  String get modelPath => '';
  @override
  bool get useVehicle3d => false;
  @override
  bool get isLowResourceDevice => true;
  @override
  bool get reduceMotion => true;
  @override
  bool get reduceOrbitMotion => true;
  @override
  String get vehicleColorHex => color;
  @override
  int get vehicleLightsOn => 1140;
  @override
  int get vehicleLightsOff => 420;
  @override
  Language get language => Language.spanish;
  @override
  bool get isNoObdMode => false;
  @override
  void selectVehicle(Vehicle v) {
    current = v;
    notifyListeners();
  }

  @override
  void setVehicleColor(String hex) {
    color = hex;
    notifyListeners();
  }

  @override
  Color get accentColor => Colors.cyanAccent;
  @override
  Color get needleColor => const Color(0xFF6A899B);
  @override
  String? get backgroundImage => null;
  @override
  bool get tempWarningEnabled => false;
  @override
  bool get speedWarningEnabled => false;
  @override
  bool get isEditMode => false;
  @override
  TemperatureUnit get tempUnit => TemperatureUnit.celsius;
  @override
  double convertTemp(int value) => value.toDouble();
  @override
  String get speedUnitLabel => 'KM/H';
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class LocalObd extends ChangeNotifier implements ObdProvider {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

Future<void> savePng(GlobalKey key, String path) async {
  final image =
      await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
          .toImage();
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(bytes!.buffer.asUint8List());
  image.dispose();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final fonts = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Inter-Bold.ttf'));
    await fonts.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  test(
    'Santo Domingo, Miami and Madrid fall inside their real geographic country',
    () async {
      final countries = await OrbitGeography.load();
      for (final point in [
        ('Dominican Republic', 18.4861, -69.9312),
        ('United States of America', 25.7617, -80.1918),
        ('Spain', 40.4168, -3.7038),
      ]) {
        final country = countries.firstWhere((c) => c.name == point.$1);
        expect(country.contains(point.$2, point.$3), isTrue, reason: point.$1);
      }
      final rd = countries.firstWhere((c) => c.name == 'Dominican Republic');
      expect(rd.contains(-69.9312, 18.4861), isFalse);
      final rotation = 70.1627 / 360 * math.pi * 2;
      final pin = projectOrbitPoint(
        const Offset(-69.9312, 18.4861),
        const Offset(350, 240),
        300,
        rotation,
      )!;
      final path = Path();
      for (final ring in rd.rings) {
        for (var i = 0; i < ring.length; i++) {
          final p = projectOrbitPoint(
            ring[i],
            const Offset(350, 240),
            300,
            rotation,
          )!;
          if (i == 0)
            path.moveTo(p.dx, p.dy);
          else
            path.lineTo(p.dx, p.dy);
        }
        path.close();
      }
      expect(path.contains(pin), isTrue);
      expect(
        projectOrbitPoint(const Offset(180, 0), Offset.zero, 100, 0, tilt: 0),
        isNull,
      );
    },
  );
  for (final size in [const Size(640, 360), const Size(1000, 600)]) {
    testWidgets(
      'Tutorial first screen shows local names and car while catalog is loading at $size',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final settings = LocalSettings(), key = GlobalKey();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<DashSettingsProvider>.value(
                value: settings,
              ),
              ChangeNotifierProvider<ObdProvider>.value(value: LocalObd()),
            ],
            child: MaterialApp(
              theme: ThemeData.dark().copyWith(
                textTheme: ThemeData.dark().textTheme.apply(
                  fontFamily: 'Inter',
                ),
                primaryTextTheme: ThemeData.dark().primaryTextTheme.apply(
                  fontFamily: 'Inter',
                ),
              ),
              home: RepaintBoundary(
                key: key,
                child: OnboardingScreen(onFinish: () {}),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 3));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)),
        );
        await tester.pump();
        expect(find.text('ELIGE TU VEHÍCULO'), findsOneWidget);
        expect(find.text('Deportivo genérico'), findsWidgets);
        expect(find.text('Kia K5 / Optima TF · 2012'), findsOneWidget);
        expect(find.text('Kia Optima · 2015'), findsOneWidget);
        expect(
          tester.getSize(find.byType(VehicleTopView)).height,
          greaterThan(80),
        );
        await tester.tap(find.text('Kia K5 / Optima TF · 2012'));
        await tester.pump();
        expect(settings.current.id, 'local-k5');
        expect(
          tester
              .widget<VehicleTopView>(find.byType(VehicleTopView))
              .vehicle!
              .id,
          'local-k5',
        );
        expect(tester.takeException(), isNull);
        await tester.runAsync(
          () => savePng(
            key,
            'E:/dashcore/Temp/dashcore-tutorial-${size.width.toInt()}.png',
          ),
        );
        await tester.tap(find.text('CONTINUAR').hitTestable());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
        expect(find.text('ELIGE TU MODO').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text('CONTINUAR').hitTestable());
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
        expect(find.text('SELECCIONA TU IDIOMA').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        settings.dispose();
      },
    );
  }
  testWidgets(
    'Garage renders the default sport, changes paint and previews lights without changing the schedule',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final settings = LocalSettings(), key = GlobalKey();
      await tester.pumpWidget(
        ChangeNotifierProvider<DashSettingsProvider>.value(
          value: settings,
          child: MaterialApp(
            theme: ThemeData.dark().copyWith(
              textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
              primaryTextTheme: ThemeData.dark().primaryTextTheme.apply(
                fontFamily: 'Inter',
              ),
            ),
            home: RepaintBoundary(
              key: key,
              child: CarScreen(onBack: () {}),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pump();
      expect(
        tester.getSize(find.byType(VehicleTopView)).height,
        greaterThan(300),
      );
      await tester.ensureVisible(
        find.byKey(const ValueKey('garage-light-preview')),
      );
      await tester.tap(find.byKey(const ValueKey('garage-light-preview')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Encendidas').last);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<VehicleTopView>(find.byType(VehicleTopView))
            .lightsOnOverride,
        isTrue,
      );
      await tester.ensureVisible(find.bySemanticsLabel('Color #187CB5'));
      await tester.tap(find.bySemanticsLabel('Color #187CB5'));
      await tester.pump();
      expect(
        tester.widget<VehicleTopView>(find.byType(VehicleTopView)).colorHex,
        '#187CB5',
      );
      expect(settings.vehicleLightsOn, 1140);
      expect(settings.vehicleLightsOff, 420);
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => savePng(key, 'E:/dashcore/Temp/dashcore-garage-lights.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      settings.dispose();
    },
  );
  testWidgets(
    'Orbit preview uses real geography and a compact detached GPS label',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(1000, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final key = GlobalKey(), settings = LocalSettings();
      const dashboard = OrbitWorldDashboard(
        speed: 86,
        rpm: 2800,
        coolantTemp: 91,
        voltage: 13.8,
        preview: true,
        liveStat: GlobeLiveStat(
          lat: 18.4861,
          lon: -69.9312,
          label: 'TÚ',
          value: '',
        ),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider<DashSettingsProvider>.value(
          value: settings,
          child: MaterialApp(
            theme: ThemeData.dark().copyWith(
              textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
              primaryTextTheme: ThemeData.dark().primaryTextTheme.apply(
                fontFamily: 'Inter',
              ),
            ),
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(1000, 480),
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
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final dynamic painter = tester
          .widget<CustomPaint>(find.byKey(const ValueKey('orbit-world-planet')))
          .painter;
      expect(painter.ready, isTrue);
      expect((painter.liveStat as GlobeLiveStat).lat, 18.4861);
      await tester.runAsync(
        () => savePng(key, 'E:/dashcore/Temp/dashcore-orbit-corrected.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      settings.dispose();
    },
  );
}
