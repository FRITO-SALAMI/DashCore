import '../telemetry_presentation.dart';
import '../dashboard_background.dart';
import '../dashboard_safety.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../models/obd_data.dart';
import '../../providers/dash_settings_provider.dart';
import '../../providers/obd_provider.dart';
import '../dashboard_vehicle.dart';
import '../display_units.dart';
import 'local_position_view.dart';
import 'offline_navigator.dart';

class RoadAtlasDashboard extends StatelessWidget {
  const RoadAtlasDashboard({
    super.key,
    required this.data,
    required this.source,
    this.preview = false,
    this.onGarage,
  });

  // Like the other legacy instrument widgets, data is already in display units.
  final ObdData data;
  final String source;
  final bool preview;
  final VoidCallback? onGarage;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DashSettingsProvider>();
    final vehicle = settings.selectedVehicle;
    final accent =
        DashboardSafety.of(context)?.accent(settings.accentColor) ??
        settings.accentColor;
    return DashboardCanvas(
      color: AppColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact =
              constraints.maxHeight < 300 || constraints.maxWidth < 590;
          final showInstruments =
              !preview &&
              constraints.maxWidth >= 760 &&
              constraints.maxHeight >= 260;
          return Row(
            textDirection: !preview && settings.roadAtlasVehicleOnRight
                ? TextDirection.rtl
                : TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: compact ? 4 : 3,
                child: _RoadPanel(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Spacer(),
                          if (!preview)
                            IconButton(
                              tooltip: 'Encender o apagar luces',
                              onPressed: () {
                                final now = TimeOfDay.now();
                                final minutes = now.hour * 60 + now.minute;
                                final on = settings.vehicleLightsOn,
                                    off = settings.vehicleLightsOff;
                                final scheduled = on < off
                                    ? minutes >= on && minutes < off
                                    : minutes >= on || minutes < off;
                                settings.setVehicleLightsOverride(
                                  !(settings.vehicleLightsOverride ??
                                      scheduled),
                                );
                              },
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.directions_car_outlined,
                                size: 26,
                              ),
                            ),
                        ],
                      ),
                      Expanded(
                        child: DashboardVehicle(
                          preview: preview,
                          colorHex: settings.vehicleColorHex,
                          vehicle: vehicle,
                        ),
                      ),
                      if (!preview && vehicle != null)
                        Text(
                          '${vehicle.brand} ${vehicle.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: WarningReading(
                                child: Text(
                                  TelemetryPresentation.speedLabel(
                                    context,
                                    data.speed,
                                  ),
                                  style: TextStyle(
                                    height: 1,
                                    fontSize: compact ? 38 : 69,
                                    fontWeight: FontWeight.w800,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SpeedUnitLabel(
                            style: TextStyle(color: accent, fontSize: 17),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 6,
                child: _RoadPanel(
                  padding: EdgeInsets.zero,
                  child: preview
                      ? const _MapPlaceholder(label: 'MAPA EN VIVO')
                      : const _RoadMap(),
                ),
              ),
              if (showInstruments) ...[
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _RoadPanel(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (TelemetryPresentation.showRpm(context))
                          _SideReading(
                            Icons.speed_rounded,
                            'RPM',
                            data.rpm == 0 && source == 'SIN CONEXIÓN'
                                ? '—'
                                : '${data.rpm} rpm',
                          ),
                        _SideReading(
                          Icons.thermostat_outlined,
                          'TEMPERATURA',
                          !TelemetryPresentation.showRpm(context) ||
                                  data.engineTemp == 0 &&
                                      source == 'SIN CONEXIÓN'
                              ? '—'
                              : '${settings.convertTemp(data.engineTemp).round()} ${settings.tempUnit == TemperatureUnit.celsius ? '°C' : '°F'}',
                        ),
                        _SideReading(
                          Icons.bolt_outlined,
                          'BATERÍA',
                          data.voltage <= 0
                              ? '—'
                              : '${data.voltage.toStringAsFixed(1)} V',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _SideReading extends StatelessWidget {
  const _SideReading(this.icon, this.label, this.value);
  final IconData icon;
  final String label, value;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        color:
            DashboardSafety.of(
              context,
            )?.accent(context.watch<DashSettingsProvider>().accentColor) ??
            context.watch<DashSettingsProvider>().accentColor,
        size: 24,
      ),
      Text(
        label,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondaryColor,
        ),
      ),
      WarningReading(
        temperature: label == 'TEMPERATURA',
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ],
  );
}

class _RoadPanel extends StatelessWidget {
  const _RoadPanel({
    required this.child,
    this.padding = const EdgeInsets.all(12),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.hardEdge,
    padding: padding,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xB3122731), Color(0xB3091219)],
      ),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFF254B5A)),
    ),
    child: child,
  );
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const LocalPositionView(trail: []),
      Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            backgroundColor: AppColors.background,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _RoadMap extends StatefulWidget {
  const _RoadMap();

  @override
  State<_RoadMap> createState() => _RoadMapState();
}

class _RoadMapState extends State<_RoadMap> with WidgetsBindingObserver {
  Object? _locationSession;
  StreamSubscription<Position>? _positions;
  String? _sourceError;
  ObdProvider? _obd;
  Position? _position;
  bool _enabled = true;
  bool _isForeground = true;
  bool _isCurrent = true;
  bool _appActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isCurrent = ModalRoute.isCurrentOf(context) ?? true;
    _appActive = context.watch<DashSettingsProvider>().isAppActive;
    _updateActivity();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Android's USB permission dialog briefly makes the activity inactive.
    if (state == AppLifecycleState.inactive) return;
    _isForeground = state == AppLifecycleState.resumed;
    _updateActivity();
  }

  void _updateActivity() {
    if (!_enabled || !_isCurrent || !_isForeground || !_appActive) {
      _stop();
      return;
    }
    if (_positions != null) return;
    _locationSession = Object();
    final obd = context.read<ObdProvider>();
    _obd = obd;
    _positions = obd.gpsPositions.listen(_onPosition);
    final last = obd.lastGpsPosition;
    if (last != null &&
        DateTime.now().difference(last.timestamp) <
            const Duration(seconds: 20)) {
      _onPosition(last);
    }
    final clientAtStart = _locationSession;
    unawaited(
      obd.acquireVisualLocation().then((ready) {
        if (!mounted || ready || !identical(_locationSession, clientAtStart))
          return;
        _stop();
        setState(() {
          _enabled = false;
          _sourceError =
              'Activa la ubicación y permite su uso para ver el mapa.';
        });
      }),
    );
  }

  void _onPosition(Position position) {
    if (!mounted ||
        _positions == null ||
        !position.latitude.isFinite ||
        position.latitude.abs() > 90 ||
        !position.longitude.isFinite ||
        position.longitude.abs() > 180 ||
        !position.accuracy.isFinite ||
        position.accuracy > 50)
      return;
    setState(() => _position = position);
  }

  void _stop() {
    unawaited(_positions?.cancel());
    _positions = null;
    _obd?.releaseVisualLocation();
    _obd = null;
    _locationSession = null;
    _position = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fix = context.select<ObdProvider, (bool, bool)>(
      (o) => (o.isGpsMode, o.gpsFixAvailable),
    );
    final fresh = !fix.$1 || fix.$2;
    return OfflineNavigator(
      accent: context.watch<DashSettingsProvider>().accentColor,
      position: _position,
      sourceError:
          _sourceError ?? (!fresh ? 'Buscando señal GPS fiable…' : null),
      positionFresh: fresh,
      enabled: _enabled,
      onGps: () {
        _stop();
        setState(() {
          _enabled = true;
          _sourceError = null;
        });
        _updateActivity();
      },
    );
  }
}
