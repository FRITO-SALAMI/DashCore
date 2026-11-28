import 'package:flutter/material.dart';

class TelemetryPresentation extends InheritedWidget {
  const TelemetryPresentation({
    super.key,
    required this.gpsMode,
    required this.speedAvailable,
    required super.child,
  });
  final bool gpsMode, speedAvailable;
  static TelemetryPresentation? of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<TelemetryPresentation>();
  static bool showRpm(BuildContext c) => of(c)?.gpsMode != true;
  static String speedLabel(BuildContext c, int value) =>
      of(c)?.speedAvailable == false ? '—' : '$value';
  @override
  bool updateShouldNotify(TelemetryPresentation old) =>
      old.gpsMode != gpsMode || old.speedAvailable != speedAvailable;
}

class RpmOnly extends StatelessWidget {
  const RpmOnly({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      TelemetryPresentation.showRpm(context) ? child : const SizedBox.shrink();
}
