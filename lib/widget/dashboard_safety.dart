import 'package:flutter/material.dart';
import '../models/obd_data.dart';
import '../providers/dash_settings_provider.dart';

/// One animation for the visible dashboard, allocated only during an alert.
class DashboardSafetyScope extends StatefulWidget {
  const DashboardSafetyScope({
    super.key,
    required this.data,
    required this.settings,
    required this.child,
  });
  final ObdData data;
  final DashSettingsProvider settings;
  final Widget child;
  @override
  State<DashboardSafetyScope> createState() => _DashboardSafetyScopeState();
}

class _DashboardSafetyScopeState extends State<DashboardSafetyScope>
    with SingleTickerProviderStateMixin {
  AnimationController? _pulse;
  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final speed =
        settings.speedWarningEnabled &&
        widget.data.speed >= settings.speedAlertThreshold;
    final temperature =
        settings.tempWarningEnabled &&
        widget.data.engineTemp >= settings.tempAlertThreshold;
    final active = speed || temperature;
    final animate =
        active &&
        settings.isAppActive &&
        TickerMode.of(context) &&
        !settings.reduceMotion &&
        !MediaQuery.disableAnimationsOf(context);
    if (animate) {
      _pulse ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 600),
        lowerBound: .42,
        upperBound: 1,
      );
      if (!_pulse!.isAnimating) _pulse!.repeat(reverse: true);
    } else {
      _pulse?.stop();
    }
    final opacity = animate ? _pulse! : const AlwaysStoppedAnimation<double>(1);
    return DashboardSafety(
      speed: speed,
      temperature: temperature,
      pulse: opacity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (active)
            Positioned.fill(
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: opacity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFFF3047),
                        width: 5,
                      ),
                      gradient: const RadialGradient(
                        radius: .9,
                        colors: [Colors.transparent, Color(0x25FF1835)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pulse?.dispose();
    super.dispose();
  }
}

class DashboardSafety extends InheritedWidget {
  const DashboardSafety({
    super.key,
    required this.speed,
    required this.temperature,
    required this.pulse,
    required super.child,
  });
  final bool speed, temperature;
  final Animation<double> pulse;
  static DashboardSafety? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DashboardSafety>();
  Color accent(Color normal) =>
      speed || temperature ? const Color(0xFFFF3047) : normal;
  @override
  bool updateShouldNotify(DashboardSafety old) =>
      speed != old.speed ||
      temperature != old.temperature ||
      pulse != old.pulse;
}

class WarningReading extends StatelessWidget {
  const WarningReading({
    super.key,
    required this.child,
    this.temperature = false,
  });
  final Widget child;
  final bool temperature;
  @override
  Widget build(BuildContext context) {
    final alert = DashboardSafety.of(context);
    if (alert == null || !(temperature ? alert.temperature : alert.speed))
      return child;
    return FadeTransition(
      opacity: alert.pulse,
      child: ColorFiltered(
        colorFilter: const ColorFilter.mode(Color(0xFFFF3047), BlendMode.srcIn),
        child: child,
      ),
    );
  }
}
