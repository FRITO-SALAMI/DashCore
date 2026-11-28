import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/dash_settings_provider.dart';
import '../../../models/obd_data.dart';
import '../../../widget/driver_panels.dart';

class TeslaStyleThemeScreen extends StatelessWidget {
  const TeslaStyleThemeScreen({
    super.key,
    required this.data,
    required this.modelPath,
    this.ambientTempC,
    this.maxSpeedKmh = 260,
    this.accentColor = const Color(0xFF00E5FF),
    this.appSlotCount = 6,
    this.onAppTap,
    this.appSlotBuilder,
    this.fuelLevel = 0,
    this.backgroundImage,
    this.isAssetBackground = true,
  });

  final ObdData data;
  final String modelPath;
  final double? ambientTempC;
  final double maxSpeedKmh;
  final Color accentColor;
  final double fuelLevel;

  final int appSlotCount;
  final ValueChanged<int>? onAppTap;
  final Widget Function(BuildContext context, int index)? appSlotBuilder;

  final String? backgroundImage;
  final bool isAssetBackground;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DashSettingsProvider>();
    return DriverPanels(
      speed: data.speed,
      rpm: data.rpm,
      temperature: settings.convertTemp(data.engineTemp).round(),
      voltage: data.voltage,
      accent: accentColor,
      speedUnit: settings.speedUnitLabel,
      tempUnit: settings.tempUnit == TemperatureUnit.celsius ? '°C' : '°F',
      design: DriverPanelDesign.tesla,
      gear: data.gear,
    );
  }
}
