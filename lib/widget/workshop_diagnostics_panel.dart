import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import 'dashboard_brand_mark.dart';
import '../providers/obd_provider.dart';
import '../providers/dash_settings_provider.dart';
import '../services/workshop_diagnostics.dart';

class WorkshopDiagnosticsPanel extends StatefulWidget {
  const WorkshopDiagnosticsPanel({super.key});

  @override
  State<WorkshopDiagnosticsPanel> createState() =>
      _WorkshopDiagnosticsPanelState();
}

class _WorkshopDiagnosticsPanelState extends State<WorkshopDiagnosticsPanel> {
  WorkshopReport? _report;
  WorkshopFreezeFrame? _freeze;
  String? _status;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final obd = context.read<ObdProvider>();
      if (obd.isRealMode &&
          obd.isDeviceConnected &&
          obd.state == ObdConnectionState.ready)
        return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Necesitas un adaptador OBD2'),
          content: const Text(
            'Para leer o borrar códigos y consultar los sensores, conecta tu adaptador ELM al puerto OBD2 del vehículo y enlázalo con DashCore. El GPS solo mide el movimiento; no permite diagnosticar el motor.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _readFreeze() async {
    if (_busy) return;
    final diagnostics = WorkshopDiagnostics(context.read<ObdProvider>());
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final freeze = await diagnostics.readFreezeFrame(isActive: () => mounted);
      if (mounted) setState(() => _freeze = freeze);
    } catch (_) {
      if (mounted)
        setState(() => _status = 'No se pudo leer la captura de la falla.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _run({bool clear = false}) async {
    if (_busy) return;
    if (clear) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Borrar códigos de emisiones?'),
          content: const Text(
            'Hazlo después de reparar la falla. El vehículo debe estar estacionado, con el motor apagado y el contacto encendido. También se reinician los datos congelados y los monitores de emisiones. Los códigos permanentes desaparecen cuando la centralita completa sus comprobaciones.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Borrar códigos'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    final diagnostics = WorkshopDiagnostics(context.read<ObdProvider>());
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final report = clear
          ? await diagnostics.clear(isActive: () => mounted)
          : await diagnostics.read(isActive: () => mounted);
      if (!mounted) return;
      setState(() {
        _report = report;
        if (clear) _freeze = null;
        _status = clear ? 'La centralita confirmó el borrado.' : null;
      });
    } catch (error) {
      if (mounted)
        setState(() {
          _status = error is StateError
              ? error.message
              : 'No se pudo completar el diagnóstico.';
        });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final freeze = _freeze;
    final settings = context.watch<DashSettingsProvider>();
    final connected = context.select(
      (ObdProvider obd) =>
          obd.isRealMode &&
          obd.isDeviceConnected &&
          obd.state == ObdConnectionState.ready,
    );
    final results = <Widget>[
      Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFF56D5FF)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Códigos de falla (DTC)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            report?.confirmed == null
                ? 'Sin lectura'
                : '${report!.confirmed!.length} confirmados',
            style: const TextStyle(
              color: Color(0xFF56D5FF),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      const Material(
        color: Colors.transparent,
        child: ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text('Entender el diagnóstico'),
          childrenPadding: EdgeInsets.only(bottom: 16),
          children: [
            Text(
              'PID significa identificador de un dato: velocidad, revoluciones, temperatura, etc. Tener PIDs disponibles es normal; no son fallas.',
              style: TextStyle(fontSize: 15),
            ),
            SizedBox(height: 12),
            Text(
              'DTC es un código de falla. Confirmado: la centralita registró el problema. Pendiente: todavía lo está comprobando. Permanente: solo se elimina cuando el vehículo verifica que la reparación funciona.',
            ),
            SizedBox(height: 12),
            Text(
              'Los monitores son pruebas internas de emisiones. Pueden quedar sin completar después de borrar códigos o desconectar la batería; por sí solos no confirman una avería.',
            ),
            SizedBox(height: 12),
            Text(
              'La captura de la falla guarda valores del momento en que apareció el problema. Sin lectura significa que ese dato no respondió; no significa que todo esté bien. El ELM lee los sistemas que el vehículo expone mediante OBD estándar; ABS y airbags pueden requerir diagnóstico específico.',
            ),
          ],
        ),
      ),
      const Divider(height: 24),
      if (_busy) const LinearProgressIndicator(),
      if (_status != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(_status!),
        ),
      if (report == null && !_busy)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Icon(
                Icons.car_repair_outlined,
                size: 60,
                color: connected ? const Color(0xFF56D5FF) : Colors.white24,
              ),
              const SizedBox(height: 12),
              Text(
                connected
                    ? 'Listo para leer la centralita'
                    : 'Conecta el adaptador ELM en modo OBD II',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
        ),
      if (report != null) ...[
        if (report.adapter != null)
          Text(
            report.adapter!,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        Text(
          'Luz de motor: ${switch (report.mil) {
            true => 'encendida',
            false => 'apagada',
            null => 'sin lectura',
          }}',
        ),
        Text(
          'Comprobaciones de emisiones sin completar: ${report.notReady ?? 'sin lectura'}',
        ),
        if (report.supportedPids != null)
          Text('Datos de sensores disponibles: ${report.supportedPids}'),
        _Codes('Confirmados', report.confirmed),
        _Codes('Pendientes', report.pending),
        _Codes('Permanentes', report.permanent),
      ],
      if (freeze != null) ...[
        const Divider(height: 24),
        const Text(
          'Captura de la falla',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        if (freeze.rpm == null &&
            freeze.speedKmh == null &&
            freeze.coolantC == null)
          const Text('La centralita no devolvió una captura.'),
        if (freeze.rpm != null) Text('Motor: ${freeze.rpm} rpm'),
        if (freeze.speedKmh != null)
          Text(
            'Velocidad: ${settings.displaySpeed(freeze.speedKmh!).round()} ${settings.speedUnitLabel}',
          ),
        if (freeze.coolantC != null)
          Text(
            'Refrigerante: ${settings.convertTemp(freeze.coolantC!).round()} ${settings.tempUnit == TemperatureUnit.celsius ? '°C' : '°F'}',
          ),
      ],
    ];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const DashboardBrandMark(width: 42),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'DIAGNÓSTICO OBD II',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
              Icon(
                Icons.circle,
                size: 9,
                color: connected ? Colors.greenAccent : Colors.redAccent,
              ),
              const SizedBox(width: 6),
              Text(
                connected ? 'Listo' : 'Sin conexión',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF08141E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF1C4054)),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: results,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: !connected || _busy ? null : () => _run(),
                icon: const Icon(Icons.search),
                label: const Text('Leer códigos'),
              ),
              OutlinedButton.icon(
                onPressed: !connected || _busy || report?.confirmed == null
                    ? null
                    : () => _run(clear: true),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Borrar códigos'),
              ),
              OutlinedButton.icon(
                onPressed: !connected || _busy ? null : _readFreeze,
                icon: const Icon(Icons.camera_outlined),
                label: const Text('Captura de la falla'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Codes extends StatelessWidget {
  const _Codes(this.title, this.codes);
  final String title;
  final Set<String>? codes;

  static const descriptions = {
    'P0171': 'Mezcla pobre · banco 1',
    'P0172': 'Mezcla rica · banco 1',
    'P0300': 'Fallos de encendido múltiples o aleatorios',
    'P0420': 'Eficiencia del catalizador por debajo del umbral · banco 1',
    'P0442': 'Fuga pequeña en el sistema de emisiones evaporativas',
  };

  @override
  Widget build(BuildContext context) {
    final values = codes;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.accent,
            ),
          ),
          if (values == null)
            const Text('Sin lectura disponible')
          else if (values.isEmpty)
            const Text('Sin códigos')
          else
            for (final code in values)
              Text(
                descriptions[code] == null
                    ? '$code · Consulta la definición para tu marca y año; este código no identifica por sí solo una pieza dañada.'
                    : '$code · ${descriptions[code]}',
              ),
        ],
      ),
    );
  }
}
